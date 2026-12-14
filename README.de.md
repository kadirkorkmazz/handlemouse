<div align="center">

<img src="assets/icon.png" width="128" alt="HandleMouse-Symbol">

# HandleMouse

Gesten, Tasten und Scrollen der Logitech MX Master unter macOS, auch über Universal Control.

[![Neueste Version](https://img.shields.io/github/v/release/kadirkorkmazz/handlemouse?label=Version)](https://github.com/kadirkorkmazz/handlemouse/releases/latest)
[![Build](https://github.com/kadirkorkmazz/handlemouse/actions/workflows/build.yml/badge.svg?branch=main)](https://github.com/kadirkorkmazz/handlemouse/actions/workflows/build.yml)
[![MIT-Lizenz](https://img.shields.io/badge/Lizenz-MIT-blue)](LICENSE)

[![Für macOS laden](assets/download-de.svg)](https://github.com/kadirkorkmazz/handlemouse/releases/latest/download/HandleMouse.zip)

macOS 13 oder neuer · Apple Chip und Intel

[English](README.md) | Deutsch | [Español](README.es.md) | [Français](README.fr.md) | [Türkçe](README.tr.md)

</div>

Eine kleine macOS-App für die Menüleiste, für Mäuse der Logitech-MX-Master-Reihe, die mit Logi Options+ verwendet
werden. Mit ihr funktionieren Tasten und Räder auf beiden Macs so, wie du es willst, auch auf dem Mac, den du über
Universal Control erreichst.

Mit Universal Control lässt sich eine Maus an zwei Macs verwenden. Die Einstellungen von Logi Options+ gelten aber nur
auf dem Mac, mit dem die Maus verbunden ist. Auf dem anderen funktionieren die Daumentaste und deine
Scroll-Einstellungen nicht wie eingestellt. HandleMouse tritt für diese Einstellungen an die Stelle von Logi Options+:
Es läuft auf jedem Mac für sich und verarbeitet die Mauseingaben, die dort ankommen. Die Einstellungen nimmst du in
HandleMouse vor, sie werden nicht aus Logi Options+ übernommen.

<img src="assets/settings-de.png" width="400" alt="Das Einstellungsfenster von HandleMouse">

## Funktionen

- **Daumentaste:** gedrückt halten und die Maus nach links, rechts, oben oder unten bewegen, oder nur klicken. Für
  jedes davon lässt sich eine eigene Aktion wählen. Standardmäßig wechselt das zwischen Spaces und öffnet Mission
  Control und App-Exposé.
- **Vorwärts-, Zurück- und Mausradtaste:** je eine Aktion.
- **Aktionen:** Spaces, Mission Control, App-Exposé, Schreibtisch anzeigen, intelligentes Zoomen, zurück und vorwärts,
  Mittelklick, Medien- und Lautstärketasten, Bildschirmfoto oder ein beliebiger Tastaturkurzbefehl, den du aufnimmst.
- **Scrollrad:** Richtung, Tempo, sanftes Scrollen sowie Rasterung oder Freilauf.
- **Daumenrad:** Richtung und Tempo.
- Auf Deutsch, Englisch, Französisch, Spanisch und Türkisch.

Das Trackpad und andere Mäuse bleiben unberührt.

## Voraussetzungen

- macOS 13 oder neuer, auf Apple Chip oder Intel
- Eine Maus der Logitech-MX-Master-Reihe, über Bluetooth verbunden. USB-Empfänger werden nicht unterstützt.

## Installation

1. Lade `HandleMouse.zip` von der Seite [Releases](https://github.com/kadirkorkmazz/handlemouse/releases), öffne die
   Datei und bewege HandleMouse in den Ordner „Programme“.
2. Öffne HandleMouse. macOS fragt, ob du eine aus dem Internet geladene App öffnen möchtest. Klicke auf **Öffnen**.
3. Erlaube HandleMouse unter **Systemeinstellungen > Datenschutz & Sicherheit > Bedienungshilfen**. Danach
   funktioniert es von selbst.
4. Schalte Logi Options+ aus, wie unten beschrieben.

HandleMouse hat kein Symbol im Dock. Klicke auf das Maussymbol in der Menüleiste, um **Einstellungen** und **Bei der
Anmeldung öffnen** zu finden.

### Logi Options+ ausschalten

Solange Logi Options+ läuft, übernimmt es die Daumentaste, und HandleMouse sieht sie nicht. Das Fenster zu schließen
reicht nicht, weil ein Teil im Hintergrund weiterläuft. Um diesen Teil zu beenden, gib im Terminal ein:

```
launchctl bootout gui/$(id -u)/com.logi.cp-dev-mgr
```

Nach einem Neustart des Mac ist er wieder da. Wenn du Logi Options+ sonst nicht brauchst, deinstalliere es.

Wenn du eine andere App verwendest, die das Scrollen ändert, etwa LinearMouse, ändere es nur in einer von beiden.

## Berechtigungen und Datenschutz

- **Bedienungshilfen** ist erforderlich. macOS verlangt es, weil HandleMouse Maus- und Tastatureingaben empfängt, sie
  ändert und Aktionen ausführt. Die Tastatur gehört dazu, weil sich die Daumentaste als ⌘Tab meldet.
- **Eingabeüberwachung** kann nur für die Wahl zwischen Rasterung und Freilauf nötig sein, die in der Maus selbst
  gespeichert wird. Falls ja, steht es im Einstellungsfenster.

Eingaben werden auf deinem Mac verarbeitet. HandleMouse zeichnet nicht auf, was du tippst oder tust, und enthält keinen
Code, der eine Verbindung zum Internet herstellt. Es speichert deine Einstellungen und schreibt kurze Notizen in das
Systemprotokoll von macOS, etwa welche Aktion ausgeführt wurde oder dass die Maus verbunden wurde.

## Aktualisieren

Beende HandleMouse, ersetze die App im Ordner „Programme“ und öffne sie.

## Deinstallieren

1. Schalte **Bei der Anmeldung öffnen** im Menü von HandleMouse aus und beende die App.
2. Bewege sie aus dem Ordner „Programme“ in den Papierkorb.
3. Entferne sie aus der Liste „Bedienungshilfen“ und, falls vorhanden, aus „Eingabeüberwachung“.
4. Um auch die Einstellungen zu löschen, gib im Terminal `defaults delete io.github.kadirkorkmazz.handlemouse` ein.

## Einschränkungen

HandleMouse ersetzt nicht den Rest von Logi Options+, etwa Zeigergeschwindigkeit (DPI), Batteriestand oder
Firmware-Updates.

## Aus dem Quellcode bauen

Du brauchst Xcode. Verwendet wurde Version 27.2, andere wurden nicht ausprobiert.

```
swift test
./build.sh
```

Wenn `swift test` XCTest nicht findet, stelle `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer` voran.

`build.sh` erstellt `dist/HandleMouse.app` und `dist/HandleMouse.zip`. Es installiert nichts.
Ohne Developer-ID-Zertifikat wird dein Build ad hoc signiert, und macOS fragt nach jedem Build erneut nach der
Berechtigung für die Bedienungshilfen.

## Lizenz

[MIT](LICENSE). Teile wurden aus [LinearMouse](THIRD_PARTY_NOTICES.md) übernommen und angepasst, ebenfalls unter der
MIT-Lizenz.

Dieses Projekt steht in keiner Verbindung zu Logitech oder Apple.
