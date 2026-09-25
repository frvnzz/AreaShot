import AppKit
import Testing
@testable import AreaShot

@MainActor
struct StatusItemClickTests {
    private static let now: TimeInterval = 1000

    @Test(arguments: [
        (.leftMouseDown, [], .ignore),
        (.leftMouseUp, [], .capture),
        (.leftMouseUp, .command, .capture),
        (.leftMouseUp, .option, .capture),
        (.leftMouseDown, .control, .showMenu),
        (.leftMouseUp, .control, .ignore),
        (.rightMouseDown, [], .showMenu),
        (.rightMouseUp, [], .ignore),
    ] as [(NSEvent.EventType, NSEvent.ModifierFlags, StatusItemClick)])
    func mouseClick(type: NSEvent.EventType, modifiers: NSEvent.ModifierFlags, expected: StatusItemClick) throws {
        let event = try Self.mouseEvent(type, modifiers: modifiers, timestamp: Self.now - 0.01)
        #expect(StatusItemClick(event: event, isVoiceOverEnabled: false, now: Self.now) == expected)
        #expect(StatusItemClick(event: event, isVoiceOverEnabled: true, now: Self.now) == expected)
    }

    @Test(arguments: [false, true])
    func pressWithoutMouseEvent(isVoiceOverEnabled: Bool) {
        // VoiceOver's VO-Space press and keyboard navigation (Control-F8) may arrive with no current event.
        let expected: StatusItemClick = isVoiceOverEnabled ? .capture : .showMenuAfterPress
        #expect(StatusItemClick(event: nil, isVoiceOverEnabled: isVoiceOverEnabled, now: Self.now) == expected)
    }

    @Test(arguments: [false, true])
    func pressAfterEarlierClickIgnoresThatClick(isVoiceOverEnabled: Bool) throws {
        // NSApp.currentEvent still holds the click that last opened the menu.
        let stale = try Self.mouseEvent(.rightMouseDown, timestamp: Self.now - StatusItemClick.maxEventAge - 1)
        let expected: StatusItemClick = isVoiceOverEnabled ? .capture : .showMenuAfterPress
        #expect(StatusItemClick(event: stale, isVoiceOverEnabled: isVoiceOverEnabled, now: Self.now) == expected)
    }

    @Test func pressDuringOtherEventIsNotAClick() throws {
        let event = try #require(NSEvent.otherEvent(
            with: .applicationDefined, location: .zero, modifierFlags: [], timestamp: Self.now,
            windowNumber: 0, context: nil, subtype: 0, data1: 0, data2: 0
        ))
        #expect(StatusItemClick(event: event, isVoiceOverEnabled: false, now: Self.now) == .showMenuAfterPress)
    }

    private static func mouseEvent(
        _ type: NSEvent.EventType, modifiers: NSEvent.ModifierFlags = [], timestamp: TimeInterval
    ) throws -> NSEvent {
        try #require(NSEvent.mouseEvent(
            with: type, location: .zero, modifierFlags: modifiers, timestamp: timestamp,
            windowNumber: 0, context: nil, eventNumber: 0, clickCount: 1, pressure: 1
        ))
    }
}
