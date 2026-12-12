import AppKit
import ServiceManagement

enum Settings {
    static var reverseScroll: Bool {
        get { UserDefaults.standard.bool(forKey: "reverseScroll") }
        set { UserDefaults.standard.set(newValue, forKey: "reverseScroll") }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let engine = MouseEngine()
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

    func applicationDidFinishLaunching(_: Notification) {
        statusItem.button?.image = NSImage(systemSymbolName: "computermouse", accessibilityDescription: "HandleMouse")
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu

        let prompt = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        AXIsProcessTrustedWithOptions(prompt)
        startWhenPermitted()
    }

    private func startWhenPermitted() {
        if AXIsProcessTrusted(), engine.start(reverseScroll: Settings.reverseScroll) {
            logger.info("started")
            return
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in self?.startWhenPermitted() }
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        if engine.isRunning {
            menu.addItem(withTitle: "Çalışıyor", action: nil, keyEquivalent: "")
        } else {
            add("Erişilebilirlik izni gerekli…", #selector(openPermissions), to: menu)
        }
        menu.addItem(.separator())
        add("Tekerlek yönünü ters çevir", #selector(toggleScroll), to: menu, on: Settings.reverseScroll)
        add("Oturum açılınca başlat", #selector(toggleLogin), to: menu, on: SMAppService.mainApp.status == .enabled)
        menu.addItem(.separator())
        menu.addItem(withTitle: "Çık", action: #selector(NSApplication.terminate), keyEquivalent: "q")
    }

    private func add(_ title: String, _ action: Selector, to menu: NSMenu, on: Bool = false) {
        let item = menu.addItem(withTitle: title, action: action, keyEquivalent: "")
        item.target = self
        item.state = on ? .on : .off
    }

    @objc private func openPermissions() {
        let pane = "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
        NSWorkspace.shared.open(URL(string: pane)!)
    }

    @objc private func toggleScroll() {
        let linearMouse = NSRunningApplication.runningApplications(withBundleIdentifier: "com.lujjjh.LinearMouse")
        if !Settings.reverseScroll, !linearMouse.isEmpty {
            show("Önce LinearMouse'u kapat", "İkisi birden yönü çevirirse tekerlek eski haline döner.")
            return
        }
        Settings.reverseScroll.toggle()
        engine.setReverseScroll(Settings.reverseScroll)
    }

    @objc private func toggleLogin() {
        do {
            if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            } else {
                try SMAppService.mainApp.register()
            }
        } catch {
            show("Ayar değiştirilemedi", error.localizedDescription)
        }
    }

    private func show(_ title: String, _ text: String) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = text
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
