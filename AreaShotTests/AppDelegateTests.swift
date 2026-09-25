import AppKit
import Testing
@testable import AreaShot

/// Checks the running app's delegate, set up by the test host at launch.
@MainActor
struct AppDelegateTests {
    private let delegate: AppDelegate

    init() throws {
        delegate = try #require(NSApp.delegate as? AppDelegate)
    }

    @Test func statusItemIsVisibleAndQuitsWhenRemoved() {
        #expect(delegate.statusItem.isVisible)
        #expect(delegate.statusItem.behavior.contains(.terminationOnRemoval))
    }

    @Test func iconAdaptsToMenuBarAppearance() throws {
        let image = try #require(delegate.statusItem.button?.image)
        #expect(image.isTemplate)
    }

    @Test func iconIsAccessible() throws {
        let button = try #require(delegate.statusItem.button)
        #expect(button.accessibilityLabel() == "AreaShot")
        // VoiceOver can't right-click, so the help must not rely on it.
        let help = try #require(button.accessibilityHelp())
        #expect(help.contains("Show Menu"))
        #expect(!help.localizedCaseInsensitiveContains("right-click"))
        #expect(button.accessibilityCustomActions()?.map(\.name) == ["Show Menu"])
    }

    @Test func menuListsItemsInOrder() {
        let titles = delegate.menu.items.filter { !$0.isSeparatorItem }.map(\.title)
        #expect(titles == ["Capture Selection", "Launch at Login", "About AreaShot", "Quit AreaShot"])
    }

    @Test func everyMenuItemReachesItsAction() throws {
        for item in delegate.menu.items where !item.isSeparatorItem {
            let action = try #require(item.action, "\(item.title) has no action")
            // Quit has no target and relies on the responder chain reaching NSApp.
            let target: AnyObject = item.target ?? NSApp
            // Evaluated outside #expect, which crashes the Swift 6.4 compiler on AnyObject member calls.
            let responds = target.responds(to: action)
            #expect(responds, "\(item.title) can't perform its action")
        }
    }

    @Test func reopeningStartsCapture() {
        let capture = SelectionCapture(executableURL: URL(fileURLWithPath: "/bin/sleep"), arguments: ["30"])
        let reopened = AppDelegate(capture: capture)
        defer {
            capture.process?.terminate()
            capture.process?.waitUntilExit()
        }

        #expect(reopened.applicationShouldHandleReopen(NSApp, hasVisibleWindows: false) == false)
        #expect(capture.isRunning)
    }
}
