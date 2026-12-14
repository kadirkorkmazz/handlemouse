import Foundation

/// The languages of the app. Raw values are stored.
public enum Language: String, CaseIterable, Sendable {
    // In the order of their names, which is how the menu lists them.
    case german = "de", english = "en", spanish = "es", french = "fr", turkish = "tr"

    /// Follows the first of the languages chosen in macOS, or else is English.
    public init(preferredLanguages: [String]) {
        let first = preferredLanguages.first.flatMap { Locale(identifier: $0).language.languageCode }
        self = first.flatMap { Language(rawValue: $0.identifier) } ?? .english
    }

    /// In the language itself, so that it can be found from any other.
    public var name: String {
        switch self {
        case .german: "Deutsch"
        case .english: "English"
        case .spanish: "Español"
        case .french: "Français"
        case .turkish: "Türkçe"
        }
    }
}

/// Every text the app shows. `text` takes every language, so a translation cannot be left out.
public struct Strings: Equatable, Sendable {
    public let language: Language

    public init(_ language: Language) {
        self.language = language
    }

    private func text(_ turkish: String, _ english: String, de: String, fr: String, es: String) -> String {
        switch language {
        case .turkish: turkish
        case .english: english
        case .german: de
        case .french: fr
        case .spanish: es
        }
    }

    // MARK: Menus and alerts

    public var running: String { text("Çalışıyor", "Running", de: "Aktiv", fr: "Actif", es: "En ejecución") }
    public var accessibilityNeeded: String {
        text(
            "Erişilebilirlik izni gerekli…", "Accessibility permission required…",
            de: "Bedienungshilfen-Zugriff erforderlich…",
            fr: "Autorisation Accessibilité requise…",
            es: "Se necesita el permiso de Accesibilidad…"
        )
    }
    public var openSettings: String {
        text(
            "Ayarlar…", "Settings…",
            de: "Einstellungen…", fr: "Réglages…", es: "Ajustes…"
        )
    }
    public var openAtLogin: String {
        text(
            "Oturum açılınca başlat", "Open at login",
            de: "Bei der Anmeldung öffnen", fr: "Ouvrir avec la session", es: "Abrir al iniciar sesión"
        )
    }
    public var quit: String { text("Çık", "Quit", de: "Beenden", fr: "Quitter", es: "Salir") }
    public var close: String { text("Kapat", "Close", de: "Schließen", fr: "Fermer", es: "Cerrar") }
    public var changeFailed: String {
        text(
            "Ayar değiştirilemedi", "Couldn't change the setting",
            de: "Einstellung konnte nicht geändert werden",
            fr: "Impossible de modifier le réglage",
            es: "No se ha podido cambiar el ajuste"
        )
    }
    public var ok: String { text("Tamam", "OK", de: "OK", fr: "OK", es: "Aceptar") }

    // MARK: Settings window

    public var settingsTitle: String {
        text(
            "HandleMouse Ayarları", "HandleMouse Settings",
            de: "HandleMouse-Einstellungen", fr: "Réglages de HandleMouse", es: "Ajustes de HandleMouse"
        )
    }

