/// What a button press or swipe does.
///
/// `kind` can be bound directly to a picker. `shortcut` exists only for `.customShortcut`:
/// choosing another kind clears it, and setting a shortcut selects `.customShortcut`.
public struct Action: Codable, Hashable, Sendable {
    /// Raw values are stored in the settings file. Case order is the order shown in pickers.
    public enum Kind: String, Codable, CaseIterable, Identifiable, Sendable {
        case spaceLeft, spaceRight, missionControl, appExpose, showDesktop
        case smartZoom, back, forward, middleClick
        case playPause, previousTrack, nextTrack, volumeUp, volumeDown, mute
        case screenshot, customShortcut, nothing

        public var id: Self { self }
    }

    public var kind: Kind {
        didSet { if kind != .customShortcut { shortcut = nil } }
    }

    /// Nil with kind `.customShortcut` means no shortcut has been recorded yet; the action does nothing.
    public var shortcut: KeyShortcut? {
        didSet { if shortcut != nil { kind = .customShortcut } }
    }

    public init(_ kind: Kind) {
        self.kind = kind
    }

    public init(shortcut: KeyShortcut) {
        kind = .customShortcut
        self.shortcut = shortcut
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        kind = try container.decode(Kind.self, forKey: .kind)
        shortcut = kind == .customShortcut ? try container.decodeIfPresent(KeyShortcut.self, forKey: .shortcut) : nil
    }
}

public struct KeyShortcut: Codable, Hashable, Sendable {
    /// Same bits as `CGEventFlags` and `NSEvent.ModifierFlags`; any other bits are dropped,
    /// so either raw value can be passed in as is.
    public struct Modifiers: OptionSet, Codable, Hashable, Sendable {
        public let rawValue: UInt64

        public init(rawValue: UInt64) {
            self.rawValue = rawValue & 0x9E0000
        }

        public static let shift = Modifiers(rawValue: 1 << 17)
        public static let control = Modifiers(rawValue: 1 << 18)
        public static let option = Modifiers(rawValue: 1 << 19)
        public static let command = Modifiers(rawValue: 1 << 20)
        /// macOS also sets this for arrow and F keys. Keep it, system shortcuts are matched with it.
        public static let function = Modifiers(rawValue: 1 << 23)
    }

    /// Virtual key code, as in `NSEvent.keyCode`.
    public var keyCode: UInt16
    public var modifiers: Modifiers

    public init(keyCode: UInt16, modifiers: Modifiers) {
        self.keyCode = keyCode
        self.modifiers = modifiers
    }
}
