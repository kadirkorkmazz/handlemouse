import Foundation

/// Everything the user can configure. Defaults are the v1.0 behaviour.
public struct Settings: Codable, Equatable, Sendable {
    public static let swipeThresholdRange = 20...200

    public var thumb = ThumbActions.navigation
    /// Distance in pixels before a movement counts as a swipe.
    public var swipeThreshold = 50 {
        didSet { swipeThreshold = swipeThreshold.clamped(to: Self.swipeThresholdRange) }
    }

    public var forward = Action(.smartZoom)
    public var back = Action(.back)
    /// `.middleClick` here means the real click is left untouched.
    public var middle = Action(.middleClick)

    public var wheel = Wheel()
    public var wheelMode = WheelMode.unchanged
    public var thumbWheel = ThumbWheel()

    public init() {}

    public struct Wheel: Codable, Equatable, Sendable {
        public static let speedRange = 0.25...4.0

        public var reversed = false
        public var speed = 1.0 {
            didSet { speed = speed.clamped(to: Self.speedRange) }
        }
        public var smooth = false

        public init() {}

        /// True when vertical scroll events need no handling at all.
        public var isNoOp: Bool { self == Wheel() }
    }

    public struct ThumbWheel: Codable, Equatable, Sendable {
        /// Lower than the main wheel's, because this wheel is much faster.
        public static let speedRange = 0.05...2.0

        public var reversed = false
        public var speed = 1.0 {
            didSet { speed = speed.clamped(to: Self.speedRange) }
        }

        public init() {}

        /// True when horizontal scroll events need no handling at all.
        public var isNoOp: Bool { self == ThumbWheel() }
    }
}

/// How the main wheel turns. Unlike the other settings this one is kept inside the mouse.
public enum WheelMode: String, Codable, CaseIterable, Sendable {
    case unchanged, ratchet, freeSpin
}

public struct ThumbActions: Codable, Equatable, Sendable {
    public var left, right, up, down, click: Action

    public init(left: Action, right: Action, up: Action, down: Action, click: Action) {
        self.left = left
        self.right = right
        self.up = up
        self.down = down
        self.click = click
    }

    /// Same as the Logi Options+ setup: content follows the hand, so left goes to the space on the right.
    public static let navigation = ThumbActions(
        left: Action(.spaceRight), right: Action(.spaceLeft),
        up: Action(.missionControl), down: Action(.appExpose), click: Action(.missionControl)
    )
    public static let media = ThumbActions(
        left: Action(.previousTrack), right: Action(.nextTrack),
        up: Action(.volumeUp), down: Action(.volumeDown), click: Action(.playPause)
    )
}

public enum ThumbPreset: CaseIterable, Identifiable, Sendable {
    case navigation, media

    public var id: Self { self }

    public var actions: ThumbActions {
        switch self {
        case .navigation: .navigation
        case .media: .media
        }
    }

    /// Nil when the actions match no preset, i.e. they are custom.
    public init?(matching actions: ThumbActions) {
        guard let preset = Self.allCases.first(where: { $0.actions == actions }) else { return nil }
        self = preset
    }
}

// MARK: - Loading

/// Each field falls back to its default on its own, so files from older and newer versions load.
extension Settings {
    /// `legacyReverseScroll` is the only setting v1.0 had. It counts until settings have been saved once.
    public static func load(from data: Data?, legacyReverseScroll: Bool) -> Settings {
        if let data, let saved = try? JSONDecoder().decode(Settings.self, from: data) { return saved }
        var settings = Settings()
        settings.wheel.reversed = legacyReverseScroll
        return settings
    }

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        let defaults = Settings()
        thumb = values.value(.thumb, or: defaults.thumb)
        swipeThreshold = values.value(.swipeThreshold, or: defaults.swipeThreshold)
            .clamped(to: Self.swipeThresholdRange)
        forward = values.value(.forward, or: defaults.forward)
        back = values.value(.back, or: defaults.back)
        middle = values.value(.middle, or: defaults.middle)
        wheel = values.value(.wheel, or: defaults.wheel)
        wheelMode = values.value(.wheelMode, or: defaults.wheelMode)
        thumbWheel = values.value(.thumbWheel, or: defaults.thumbWheel)
    }
}

extension Settings.Wheel {
    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        reversed = values.value(.reversed, or: false)
        speed = values.value(.speed, or: 1).clamped(to: Self.speedRange)
        smooth = values.value(.smooth, or: false)
    }
}

extension Settings.ThumbWheel {
    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        reversed = values.value(.reversed, or: false)
        speed = values.value(.speed, or: 1).clamped(to: Self.speedRange)
    }
}

extension ThumbActions {
    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        let defaults = ThumbActions.navigation
        left = values.value(.left, or: defaults.left)
        right = values.value(.right, or: defaults.right)
        up = values.value(.up, or: defaults.up)
        down = values.value(.down, or: defaults.down)
        click = values.value(.click, or: defaults.click)
    }
}

private extension KeyedDecodingContainer {
    func value<T: Decodable>(_ key: Key, or fallback: T) -> T {
        (try? decodeIfPresent(T.self, forKey: key)) ?? fallback
    }
}

private extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