    public var thumbButton: String {
        text(
            "Başparmak tuşu", "Thumb button",
            de: "Daumentaste", fr: "Bouton du pouce", es: "Botón del pulgar"
        )
    }
    public var optionsPlusWarning: String {
        text(
            "Logi Options+ açık, bu tuşu kendine alıyor.", "Logi Options+ is running and takes over this button.",
            de: "Logi Options+ läuft und übernimmt diese Taste.",
            fr: "Logi Options+ est ouvert et prend le contrôle de ce bouton.",
            es: "Logi Options+ está abierto y toma el control de este botón."
        )
    }
    public var preset: String { text("Hazır set", "Preset", de: "Vorlage", fr: "Préréglage", es: "Preajuste") }
    public var customPreset: String { text("Özel", "Custom", de: "Eigene", fr: "Personnalisé", es: "Personalizado") }
    public var swipeLeft: String {
        text(
            "Sola kaydır", "Swipe left",
            de: "Nach links bewegen", fr: "Glisser à gauche", es: "Deslizar a la izquierda"
        )
    }
    public var swipeRight: String {
        text(
            "Sağa kaydır", "Swipe right",
            de: "Nach rechts bewegen", fr: "Glisser à droite", es: "Deslizar a la derecha"
        )
    }
    public var swipeUp: String {
        text(
            "Yukarı kaydır", "Swipe up",
            de: "Nach oben bewegen", fr: "Glisser vers le haut", es: "Deslizar hacia arriba"
        )
    }
    public var swipeDown: String {
        text(
            "Aşağı kaydır", "Swipe down",
            de: "Nach unten bewegen", fr: "Glisser vers le bas", es: "Deslizar hacia abajo"
        )
    }
    public var click: String { text("Tıkla", "Click", de: "Klicken", fr: "Cliquer", es: "Clic") }
    public var sensitivity: String {
        text(
            "Hassasiyet", "Sensitivity",
            de: "Empfindlichkeit", fr: "Sensibilité", es: "Sensibilidad"
        )
    }
    public var lowSensitivity: String { text("Az", "Low", de: "Gering", fr: "Faible", es: "Baja") }
    public var highSensitivity: String { text("Çok", "High", de: "Hoch", fr: "Élevée", es: "Alta") }

    public var otherButtons: String {
        text(
            "Diğer tuşlar", "Other buttons",
            de: "Andere Tasten", fr: "Autres boutons", es: "Otros botones"
        )
    }
    public var forwardButton: String {
        text(
            "İleri tuşu", "Forward button",
            de: "Vorwärts-Taste", fr: "Bouton Suivant", es: "Botón Adelante"
        )
    }
    public var backButton: String {
        text(
            "Geri tuşu", "Back button",
            de: "Zurück-Taste", fr: "Bouton Précédent", es: "Botón Atrás"
        )
    }
    public var wheelButton: String {
        text(
            "Tekerlek tuşu", "Wheel button",
            de: "Mausradtaste", fr: "Bouton de la molette", es: "Botón de la rueda"
        )
    }

    public var wheel: String {
        text(
            "Tekerlek", "Scroll wheel",
            de: "Scrollrad", fr: "Molette", es: "Rueda de desplazamiento"
        )
    }
    public var thumbWheel: String {
        text(
            "Yan tekerlek", "Thumb wheel",
            de: "Daumenrad", fr: "Molette du pouce", es: "Rueda del pulgar"
        )
    }
    public var linearMouseWarning: String {
        text(
            "LinearMouse da açık, kaydırmayı ikisi birden değiştirir.",
            "LinearMouse is also running. Both change scrolling.",
            de: "LinearMouse läuft auch. Beide ändern das Scrollen.",
            fr: "LinearMouse est aussi ouvert. Les deux modifient le défilement.",
            es: "LinearMouse también está abierto. Ambos cambian el desplazamiento."
        )
    }
    public var reverseDirection: String {
        text(
            "Yönü ters çevir", "Reverse direction",
            de: "Richtung umkehren", fr: "Inverser le sens", es: "Invertir la dirección"
        )
    }
    public var speed: String { text("Hız", "Speed", de: "Tempo", fr: "Vitesse", es: "Velocidad") }
    public var smoothScrolling: String {
        text(
            "Yumuşak kaydırma", "Smooth scrolling",
            de: "Sanftes Scrollen", fr: "Défilement fluide", es: "Desplazamiento suave"
        )
    }
    public var wheelMode: String {
        text(
            "Dönüş", "Wheel mode",
            de: "Radmodus", fr: "Mode de la molette", es: "Modo de la rueda"
        )
    }
    public var mouseNotConnected: String {
        text(
            "Fare bu Mac'e bağlanınca uygulanır.", "Applied when the mouse connects to this Mac.",
            de: "Wird angewendet, wenn die Maus mit diesem Mac verbunden ist.",
            fr: "Appliqué quand la souris se connecte à ce Mac.",
            es: "Se aplica cuando el ratón se conecta a este Mac."
        )
    }
    public var inputMonitoringNeeded: String {
        text(
            "Sistem Ayarları'nda Giriş İzleme izni gerekli.",
            "Requires Input Monitoring permission in System Settings.",
            de: "Erfordert „Eingabeüberwachung“ in den Systemeinstellungen.",
            fr: "Nécessite « Surveillance de l’entrée » dans Réglages Système.",
            es: "Requiere «Monitorización de los dispositivos de entrada» en Ajustes del Sistema."
        )
    }
    public var wheelModeFailed: String {
        text(
            "Fareye iletilemedi, yeniden bağlanınca denenir.", "Couldn't reach the mouse. Retries when it reconnects.",
            de: "Maus nicht erreichbar. Neuer Versuch beim nächsten Verbinden.",
            fr: "Souris injoignable. Nouvel essai à la reconnexion.",
            es: "No se pudo contactar con el ratón. Se reintentará al reconectarlo."
        )
    }

