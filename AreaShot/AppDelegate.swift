import AppKit
import ServiceManagement

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private(set) var statusItem: NSStatusItem!
    private let capture: SelectionCapture
    private let launchAtLoginItem = NSMenuItem(
        title: String(localized: "Launch at Login"), action: #selector(toggleLaunchAtLogin), keyEquivalent: "")

    private(set) lazy var menu: NSMenu = {
        let menu = NSMenu()
        menu.addItem(withTitle: String(localized: "Capture Selection"), action: #selector(captureSelection), keyEquivalent: "").target = self
        menu.addItem(.separator())
        launchAtLoginItem.target = self
        menu.addItem(launchAtLoginItem)
        menu.addItem(.separator())
        menu.addItem(withTitle: String(localized: "About AreaShot"), action: #selector(showAbout), keyEquivalent: "").target = self
        // No target: terminate(_:) travels the responder chain to NSApp.
        menu.addItem(withTitle: String(localized: "Quit AreaShot"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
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
        button.toolTip = String(localized: "AreaShot — click to capture a selection, right-click for options")
        // VoiceOver reads the help text instead of the tooltip, which mentions right-clicking.
        button.setAccessibilityLabel(String(localized: "AreaShot"))
        button.setAccessibilityHelp(String(localized: "Captures a selection of the screen. For more options, choose Show Menu from the Actions menu."))
        button.target = self
        button.action = #selector(statusItemClicked)
        // Mouse down lets right-click and Control-click open the menu on press, like other menus in the menu bar.
        button.sendAction(on: [.leftMouseDown, .leftMouseUp, .rightMouseDown])
        // VoiceOver can't right-click, so offer the menu in its Actions menu (VO-Command-Space).
        button.setAccessibilityCustomActions([
            NSAccessibilityCustomAction(name: String(localized: "Show Menu"), target: self, selector: #selector(showMenuForAccessibility))
        ])
    }

    /// Opening AreaShot again while it runs (e.g. from Spotlight) starts a capture,
    /// so it stays usable when the notch hides the icon.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        captureSelection()
        return false
    }

    @objc private func showMenuForAccessibility() -> Bool {
        showMenuAfterPress()
        return true
    }

    @objc private func statusItemClicked() {
        switch StatusItemClick(event: NSApp.currentEvent, isVoiceOverEnabled: NSWorkspace.shared.isVoiceOverEnabled) {
        case .capture:
            captureSelection()
        case .showMenu:
            showMenu()
        case .showMenuAfterPress:
            showMenuAfterPress()
        case .ignore:
            break
        }
    }

    private func showMenu() {
        launchAtLoginItem.state = LaunchAtLogin.menuState(for: SMAppService.mainApp.status)
        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    /// The menu blocks until it closes. Open it after returning, so the assistive app isn't left waiting on the press.
    private func showMenuAfterPress() {
        DispatchQueue.main.async { self.showMenu() }
    }

    @objc private func captureSelection() {
        do {
            try capture.start()
        } catch {
            showAlert(String(localized: "Couldn’t start a screenshot"), error: error)
        }
    }

    @objc private func showAbout() {
        let link = URL(string: "https://github.com/frvnzz/AreaShot")!
        let credits = NSAttributedString(string: "github.com/frvnzz/AreaShot", attributes: [
            .link: link,
            .font: NSFont.systemFont(ofSize: NSFont.smallSystemFontSize),
        ])
        // AreaShot is never the active app, so bring it forward or the panel opens behind other windows.
        NSApp.activate()
        NSApp.orderFrontStandardAboutPanel(options: [.credits: credits])
    }

    @objc private func toggleLaunchAtLogin() {
        let service = SMAppService.mainApp
        let appIsOnReadOnlyVolume = LaunchAtLogin.isOnReadOnlyVolume(Bundle.main.bundleURL)
        do {
            switch LaunchAtLogin.action(for: service.status, appIsOnReadOnlyVolume: appIsOnReadOnlyVolume) {
            case .register:
                try service.register()
            case .unregister:
                try service.unregister()
            case .openSystemSettings:
                SMAppService.openSystemSettingsLoginItems()
            case .moveToApplications:
                let alert = NSAlert()
                alert.messageText = String(localized: "Move AreaShot to Applications first")
                alert.informativeText = String(localized: "AreaShot is running from the disk image or a temporary location, so it can’t open at login. Quit AreaShot, drag it into the Applications folder, and open it from there.")
                present(alert)
            }
        } catch {
            showAlert(String(localized: "Couldn’t change Launch at Login"), error: error)
        }
    }

    private func showAlert(_ message: String, error: any Error) {
        let alert = NSAlert(error: error)
        alert.messageText = message
        // NSAlert(error:) shows the error's description as the message, which the line above replaces.
        alert.informativeText = error.localizedDescription
        present(alert)
    }

    private func present(_ alert: NSAlert) {
        // AreaShot is never the active app, so bring it forward or the alert opens behind other windows.
        NSApp.activate()
        alert.runModal()
    }
}
