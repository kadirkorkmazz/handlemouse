import Foundation

/// The languages of the app. Raw values are stored.
public enum Language: String, CaseIterable, Sendable {
    case turkish = "tr", english = "en"

    /// Follows the first of the languages chosen in macOS: Turkish, or else English.
    public init(preferredLanguages: [String]) {
        let first = preferredLanguages.first.map { Locale(identifier: $0).language.languageCode }
        self = first == .turkish ? .turkish : .english
    }

    /// In the language itself, so that it can be found from any other.
    public var name: String {
        switch self {
        case .turkish: "Türkçe"
        case .english: "English"
        }
    }
}

/// Every text the app shows. `text` takes both languages, so a translation cannot be left out.
public struct Strings: Equatable, Sendable {
    public let language: Language

    public init(_ language: Language) {
        self.language = language
    }

    private func text(_ turkish: String, _ english: String) -> String {
        switch language {
        case .turkish: turkish
        case .english: english
        }
    }

    // MARK: Menus and alerts

    public var running: String { text("Çalışıyor", "Running") }
    public var accessibilityNeeded: String { text("Erişilebilirlik izni gerekli…", "Accessibility permission required…") }
    public var openSettings: String { text("Ayarlar…", "Settings…") }
    public var openAtLogin: String { text("Oturum açılınca başlat", "Open at login") }
    public var quit: String { text("Çık", "Quit") }
    public var close: String { text("Kapat", "Close") }
    public var changeFailed: String { text("Ayar değiştirilemedi", "Couldn't change the setting") }
    public var ok: String { text("Tamam", "OK") }

    // MARK: Settings window

    public var settingsTitle: String { text("HandleMouse Ayarları", "HandleMouse Settings") }

    public var thumbButton: String { text("Başparmak tuşu", "Thumb button") }
    public var optionsPlusWarning: String {
        text("Logi Options+ açık, bu tuşu kendine alıyor.", "Logi Options+ is running and takes over this button.")
    }
    public var preset: String { text("Hazır set", "Preset") }
    public var customPreset: String { text("Özel", "Custom") }
    public var swipeLeft: String { text("Sola kaydır", "Swipe left") }
    public var swipeRight: String { text("Sağa kaydır", "Swipe right") }
    public var swipeUp: String { text("Yukarı kaydır", "Swipe up") }
    public var swipeDown: String { text("Aşağı kaydır", "Swipe down") }
    public var click: String { text("Tıkla", "Click") }
    public var sensitivity: String { text("Hassasiyet", "Sensitivity") }
    public var lowSensitivity: String { text("Az", "Low") }
    public var highSensitivity: String { text("Çok", "High") }

    public var otherButtons: String { text("Diğer tuşlar", "Other buttons") }
    public var forwardButton: String { text("İleri tuşu", "Forward button") }
    public var backButton: String { text("Geri tuşu", "Back button") }
    public var wheelButton: String { text("Tekerlek tuşu", "Wheel button") }

    public var wheel: String { text("Tekerlek", "Scroll wheel") }
    public var thumbWheel: String { text("Yan tekerlek", "Thumb wheel") }
    public var linearMouseWarning: String {
        text("LinearMouse da açık, kaydırmayı ikisi birden değiştirir.", "LinearMouse is also running. Both change scrolling.")
    }
    public var reverseDirection: String { text("Yönü ters çevir", "Reverse direction") }
    public var speed: String { text("Hız", "Speed") }
    public var smoothScrolling: String { text("Yumuşak kaydırma", "Smooth scrolling") }
    public var wheelMode: String { text("Dönüş", "Wheel mode") }
    public var mouseNotConnected: String {
        text("Fare bu Mac'e bağlanınca uygulanır.", "Applied when the mouse connects to this Mac.")
    }
    public var inputMonitoringNeeded: String {
        text("Sistem Ayarları'nda Giriş İzleme izni gerekli.", "Requires Input Monitoring permission in System Settings.")
    }
    public var wheelModeFailed: String {
        text("Fareye iletilemedi, yeniden bağlanınca denenir.", "Couldn't reach the mouse. Retries when it reconnects.")
    }

    /// The same in both, so that it can be found in either.
    public var languagePicker: String { "Dil / Language" }
    public var systemLanguage: String { text("Sistem", "System") }

    public var restoreDefaults: String { text("Varsayılanlara dön", "Restore defaults") }
    public var restoreDefaultsQuestion: String {
        text("Tüm fare ayarları varsayılana dönsün mü?", "Restore all mouse settings to their defaults?")
    }
    public var cancel: String { text("Vazgeç", "Cancel") }

    /// E.g. "1,25x" in Turkish and "1.25x" in English.
    public func speedValue(_ speed: Double) -> String {
        speed.formatted(.number.precision(.fractionLength(0...2)).locale(Locale(identifier: language.rawValue))) + "x"
    }

    public func title(_ mode: WheelMode) -> String {
        switch mode {
        case .unchanged: text("Olduğu gibi", "Leave as is")
        case .ratchet: text("Kademeli", "Ratchet")
        case .freeSpin: text("Serbest", "Free spin")
        }
    }

    public func title(_ preset: ThumbPreset) -> String {
        switch preset {
        case .navigation: text("Pencerelerde gezinme", "Window navigation")
        case .media: text("Medya", "Media")
        }
    }

    // MARK: Actions

    public var windowActions: String { text("Pencereler", "Windows") }
    public var navigationActions: String { text("Gezinme", "Navigation") }
    public var mediaActions: String { text("Medya", "Media") }
    public var otherActions: String { text("Diğer", "Other") }

    public func title(_ action: Action.Kind) -> String {
        switch action {
        case .spaceLeft: text("Soldaki masaüstü", "Move left a space")
        case .spaceRight: text("Sağdaki masaüstü", "Move right a space")
        case .missionControl: text("Mission Control", "Mission Control")
        case .appExpose: text("App Exposé", "App Exposé")
        case .showDesktop: text("Masaüstünü göster", "Show desktop")
        case .smartZoom: text("Smart Zoom", "Smart Zoom")
        case .back: text("Geri", "Back")
        case .forward: text("İleri", "Forward")
        case .middleClick: text("Orta tık", "Middle click")
        case .playPause: text("Oynat / duraklat", "Play / pause")
        case .previousTrack: text("Önceki parça", "Previous track")
        case .nextTrack: text("Sonraki parça", "Next track")
        case .volumeUp: text("Sesi aç", "Volume up")
        case .volumeDown: text("Sesi kıs", "Volume down")
        case .mute: text("Sesi kapat", "Mute")
        case .screenshot: text("Ekran görüntüsü", "Screenshot")
        case .customShortcut: text("Özel kısayol", "Custom shortcut")
        case .nothing: text("Hiçbir şey yapma", "Do nothing")
        }
    }

    // MARK: Shortcuts

    public var recordShortcut: String { text("Kısayol kaydet…", "Record shortcut…") }
    public var pressKey: String { text("Tuşa bas…", "Press a key…") }
    public var spaceKey: String { text("Boşluk", "Space") }
    public func unnamedKey(_ keyCode: UInt16) -> String { text("Tuş \(keyCode)", "Key \(keyCode)") }

    /// Read out by VoiceOver. `button` is what the shortcut is for.
    public func shortcutLabel(button: String, shortcut: String) -> String {
        text("\(button), özel kısayol: \(shortcut)", "\(button), custom shortcut: \(shortcut)")
    }
}
