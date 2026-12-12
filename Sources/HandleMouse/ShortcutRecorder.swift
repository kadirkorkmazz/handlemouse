import AppKit
import Carbon.HIToolbox
import HandleMouseCore
import SwiftUI

/// A button that shows a shortcut and, once clicked, records the next key press. Esc cancels.
struct ShortcutRecorder: NSViewRepresentable {
    /// What the shortcut is for; read out by VoiceOver.
    let label: String
    @Binding var shortcut: KeyShortcut?

    func makeNSView(context: Context) -> ShortcutRecorderButton {
        ShortcutRecorderButton(strings: context.environment.strings)
    }

    func updateNSView(_ button: ShortcutRecorderButton, context: Context) {
        button.strings = context.environment.strings
        button.label = label
        button.onRecord = { shortcut = $0 }
        button.shortcut = shortcut
    }

    static func dismantleNSView(_ button: ShortcutRecorderButton, coordinator _: ()) {
        button.stopRecording()
    }
}

final class ShortcutRecorderButton: NSButton {
    var strings: Strings { didSet { refreshTitle() } }
    var label = "" { didSet { refreshTitle() } }
    var shortcut: KeyShortcut? { didSet { refreshTitle() } }
    var onRecord: ((KeyShortcut) -> Void)?

    private var monitor: Any?
    private var hotKeyMode: UnsafeMutableRawPointer?

    init(strings: Strings) {
        self.strings = strings
        super.init(frame: .zero)
        bezelStyle = .rounded
        target = self
        action = #selector(toggleRecording)
        let center = NotificationCenter.default
        center.addObserver(self, selector: #selector(windowResignedKey), name: NSWindow.didResignKeyNotification, object: nil)
        center.addObserver(
            self, selector: #selector(refreshTitle),
            name: NSTextInputContext.keyboardSelectionDidChangeNotification, object: nil
        )
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) { fatalError() }

    @objc private func toggleRecording() {
        if monitor == nil { startRecording() } else { stopRecording() }
    }

    private func startRecording() {
        // Lets system shortcuts such as ⌃← be recorded instead of performed.
        // macOS undoes this by itself if the app stops being frontmost.
        hotKeyMode = PushSymbolicHotKeyMode(OptionBits(kHIHotKeyModeAllDisabled))
        // A monitor sees ⌘W and ⌘Q before the window and the menu do.
        monitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .leftMouseDown, .rightMouseDown]) { [weak self] event in
            guard let self else { return event }
            return self.handle(event)
        }
        refreshTitle()
    }

    func stopRecording() {
        guard let monitor else { return }
        NSEvent.removeMonitor(monitor)
        self.monitor = nil
        PopSymbolicHotKeyMode(hotKeyMode)
        hotKeyMode = nil
        refreshTitle()
    }

    /// Returns nil when the event must go no further.
    private func handle(_ event: NSEvent) -> NSEvent? {
        guard event.type == .keyDown else {
            // A click on the button itself is left to `toggleRecording`.
            if event.window != window || !bounds.contains(convert(event.locationInWindow, from: nil)) { stopRecording() }
            return event
        }
        // The space bar that pressed this button may still be held down.
        guard !event.isARepeat else { return nil }
        let pressed = KeyShortcut(keyCode: event.keyCode, modifiers: .init(rawValue: UInt64(event.modifierFlags.rawValue)))
        stopRecording()
        if Int(pressed.keyCode) != kVK_Escape || !pressed.modifiers.isEmpty { onRecord?(pressed) }
        return nil
    }

    @objc private func windowResignedKey(_ notification: Notification) {
        if notification.object as? NSWindow === window { stopRecording() }
    }

    @objc private func refreshTitle() {
        title = monitor != nil ? strings.pressKey : shortcut?.displayName(strings) ?? strings.recordShortcut
        setAccessibilityLabel(strings.shortcutLabel(button: label, shortcut: title))
    }
}
