import CoreGraphics
import Foundation
import os

let logger = Logger(subsystem: "local.handlemouse", category: "actions")

enum Action: String {
    case spaceLeft, spaceRight, missionControl, appExpose, smartZoom, back

    private static let queue = DispatchQueue(label: "local.handlemouse.actions", qos: .userInteractive)

    /// Runs off the event thread so that input is never held up.
    func perform() {
        Self.queue.async {
            logger.info("action \(self.rawValue, privacy: .public)")
            switch self {
            case .spaceLeft: Self.postHotKey(79)
            case .spaceRight: Self.postHotKey(81)
            case .missionControl: _ = PrivateAPI.dockNotify?("com.apple.expose.awake" as CFString, 0)
            case .appExpose: _ = PrivateAPI.dockNotify?("com.apple.expose.front.awake" as CFString, 0)
            case .smartZoom: Self.postGesture(hidType: 22)
            case .back:
                Self.postGesture(hidType: 16, phase: 1, swipe: 4)
                Self.postGesture(hidType: 16, phase: 4)
            }
        }
    }

    /// Presses whatever shortcut System Settings currently assigns to a system hot key
    /// (79 = move left a space, 81 = move right a space).
    private static func postHotKey(_ id: Int32) {
        var character: UInt16 = 0, keyCode: UInt16 = 0, modifiers: UInt32 = 0
        guard PrivateAPI.hotKeyValue?(id, &character, &keyCode, &modifiers) == 0,
              keyCode != 0xFFFF, keyCode != 0 || character != 0xFFFF else {
            logger.error("hot key \(id) has no shortcut assigned")
            return
        }
        let flags = CGEventFlags(rawValue: UInt64(modifiers))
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
