import AppKit
import ServiceManagement

enum LaunchAtLogin {
    /// What choosing Launch at Login does.
    enum Action: Equatable {
        case register
        case unregister
        case openSystemSettings
    }

    static func action(for status: SMAppService.Status) -> Action {
        switch status {
        case .enabled:
            .unregister
        case .requiresApproval:
            // Registered, but switched off in System Settings. Only the user can turn it back on there.
            .openSystemSettings
        default:
            .register
        }
    }

    static func menuState(for status: SMAppService.Status) -> NSControl.StateValue {
        status == .enabled ? .on : .off
    }
}
