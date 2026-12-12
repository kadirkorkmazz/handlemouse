import AppKit
import SwiftUI

extension NSWindow {
    /// Kept by the caller and shown again after closing.
    static func settings(store: SettingsStore) -> NSWindow {
        let host = NSHostingController(rootView: SettingsView(store: store))
        // The form scrolls, so it has no natural height to size the window with.
        host.sizingOptions = []
        let window = NSWindow(contentViewController: host)
        window.title = store.strings.settingsTitle
        window.styleMask = [.titled, .closable, .resizable]
        window.isReleasedWhenClosed = false
        // Opens on the current desktop instead of switching to the one it was last used on.
        window.collectionBehavior = .moveToActiveSpace
        window.contentMinSize = NSSize(width: 480, height: 320)
        window.contentMaxSize = NSSize(width: 480, height: 2000)
        let available = (NSScreen.main?.visibleFrame.height ?? 900) - 40
        window.setContentSize(NSSize(width: 480, height: min(960, available)))
        window.center()
        return window
    }
}