    /// Has the English word in every language, so that it can be found from any of them.
    public var languagePicker: String {
        text("Dil / Language", "Language", de: "Sprache / Language", fr: "Langue / Language", es: "Idioma / Language")
    }
    public var systemLanguage: String { text("Sistem", "System", de: "System", fr: "Système", es: "Sistema") }

    public var restoreDefaults: String {
        text(
            "Varsayılanlara dön", "Restore defaults",
            de: "Standardwerte wiederherstellen",
            fr: "Rétablir les réglages par défaut",
            es: "Restaurar valores por defecto"
        )
    }
    public var restoreDefaultsQuestion: String {
        text(
            "Tüm fare ayarları varsayılana dönsün mü?", "Restore all mouse settings to their defaults?",
            de: "Alle Mauseinstellungen auf die Standardwerte zurücksetzen?",
            fr: "Rétablir tous les réglages de la souris par défaut ?",
            es: "¿Restaurar todos los ajustes del ratón a sus valores por defecto?"
        )
    }
    public var cancel: String { text("Vazgeç", "Cancel", de: "Abbrechen", fr: "Annuler", es: "Cancelar") }

    /// E.g. "1.25x" in English and "1,25x" in the others.
    public func speedValue(_ speed: Double) -> String {
        speed.formatted(.number.precision(.fractionLength(0...2)).locale(Locale(identifier: language.rawValue))) + "x"
    }

    public func title(_ mode: WheelMode) -> String {
        switch mode {
        case .unchanged: text("Olduğu gibi", "Leave as is", de: "Unverändert", fr: "Ne pas modifier", es: "Sin cambios")
        case .ratchet: text("Kademeli", "Ratchet", de: "Rasterung", fr: "Cran par cran", es: "Con muescas")
        case .freeSpin: text("Serbest", "Free spin", de: "Freilauf", fr: "Rotation libre", es: "Giro libre")
        }
    }

    public func title(_ preset: ThumbPreset) -> String {
        switch preset {
        case .navigation: text(
            "Pencerelerde gezinme", "Window navigation",
            de: "Fensternavigation", fr: "Navigation entre les fenêtres", es: "Navegación entre ventanas"
        )
        case .media: text("Medya", "Media", de: "Medien", fr: "Multimédia", es: "Multimedia")
        }
    }

    // MARK: Actions

    public var windowActions: String { text("Pencereler", "Windows", de: "Fenster", fr: "Fenêtres", es: "Ventanas") }
    public var navigationActions: String {
        text(
            "Gezinme", "Navigation",
            de: "Navigation", fr: "Navigation", es: "Navegación"
        )
    }
    public var mediaActions: String { text("Medya", "Media", de: "Medien", fr: "Multimédia", es: "Multimedia") }
    public var otherActions: String { text("Diğer", "Other", de: "Andere", fr: "Autres", es: "Otros") }

