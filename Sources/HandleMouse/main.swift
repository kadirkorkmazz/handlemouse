import AppKit
import HandleMouseCore
import ServiceManagement

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let store = SettingsStore()
    private lazy var engine = MouseEngine(settings: store.settings)
    private let wheelMode = WheelModeSender()
    private lazy var settingsWindow = NSWindow.settings(store: store)
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private var strings: Strings { store.strings }

    func applicationDidFinishLaunching(_: Notification) {
        statusItem.button?.image = NSImage(systemSymbolName: "computermouse", accessibilityDescription: "HandleMouse")
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu
        NSApp.mainMenu = makeMainMenu()

        let prompt = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        AXIsProcessTrustedWithOptions(prompt)
        wheelMode.onStatus = { [store] in store.wheelModeStatus = $0 }
        store.onChange = { [engine, wheelMode] in
            engine.apply($0)
            if engine.isRunning { wheelMode.apply($0.wheelMode) }
        }
        // The menu bar menu is filled each time it opens, and the settings view follows the store.
        store.onLanguageChange = { [unowned self] in
            NSApp.mainMenu = makeMainMenu()
            settingsWindow.title = strings.settingsTitle
        }
        startWhenPermitted()
    }

    private func startWhenPermitted() {
        if AXIsProcessTrusted(), engine.start() {
            logger.info("started")
            // Not earlier: without the permission, opening the mouse could make macOS ask for another one.
            wheelMode.apply(store.settings.wheelMode)
            return
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in self?.startWhenPermitted() }
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        if engine.isRunning {
            menu.addItem(withTitle: strings.running, action: nil, keyEquivalent: "")
        } else {
            add(strings.accessibilityNeeded, #selector(openPermissions), to: menu)
        }
        menu.addItem(.separator())
        add(strings.openSettings, #selector(openSettings), to: menu, key: ",")
        add(strings.openAtLogin, #selector(toggleLogin), to: menu, on: SMAppService.mainApp.status == .enabled)
        menu.addItem(.separator())
        menu.addItem(withTitle: strings.quit, action: #selector(NSApplication.terminate), keyEquivalent: "q")
    }

    /// Never visible, because the app has no Dock icon, but it makes ⌘W and ⌘Q work in the settings window.
    private func makeMainMenu() -> NSMenu {
        let submenu = NSMenu()
        submenu.addItem(withTitle: strings.close, action: #selector(NSWindow.performClose), keyEquivalent: "w")
        submenu.addItem(withTitle: strings.quit, action: #selector(NSApplication.terminate), keyEquivalent: "q")
        let menu = NSMenu()
        menu.addItem(withTitle: "", action: nil, keyEquivalent: "").submenu = submenu
        return menu
    }

    private func add(_ title: String, _ action: Selector, to menu: NSMenu, key: String = "", on: Bool = false) {
        let item = menu.addItem(withTitle: title, action: action, keyEquivalent: key)
        item.target = self
        item.state = on ? .on : .off
    }

    @objc private func openPermissions() {
        let pane = "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
        NSWorkspace.shared.open(URL(string: pane)!)
    }

    @objc private func openSettings() {
        NSApp.activate(ignoringOtherApps: true)
        settingsWindow.makeKeyAndOrderFront(nil)
    }

    @objc private func toggleLogin() {
        do {
            if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            } else {
                try SMAppService.mainApp.register()
            }
        } catch {
            let alert = NSAlert()
            alert.messageText = strings.changeFailed
            alert.informativeText = error.localizedDescription
            alert.addButton(withTitle: strings.ok)
            NSApp.activate(ignoringOtherApps: true)
            alert.runModal()
        }
    }
}

// Before the delegate, which loads the settings. Until v1.1 the app had another bundle identifier.
UserDefaults.standard.importOnce(SettingsStore.keys, fromDomain: "local.handlemouse")

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
