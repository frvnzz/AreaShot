import AppKit
import ServiceManagement

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var captureProcess: Process?
    private let launchAtLoginItem = NSMenuItem(title: "Launch at Login", action: #selector(toggleLaunchAtLogin), keyEquivalent: "")

    private lazy var menu: NSMenu = {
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
        // Accessibility presses (e.g. VoiceOver) may have no mouse event; treat them as a plain click.
        let event = NSApp.currentEvent
        if event?.type == .rightMouseUp || event?.modifierFlags.contains(.control) == true {
            showMenu()
        } else {
            captureSelection()
        }
    }

    private func showMenu() {
        launchAtLoginItem.state = SMAppService.mainApp.status == .enabled ? .on : .off
        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    /// Runs the same interactive selection capture as Cmd-Shift-4, honoring the
    /// user's Screenshot settings (save location, floating thumbnail, etc.).
    @objc private func captureSelection() {
        guard captureProcess?.isRunning != true else { return }

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
        process.arguments = ["-i", "-p"]
        do {
            try process.run()
            captureProcess = process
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
            switch service.status {
            case .enabled:
                try service.unregister()
            case .requiresApproval:
                // Registered, but switched off in System Settings. Only the user can turn it back on there.
                SMAppService.openSystemSettingsLoginItems()
            default:
                try service.register()
            }
        } catch {
            let alert = NSAlert(error: error)
            alert.messageText = "Couldn’t change Launch at Login"
            NSApp.activate()
            alert.runModal()
        }
    }
}
