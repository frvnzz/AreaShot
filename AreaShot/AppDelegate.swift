import AppKit
import ServiceManagement

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private(set) var statusItem: NSStatusItem!
    private let capture: SelectionCapture
    private let launchAtLoginItem = NSMenuItem(title: "Launch at Login", action: #selector(toggleLaunchAtLogin), keyEquivalent: "")

    private(set) lazy var menu: NSMenu = {
        let menu = NSMenu()
        menu.addItem(withTitle: "Capture Selection", action: #selector(captureSelection), keyEquivalent: "").target = self
        menu.addItem(.separator())
        launchAtLoginItem.target = self
        menu.addItem(launchAtLoginItem)
        menu.addItem(.separator())
        menu.addItem(withTitle: "About AreaShot", action: #selector(showAbout), keyEquivalent: "").target = self
        // No target: terminate(_:) travels the responder chain to NSApp.
        menu.addItem(withTitle: "Quit AreaShot", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        return menu
    }()

    init(capture: SelectionCapture = SelectionCapture()) {
        self.capture = capture
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        // Cmd-dragging the icon out of the menu bar quits the app.
        statusItem.behavior = [.removalAllowed, .terminationOnRemoval]
        // Removal persists isVisible = false, so without this the icon would stay hidden after a relaunch.
        statusItem.isVisible = true

        guard let button = statusItem.button else { return }
        let image = NSImage(systemSymbolName: "camera.viewfinder", accessibilityDescription: nil)
        image?.isTemplate = true
        button.image = image
        button.toolTip = "AreaShot — click to capture a selection, right-click for options"
        // VoiceOver reads the help text instead of the tooltip, which mentions right-clicking.
        button.setAccessibilityLabel("AreaShot")
        button.setAccessibilityHelp("Captures a selection of the screen. For more options, choose Show Menu from the Actions menu.")
        button.target = self
        button.action = #selector(statusItemClicked)
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        // VoiceOver can't right-click, so offer the menu in its Actions menu (VO-Command-Space).
        button.setAccessibilityCustomActions([
            NSAccessibilityCustomAction(name: "Show Menu", target: self, selector: #selector(showMenuForAccessibility))
        ])
    }

    /// Opening AreaShot again while it runs (e.g. from Spotlight) starts a capture,
    /// so it stays usable when the notch hides the icon.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        captureSelection()
        return false
    }

    @objc private func showMenuForAccessibility() -> Bool {
        // The menu blocks until it closes. Open it after returning, so VoiceOver isn't left waiting on the action.
        DispatchQueue.main.async { self.showMenu() }
        return true
    }

    @objc private func statusItemClicked() {
        switch StatusItemClick(event: NSApp.currentEvent) {
        case .capture:
            captureSelection()
        case .showMenu:
            showMenu()
        }
    }

    private func showMenu() {
        launchAtLoginItem.state = LaunchAtLogin.menuState(for: SMAppService.mainApp.status)
        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    @objc private func captureSelection() {
        do {
            try capture.start()
        } catch {
            NSSound.beep()
        }
    }

    @objc private func showAbout() {
        // AreaShot is never the active app, so bring it forward or the panel opens behind other windows.
        NSApp.activate()
        NSApp.orderFrontStandardAboutPanel(nil)
    }

    @objc private func toggleLaunchAtLogin() {
        let service = SMAppService.mainApp
        do {
            switch LaunchAtLogin.action(for: service.status) {
            case .register:
                try service.register()
            case .unregister:
                try service.unregister()
            case .openSystemSettings:
                SMAppService.openSystemSettingsLoginItems()
            }
        } catch {
            let alert = NSAlert(error: error)
            alert.messageText = "Couldn’t change Launch at Login"
            NSApp.activate()
            alert.runModal()
        }
    }
}
