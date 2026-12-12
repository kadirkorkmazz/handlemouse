import ApplicationServices
import Foundation
import HandleMouseCore
import os

/// Listens to input on its own thread and turns MX Master buttons into actions.
///
/// Without Logitech software the thumb button types Cmd+Tab: Cmd stays down while the
/// button is held. Tab is the trigger, not Cmd: while the pointer is on the other Mac,
/// the Mac the mouse is connected to still sees Cmd, but not Tab.
final class MouseEngine {
    /// Written on the main thread, read on the event thread.
    private let settings: OSAllocatedUnfairLock<Settings>
    private let devices = DeviceLookup()
    private let scroll = ScrollHandler()
    private var swipe = SwipeRecognizer()
    private var pointerAnchor = CGPoint.zero
    private var swallowedButtons = Set<Int64>()

    private var buttonTap: CFMachPort?
    /// Enabled only while the thumb button is held, so normal pointer movement is never touched.
    private var moveTap: CFMachPort?
    /// Enabled only when a wheel setting differs from its default.
    private var scrollTap: CFMachPort?
    private let scrollTapLock = OSAllocatedUnfairLock()

    private(set) var isRunning = false

    init(settings: Settings) {
        self.settings = OSAllocatedUnfairLock(initialState: settings)
    }

    /// Call on the main thread. Takes effect from the next event.
    func apply(_ new: Settings) {
        settings.withLock { $0 = new }
        updateScrollTap()
        if !new.wheel.smooth { scroll.stop() }
    }

    /// A consistent copy, safe on any thread.
    private var currentSettings: Settings { settings.withLock { $0 } }

    /// Needs Accessibility permission. Returns false if macOS refuses the event taps.
    func start() -> Bool {
        guard !isRunning else { return true }
        guard let buttonTap = makeTap([.keyDown, .keyUp, .flagsChanged, .otherMouseDown, .otherMouseUp]),
              let moveTap = makeTap([.mouseMoved]),
              let scrollTap = makeTap([.scrollWheel]) else { return false }
        CGEvent.tapEnable(tap: moveTap, enable: false)
        self.buttonTap = buttonTap
        self.moveTap = moveTap
        self.scrollTap = scrollTap
        updateScrollTap()

        let thread = Thread {
            for tap in [buttonTap, moveTap, scrollTap] {
                CFRunLoopAddSource(CFRunLoopGetCurrent(), CFMachPortCreateRunLoopSource(nil, tap, 0), .commonModes)
            }
            CFRunLoopRun()
        }
        thread.qualityOfService = .userInteractive
        thread.start()
        isRunning = true
        return true
    }

    private func makeTap(_ types: [CGEventType]) -> CFMachPort? {
        CGEvent.tapCreate(
            tap: .cghidEventTap, place: .headInsertEventTap, options: .defaultTap,
            eventsOfInterest: types.reduce(0) { $0 | (1 << CGEventMask($1.rawValue)) },
            callback: { _, type, event, context in
                let engine = Unmanaged<MouseEngine>.fromOpaque(context!).takeUnretainedValue()
                return engine.handle(type, event) ? nil : Unmanaged.passUnretained(event)
            },
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        )
    }

