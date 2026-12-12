import Foundation
import HandleMouseCore

/// Without this, files that also import SwiftUI would see two types named Settings.
typealias Settings = HandleMouseCore.Settings

/// What became of the wheel mode, which has to be sent to the mouse.
enum WheelModeStatus {
    case applied, notConnected, notPermitted, failed
}

/// The app's single copy of the settings. Every change is saved and reported at once.
/// Use only on the main thread; other threads get their copy through `onChange`.
final class SettingsStore: ObservableObject {
    private static let key = "settings"
    private static let languageKey = "language"
    /// All that v1.0 saved.
    private static let reverseScrollKey = "reverseScroll"
    static let keys = [key, languageKey, reverseScrollKey]

    @Published var settings: Settings {
        didSet {
            guard settings != oldValue else { return }
            save()
            onChange?(settings)
        }
    }

    /// Nil follows macOS. Kept apart from the settings, which are about the mouse and can be reset.
    @Published var language: Language? {
        didSet {
            guard language != oldValue else { return }
            defaults.set(language?.rawValue, forKey: Self.languageKey)
            onLanguageChange?()
        }
    }

    var strings: Strings { Strings(language ?? systemLanguage) }

    /// Nil while the wheel mode is left alone. Not saved.
    @Published var wheelModeStatus: WheelModeStatus?

    /// Called on the main thread after each change.
    var onChange: ((Settings) -> Void)?

    /// Called on the main thread after each change.
    var onLanguageChange: (() -> Void)?

    private let defaults: UserDefaults
    private let systemLanguage = Language(preferredLanguages: Locale.preferredLanguages)

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        settings = Settings.load(
            from: defaults.data(forKey: Self.key),
            legacyReverseScroll: defaults.bool(forKey: Self.reverseScrollKey)
        )
        language = defaults.string(forKey: Self.languageKey).flatMap(Language.init)
    }

    private func save() {
        do {
            defaults.set(try JSONEncoder().encode(settings), forKey: Self.key)
        } catch {
            logger.error("settings not saved: \(error.localizedDescription, privacy: .public)")
        }
    }
}
