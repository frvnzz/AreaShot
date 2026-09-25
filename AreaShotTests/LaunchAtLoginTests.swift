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
        #expect(LaunchAtLogin.action(for: status) == expected)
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
}
