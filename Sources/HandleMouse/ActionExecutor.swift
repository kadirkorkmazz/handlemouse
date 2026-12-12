import AppKit
import HandleMouseCore
import os

let logger = Logger(subsystem: "io.github.kadirkorkmazz.handlemouse", category: "actions")

/// Performs actions. Keyboard, mouse and gesture events are posted at the session level, after the
/// HID level where MouseEngine listens, so the app never handles its own events.
enum ActionExecutor {
    private static let queue = DispatchQueue(label: "io.github.kadirkorkmazz.handlemouse.actions", qos: .userInteractive)

    /// Runs off the event thread so that input is never held up.
    static func perform(_ action: Action) {
        queue.async {
            logger.info("action \(action.kind.rawValue, privacy: .public)")
            switch action.kind {
            case .spaceLeft: postHotKey(79)
            case .spaceRight: postHotKey(81)
            case .missionControl: _ = PrivateAPI.dockNotify?("com.apple.expose.awake" as CFString, 0)
            case .appExpose: _ = PrivateAPI.dockNotify?("com.apple.expose.front.awake" as CFString, 0)
            case .showDesktop: _ = PrivateAPI.dockNotify?("com.apple.showdesktop.awake" as CFString, 0)
            case .smartZoom: postGesture(hidType: 22)
            case .back: postNavigationSwipe(direction: 4)
            case .forward: postNavigationSwipe(direction: 8)
            case .middleClick: postMiddleClick()
            case .playPause: postMediaKey(NX_KEYTYPE_PLAY)
            case .previousTrack: postMediaKey(NX_KEYTYPE_PREVIOUS)
            case .nextTrack: postMediaKey(NX_KEYTYPE_NEXT)
            case .volumeUp: postMediaKey(NX_KEYTYPE_SOUND_UP)
            case .volumeDown: postMediaKey(NX_KEYTYPE_SOUND_DOWN)
            case .mute: postMediaKey(NX_KEYTYPE_MUTE)
            case .screenshot: postHotKey(184)
            case .customShortcut:
                if let shortcut = action.shortcut {
                    postShortcut(shortcut.keyCode, flags: CGEventFlags(rawValue: shortcut.modifiers.rawValue))
                }
            case .nothing: break
            }
        }
    }

    /// Presses whatever shortcut System Settings currently assigns to a system hot key
    /// (79 = move left a space, 81 = move right a space, 184 = screenshot toolbar).
    private static func postHotKey(_ id: Int32) {
        var character: UInt16 = 0, keyCode: UInt16 = 0, modifiers: UInt32 = 0
        guard PrivateAPI.hotKeyValue?(id, &character, &keyCode, &modifiers) == 0,
              keyCode != 0xFFFF, keyCode != 0 || character != 0xFFFF else {
            logger.error("hot key \(id) has no shortcut assigned")
            return
        }
        postShortcut(keyCode, flags: CGEventFlags(rawValue: UInt64(modifiers)))
    }

    private static func postShortcut(_ keyCode: CGKeyCode, flags: CGEventFlags) {
        let held = [
            (CGEventFlags.maskShift, CGKeyCode(0x38)), (.maskControl, 0x3B),
            (.maskAlternate, 0x3A), (.maskCommand, 0x37),
        ].filter { flags.contains($0.0) }

        // Modifiers are pressed and released explicitly; otherwise they can stick.
        var current = CGEventFlags()
        for (flag, key) in held {
            current.insert(flag)
            postKey(key, down: true, flags: current, modifier: true)
        }
        postKey(keyCode, down: true, flags: flags)
        postKey(keyCode, down: false, flags: flags)
        for (flag, key) in held.reversed() {
            current.remove(flag)
            postKey(key, down: false, flags: current, modifier: true)
        }
    }

    private static func postKey(_ key: CGKeyCode, down: Bool, flags: CGEventFlags, modifier: Bool = false) {
        let source = CGEventSource(stateID: .hidSystemState)
        guard let event = CGEvent(keyboardEventSource: source, virtualKey: key, keyDown: down) else { return }
        if modifier { event.type = .flagsChanged }
        event.flags = flags
        event.post(tap: .cgSessionEventTap)
    }

    private static func postMiddleClick() {
        guard let location = CGEvent(source: nil)?.location else { return }
        for type in [CGEventType.otherMouseDown, .otherMouseUp] {
            let event = CGEvent(mouseEventSource: nil, mouseType: type, mouseCursorPosition: location, mouseButton: .center)
            event?.setIntegerValueField(.mouseEventClickState, value: 1)
            event?.flags = [] // Cmd is down while the thumb button is held
            event?.post(tap: .cgSessionEventTap)
        }
    }

    /// Posted at the HID level like a real media key; MouseEngine does not listen to this event type.
    private static func postMediaKey(_ key: Int32) {
        for state in [NX_KEYDOWN, NX_KEYUP] {
            let event = NSEvent.otherEvent(
                with: .systemDefined, location: .zero,
                modifierFlags: NSEvent.ModifierFlags(rawValue: UInt(state) << 8),
                timestamp: 0, windowNumber: 0, context: nil,
                subtype: Int16(NX_SUBTYPE_AUX_CONTROL_BUTTONS),
                data1: Int(key) << 16 | Int(state) << 8, data2: -1
            )
            event?.cgEvent?.post(tap: .cghidEventTap)
        }
    }

    /// Two-finger page swipe. Directions: 4 left (back), 8 right (forward).
    private static func postNavigationSwipe(direction: Int64) {
        postGesture(hidType: 16, phase: 1, swipe: direction)
        postGesture(hidType: 16, phase: 4)
    }

    /// Trackpad-style gesture event. Field numbers: 110 HID type, 115 swipe direction, 132 phase.
    private static func postGesture(hidType: Int64, phase: Int64? = nil, swipe: Int64? = nil) {
        guard let event = CGEvent(source: nil), let type = CGEventType(rawValue: 29) else { return }
        event.type = type
        event.flags = []
        event.setIntegerValueField(CGEventField(rawValue: 110)!, value: hidType)
        if let phase { event.setIntegerValueField(CGEventField(rawValue: 132)!, value: phase) }
        if let swipe { event.setIntegerValueField(CGEventField(rawValue: 115)!, value: swipe) }
        event.post(tap: .cgSessionEventTap)
    }
}
