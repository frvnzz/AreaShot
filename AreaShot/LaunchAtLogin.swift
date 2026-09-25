import AppKit
import ServiceManagement

enum LaunchAtLogin {
    /// What choosing Launch at Login does.
    enum Action: Equatable {
        case register
        case unregister
        case openSystemSettings
        case moveToApplications
    }

    static func action(for status: SMAppService.Status, appIsOnReadOnlyVolume: Bool) -> Action {
        switch status {
        case .enabled:
            .unregister
        case .requiresApproval:
            // Registered, but switched off in System Settings. Only the user can turn it back on there.
            .openSystemSettings
        default:
            // Run from the disk image, or from the temporary copy macOS makes of a downloaded app that
            // wasn't moved (App Translocation), the login item would point to a copy that goes away.
            appIsOnReadOnlyVolume ? .moveToApplications : .register
        }
    }

    static func menuState(for status: SMAppService.Status) -> NSControl.StateValue {
        status == .enabled ? .on : .off
    }

    static func isOnReadOnlyVolume(_ url: URL) -> Bool {
        (try? url.resourceValues(forKeys: [.volumeIsReadOnlyKey]).volumeIsReadOnly) == true
    }
}