    public func title(_ action: Action.Kind) -> String {
        switch action {
        case .spaceLeft: text(
            "Soldaki masaüstü", "Move left a space",
            de: "Space links", fr: "Espace de gauche", es: "Espacio de la izquierda"
        )
        case .spaceRight: text(
            "Sağdaki masaüstü", "Move right a space",
            de: "Space rechts", fr: "Espace de droite", es: "Espacio de la derecha"
        )
        case .missionControl: text(
            "Mission Control", "Mission Control",
            de: "Mission Control", fr: "Mission Control", es: "Mission Control"
        )
        case .appExpose: text("App Exposé", "App Exposé", de: "App-Exposé", fr: "App Exposé", es: "App Exposé")
        case .showDesktop: text(
            "Masaüstünü göster", "Show desktop",
            de: "Schreibtisch anzeigen", fr: "Afficher le bureau", es: "Mostrar el escritorio"
        )
        case .smartZoom: text(
            "Smart Zoom", "Smart Zoom",
            de: "Intelligentes Zoomen", fr: "Zoom intelligent", es: "Zoom inteligente"
        )
        case .back: text("Geri", "Back", de: "Zurück", fr: "Précédent", es: "Atrás")
        case .forward: text("İleri", "Forward", de: "Vorwärts", fr: "Suivant", es: "Adelante")
        case .middleClick: text("Orta tık", "Middle click", de: "Mittelklick", fr: "Clic du milieu", es: "Clic central")
        case .playPause: text(
            "Oynat / duraklat", "Play / pause",
            de: "Wiedergabe / Pause", fr: "Lecture / pause", es: "Reproducir / pausar"
        )
        case .previousTrack: text(
            "Önceki parça", "Previous track",
            de: "Vorheriger Titel", fr: "Piste précédente", es: "Pista anterior"
        )
        case .nextTrack: text(
            "Sonraki parça", "Next track",
            de: "Nächster Titel", fr: "Piste suivante", es: "Pista siguiente"
        )
        case .volumeUp: text("Sesi aç", "Volume up", de: "Lauter", fr: "Augmenter le volume", es: "Subir el volumen")
        case .volumeDown: text("Sesi kıs", "Volume down", de: "Leiser", fr: "Baisser le volume", es: "Bajar el volumen")
        case .mute: text("Sesi kapat", "Mute", de: "Ton aus", fr: "Couper le son", es: "Silenciar")
        case .screenshot: text(
            "Ekran görüntüsü", "Screenshot",
            de: "Bildschirmfoto", fr: "Capture d’écran", es: "Captura de pantalla"
        )
        case .customShortcut: text(
            "Özel kısayol", "Custom shortcut",
            de: "Eigener Kurzbefehl", fr: "Raccourci personnalisé", es: "Atajo personalizado"
        )
        case .nothing: text(
            "Hiçbir şey yapma", "Do nothing",
            de: "Nichts tun", fr: "Ne rien faire", es: "No hacer nada"
        )
        }
    }

    // MARK: Shortcuts

    public var recordShortcut: String {
        text(
            "Kısayol kaydet…", "Record shortcut…",
            de: "Aufnehmen…", fr: "Enregistrer…", es: "Grabar atajo…"
        )
    }
    public var pressKey: String {
        text(
            "Tuşa bas…", "Press a key…",
            de: "Taste drücken…", fr: "Appuyez sur une touche…", es: "Pulsa una tecla…"
        )
    }
    public var spaceKey: String { text("Boşluk", "Space", de: "Leertaste", fr: "Espace", es: "Espacio") }
    public func unnamedKey(_ keyCode: UInt16) -> String {
        text(
            "Tuş \(keyCode)", "Key \(keyCode)",
            de: "Taste \(keyCode)", fr: "Touche \(keyCode)", es: "Tecla \(keyCode)"
        )
    }

    /// Read out by VoiceOver. `button` is what the shortcut is for.
    public func shortcutLabel(button: String, shortcut: String) -> String {
        text(
            "\(button), özel kısayol: \(shortcut)", "\(button), custom shortcut: \(shortcut)",
            de: "\(button), eigener Kurzbefehl: \(shortcut)",
            fr: "\(button), raccourci personnalisé : \(shortcut)",
            es: "\(button), atajo personalizado: \(shortcut)"
        )
    }
}