    /// Returns true when the event must not reach other apps.
    private func handle(_ type: CGEventType, _ event: CGEvent) -> Bool {
        switch type {
        case .keyDown, .keyUp:
            guard event.getIntegerValueField(.keyboardEventKeycode) == 48, devices.isMXMaster(event) else { return false }
            // A new press always starts over, in case the last release was missed.
            if type == .keyDown, event.getIntegerValueField(.keyboardEventAutorepeat) == 0 {
                beginSwipe(at: event.location)
            }
            return true

        case .flagsChanged:
            if swipe.isActive, devices.isMXMaster(event), isCommandRelease(event) { endSwipe() }
            return false

        case .mouseMoved:
            guard swipe.isActive else { return false }
            // Never leave the pointer frozen if the release was missed.
            guard event.flags.contains(.maskCommand) else {
                cancelSwipe()
                return false
            }
            let direction = swipe.move(
                dx: event.getIntegerValueField(.mouseEventDeltaX),
                dy: event.getIntegerValueField(.mouseEventDeltaY)
            )
            // Hold the pointer still so a swipe near the edge does not cross to the other Mac.
            CGWarpMouseCursorPosition(pointerAnchor)
            if let direction {
                let thumb = currentSettings.thumb
                switch direction {
                case .left: ActionExecutor.perform(thumb.left)
                case .right: ActionExecutor.perform(thumb.right)
                case .up: ActionExecutor.perform(thumb.up)
                case .down: ActionExecutor.perform(thumb.down)
                }
            }
            return true

        case .otherMouseDown:
            let button = event.getIntegerValueField(.mouseEventButtonNumber)
            swallowedButtons.remove(button) // still there if its release was missed
            let action: Action
            switch button {
            case 2: action = currentSettings.middle
            case 3: action = currentSettings.back
            case 4: action = currentSettings.forward
            default: return false
            }
            // The button already is a middle click; passing it through keeps holding and dragging intact.
            if button == 2, action.kind == .middleClick { return false }
            // LinearMouse posts events again without device information, so those count as ours too.
            if devices.origin(of: event) == .otherDevice { return false }
            swallowedButtons.insert(button)
            ActionExecutor.perform(action)
            return true

        case .otherMouseUp:
            return swallowedButtons.remove(event.getIntegerValueField(.mouseEventButtonNumber)) != nil

        case .scrollWheel:
            return devices.isMXMaster(event) && scroll.handle(event, currentSettings)

        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            restoreTaps()
            return false

        default:
            return false
        }
    }

    /// macOS switches a tap off if it responds too slowly. Turning one off ourselves can send
    /// the same notice, so only taps that should be on are touched.
    private func restoreTaps() {
        // Re-enabling without permission could block all input.
        guard AXIsProcessTrusted(), let buttonTap, let moveTap else {
            if swipe.isActive { cancelSwipe() }
            return
        }
        if !CGEvent.tapIsEnabled(tap: buttonTap) {
            cancelSwipe() // the release may have been missed
            CGEvent.tapEnable(tap: buttonTap, enable: true)
        }
        if swipe.isActive, !CGEvent.tapIsEnabled(tap: moveTap) { CGEvent.tapEnable(tap: moveTap, enable: true) }
        updateScrollTap()
    }

    /// Runs on both threads. The lock keeps one from applying settings the other has just replaced.
    /// It is not the settings lock, so that events never wait for these calls to the system.
    private func updateScrollTap() {
        guard let scrollTap else { return }
        // Enabling without permission could block scrolling.
        let isPermitted = AXIsProcessTrusted()
        scrollTapLock.withLockUnchecked {
            let current = currentSettings
            let needed = isPermitted && !(current.wheel.isNoOp && current.thumbWheel.isNoOp)
            if CGEvent.tapIsEnabled(tap: scrollTap) != needed { CGEvent.tapEnable(tap: scrollTap, enable: needed) }
        }
    }

    /// For Cmd events of the mouse during a swipe. The flags alone are not enough: they still contain
    /// Cmd while the keyboard's Cmd key is down, and the pointer would stay frozen.
    private func isCommandRelease(_ event: CGEvent) -> Bool {
        guard event.flags.contains(.maskCommand) else { return true }
        guard let hidEvent = PrivateAPI.copyHIDEvent?(event)?.takeRetainedValue(),
              let value = PrivateAPI.getHIDInteger else { return false }
        // Fields of a hardware key event: 3 << 16 plus 1 for the key (E3 and E7 are Cmd), 2 for pressed.
        return [0xE3, 0xE7].contains(value(hidEvent, 3 << 16 | 1)) && value(hidEvent, 3 << 16 | 2) == 0
    }

    private func beginSwipe(at location: CGPoint) {
        pointerAnchor = location
        swipe.threshold = Int64(currentSettings.swipeThreshold)
        swipe.begin()
        if let moveTap { CGEvent.tapEnable(tap: moveTap, enable: true) }
    }

    private func endSwipe() {
        if swipe.end() { ActionExecutor.perform(currentSettings.thumb.click) }
        stopTrackingMovement()
    }

    private func cancelSwipe() {
        swipe.cancel()
        stopTrackingMovement()
    }

    private func stopTrackingMovement() {
        if let moveTap { CGEvent.tapEnable(tap: moveTap, enable: false) }
        // Cancels the short input pause macOS applies after moving the pointer.
        CGAssociateMouseAndMouseCursorPosition(1)
    }
}
