import AppKit
import ServiceManagement
import Testing
@testable import AreaShot

struct LaunchAtLoginTests {
    @Test(arguments: [
        (SMAppService.Status.notRegistered, LaunchAtLogin.Action.register),
        (.notFound, .register),
        (.enabled, .unregister),
        (.requiresApproval, .openSystemSettings),
    ])
    func action(status: SMAppService.Status, expected: LaunchAtLogin.Action) {
        #expect(LaunchAtLogin.action(for: status, appIsOnReadOnlyVolume: false) == expected)
    }

    @Test(arguments: [
        (SMAppService.Status.notRegistered, LaunchAtLogin.Action.moveToApplications),
        (.notFound, .moveToApplications),
        // Turning it off or reaching System Settings works from anywhere.
        (.enabled, .unregister),
        (.requiresApproval, .openSystemSettings),
    ])
    func actionOnReadOnlyVolume(status: SMAppService.Status, expected: LaunchAtLogin.Action) {
        #expect(LaunchAtLogin.action(for: status, appIsOnReadOnlyVolume: true) == expected)
    }

    @Test(arguments: [
        (SMAppService.Status.enabled, NSControl.StateValue.on),
        (.notRegistered, .off),
        (.notFound, .off),
        (.requiresApproval, .off),
    ])
    func menuState(status: SMAppService.Status, expected: NSControl.StateValue) {
        #expect(LaunchAtLogin.menuState(for: status) == expected)
    }

    @Test func installedAppIsNotOnReadOnlyVolume() {
        // Otherwise Launch at Login would ask every user to move the app.
        #expect(!LaunchAtLogin.isOnReadOnlyVolume(Bundle.main.bundleURL))
    }
}
