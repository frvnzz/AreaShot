import AppKit
import Testing
@testable import AreaShot

@MainActor
struct StatusItemClickTests {
    @Test(arguments: [
        (.leftMouseUp, [], .capture),
        (.leftMouseUp, .command, .capture),
        (.leftMouseUp, .option, .capture),
        (.leftMouseUp, .control, .showMenu),
        (.rightMouseUp, [], .showMenu),
    ] as [(NSEvent.EventType, NSEvent.ModifierFlags, StatusItemClick)])
    func mouseClick(type: NSEvent.EventType, modifiers: NSEvent.ModifierFlags, expected: StatusItemClick) throws {
        let event = try #require(NSEvent.mouseEvent(
            with: type, location: .zero, modifierFlags: modifiers, timestamp: 0,
            windowNumber: 0, context: nil, eventNumber: 0, clickCount: 1, pressure: 1
        ))
        #expect(StatusItemClick(event: event) == expected)
    }

    @Test func pressWithoutMouseEventCaptures() {
        // VoiceOver's VO-Space press may arrive with no current event.
        #expect(StatusItemClick(event: nil) == .capture)
    }
}
