import AppKit

/// What a click or accessibility press on the menu bar icon does.
enum StatusItemClick: Equatable {
    case capture
    /// Open the menu now, while the mouse button is still down, like other menus in the menu bar.
    case showMenu
    /// Open the menu after the accessibility press returns. The menu blocks until it closes,
    /// which would leave the assistive app waiting on the press.
    case showMenuAfterPress
    /// Part of a click that another of its events handles.
    case ignore

    /// `NSApp.currentEvent` keeps the last event after it's handled. An older event didn't
    /// send the action, so the action came from an accessibility press.
    static let maxEventAge: TimeInterval = 1

    /// - Parameters:
    ///   - event: The current event when the icon sent its action.
    ///   - isVoiceOverEnabled: Whether VoiceOver is running.
    ///   - now: Seconds since system startup, the clock of `NSEvent.timestamp`.
    init(event: NSEvent?, isVoiceOverEnabled: Bool, now: TimeInterval = ProcessInfo.processInfo.systemUptime) {
        let click = event.flatMap { now - $0.timestamp < Self.maxEventAge ? $0 : nil }
        let isControlClick = click?.modifierFlags.contains(.control) == true

        switch click?.type {
        case .leftMouseDown:
            self = isControlClick ? .showMenu : .ignore
        case .leftMouseUp:
            self = isControlClick ? .ignore : .capture
        case .rightMouseDown:
            self = .showMenu
        case .rightMouseUp:
            self = .ignore
        default:
            // An accessibility press. VoiceOver presses capture and offer the menu as the Show Menu
            // action. Other assistive tech, like menu bar keyboard navigation (Control-F8), has no
            // actions menu, so a press opens the menu, which starts with Capture Selection.
            self = isVoiceOverEnabled ? .capture : .showMenuAfterPress
        }
    }
}
