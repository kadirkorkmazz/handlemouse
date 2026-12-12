import ApplicationServices
import Foundation
import HandleMouseCore

/// Listens to input on its own thread and turns MX Master buttons into actions.
///
/// Without Logitech software the thumb button types Cmd+Tab: Cmd stays down while the
/// button is held. Tab is the trigger, not Cmd: while the pointer is on the other Mac,
/// the Mac the mouse is connected to still sees Cmd, but not Tab.
final class MouseEngine {
    private let devices = DeviceLookup()
    private var swipe = SwipeRecognizer()
    private var pointerAnchor = CGPoint.zero
    private var swallowedButtons = Set<Int64>()

    private var buttonTap: CFMachPort?
    /// Enabled only while the thumb button is held, so normal pointer movement is never touched.
    private var moveTap: CFMachPort?
    /// Enabled only when scroll reversal is on.
    private var scrollTap: CFMachPort?

    private(set) var isRunning = false

    /// Needs Accessibility permission. Returns false if macOS refuses the event taps.
    func start(reverseScroll: Bool) -> Bool {
        guard !isRunning else { return true }
        buttonTap = makeTap([.keyDown, .keyUp, .flagsChanged, .otherMouseDown, .otherMouseUp])
        moveTap = makeTap([.mouseMoved])
        scrollTap = makeTap([.scrollWheel])
        guard let buttonTap, let moveTap, let scrollTap else { return false }
        CGEvent.tapEnable(tap: moveTap, enable: false)
        CGEvent.tapEnable(tap: scrollTap, enable: reverseScroll)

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

    func setReverseScroll(_ on: Bool) {
        if let scrollTap { CGEvent.tapEnable(tap: scrollTap, enable: on) }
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
            if type == .keyDown, !swipe.isActive { beginSwipe(at: event.location) }
            return true

        case .flagsChanged:
            if swipe.isActive, !event.flags.contains(.maskCommand), devices.isMXMaster(event) { endSwipe() }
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
            switch direction {
            // Same as the Logi Options+ setup: content follows the hand.
            case .left: Action.spaceRight.perform()
            case .right: Action.spaceLeft.perform()
            case .up: Action.missionControl.perform()
            case .down: Action.appExpose.perform()
            case nil: break
            }
            return true

        case .otherMouseDown:
            let button = event.getIntegerValueField(.mouseEventButtonNumber)
            guard button == 3 || button == 4 else { return false }
            swallowedButtons.insert(button)
            (button == 4 ? Action.smartZoom : Action.back).perform()
            return true

        case .otherMouseUp:
            return swallowedButtons.remove(event.getIntegerValueField(.mouseEventButtonNumber)) != nil

        case .scrollWheel:
            if devices.isMXMaster(event) { reverseVertically(event) }
            return false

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
        guard AXIsProcessTrusted(), let buttonTap, let moveTap, let scrollTap else { return }
        if !CGEvent.tapIsEnabled(tap: buttonTap) {
            cancelSwipe() // the release may have been missed
            CGEvent.tapEnable(tap: buttonTap, enable: true)
        }
        if swipe.isActive, !CGEvent.tapIsEnabled(tap: moveTap) { CGEvent.tapEnable(tap: moveTap, enable: true) }
        if Settings.reverseScroll, !CGEvent.tapIsEnabled(tap: scrollTap) { setReverseScroll(true) }
    }

    private func beginSwipe(at location: CGPoint) {
        pointerAnchor = location
        swipe.begin()
        if let moveTap { CGEvent.tapEnable(tap: moveTap, enable: true) }
    }

    private func endSwipe() {
        if swipe.end() { Action.missionControl.perform() }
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

    private func reverseVertically(_ event: CGEvent) {
        let lines = event.getIntegerValueField(.scrollWheelEventDeltaAxis1)
        let points = event.getDoubleValueField(.scrollWheelEventPointDeltaAxis1)
        let fixed = event.getDoubleValueField(.scrollWheelEventFixedPtDeltaAxis1)
        // Setting the line delta recalculates the other two, so it goes first.
        event.setIntegerValueField(.scrollWheelEventDeltaAxis1, value: -lines)
        event.setDoubleValueField(.scrollWheelEventPointDeltaAxis1, value: -points)
        event.setDoubleValueField(.scrollWheelEventFixedPtDeltaAxis1, value: -fixed)
    }
}
