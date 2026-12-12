import Carbon.HIToolbox
import Foundation
import HandleMouseCore

extension KeyShortcut {
    /// For display, e.g. "⌃⌥⇧⌘W", in the order macOS menus use.
    func displayName(_ strings: Strings) -> String {
        let special = Int(keyCode) == kVK_Space ? strings.spaceKey : Self.specialKeys[Int(keyCode)]
        var name = ""
        // macOS sets fn by itself for arrow and F keys, where it says nothing about what was pressed.
        if modifiers.contains(.function), special == nil { name += "fn " }
        if modifiers.contains(.control) { name += "⌃" }
        if modifiers.contains(.option) { name += "⌥" }
        if modifiers.contains(.shift) { name += "⇧" }
        if modifiers.contains(.command) { name += "⌘" }
        return name + (special ?? Self.characterName(keyCode) ?? strings.unnamedKey(keyCode))
    }

    /// What the key types in the current keyboard layout.
    private static func characterName(_ keyCode: UInt16) -> String? {
        guard let plain = translate(keyCode, shift: false) else { return nil }
        // The layout knows the right capital (Turkish i → İ, US i → I); uppercased() does not.
        guard plain.allSatisfy(\.isLetter) else { return plain }
        return translate(keyCode, shift: true) ?? plain
    }

    private static func translate(_ keyCode: UInt16, shift: Bool) -> String? {
        guard let source = TISCopyCurrentKeyboardLayoutInputSource()?.takeRetainedValue(),
              let property = TISGetInputSourceProperty(source, kTISPropertyUnicodeKeyLayoutData) else { return nil }
        let data = Unmanaged<CFData>.fromOpaque(property).takeUnretainedValue() as Data
        var deadKeys: UInt32 = 0, length = 0
        var characters = [UniChar](repeating: 0, count: 4)
        let status = data.withUnsafeBytes {
            UCKeyTranslate(
                $0.bindMemory(to: UCKeyboardLayout.self).baseAddress, keyCode, UInt16(kUCKeyActionDisplay),
                shift ? UInt32(shiftKey >> 8) : 0, UInt32(LMGetKbdType()),
                OptionBits(kUCKeyTranslateNoDeadKeysMask), &deadKeys, characters.count, &length, &characters
            )
        }
        let text = String(utf16CodeUnits: characters, count: length).trimmingCharacters(in: .whitespacesAndNewlines)
        guard status == noErr, !text.isEmpty else { return nil }
        return text
    }

    /// The same in every language.
    private static let specialKeys: [Int: String] = {
        var names = [
            kVK_Tab: "Tab", kVK_Return: "Return", kVK_ANSI_KeypadEnter: "Enter",
            kVK_Escape: "Esc", kVK_Delete: "⌫", kVK_ForwardDelete: "⌦", kVK_ANSI_KeypadClear: "Clear",
            kVK_LeftArrow: "←", kVK_RightArrow: "→", kVK_UpArrow: "↑", kVK_DownArrow: "↓",
            kVK_Home: "Home", kVK_End: "End", kVK_PageUp: "Page Up", kVK_PageDown: "Page Down", kVK_Help: "Help",
        ]
        let functionKeys = [
            kVK_F1, kVK_F2, kVK_F3, kVK_F4, kVK_F5, kVK_F6, kVK_F7, kVK_F8, kVK_F9, kVK_F10,
            kVK_F11, kVK_F12, kVK_F13, kVK_F14, kVK_F15, kVK_F16, kVK_F17, kVK_F18, kVK_F19, kVK_F20,
        ]
        for (index, key) in functionKeys.enumerated() { names[key] = "F\(index + 1)" }
        return names
    }()
}
