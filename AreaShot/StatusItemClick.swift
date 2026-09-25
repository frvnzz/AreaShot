import AppKit

/// What a click on the menu bar icon does.
enum StatusItemClick: Equatable {
    case capture
    case showMenu

    /// Right-click and Control-click open the menu. Anything else captures, including
    /// accessibility presses (e.g. VoiceOver), which may have no mouse event.
    init(event: NSEvent?) {
        if event?.type == .rightMouseUp || event?.modifierFlags.contains(.control) == true {
            self = .showMenu
        } else {
            self = .capture
        }
    }
}
