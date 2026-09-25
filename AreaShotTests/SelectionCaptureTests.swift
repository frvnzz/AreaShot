import Foundation
import Testing
@testable import AreaShot

/// Uses `/bin/sleep` in place of `screencapture`, so no real capture starts.
@MainActor
struct SelectionCaptureTests {
    private static let sleep = URL(fileURLWithPath: "/bin/sleep")

    @Test func runsSystemScreencaptureInSelectionModeByDefault() {
        #expect(SelectionCapture.screencaptureURL.path == "/usr/sbin/screencapture")
        #expect(SelectionCapture.screencaptureArguments == ["-i", "-p"])
        #expect(FileManager.default.isExecutableFile(atPath: SelectionCapture.screencaptureURL.path))
    }

    @Test func startLaunchesConfiguredCommand() throws {
        let capture = SelectionCapture(executableURL: Self.sleep, arguments: ["30"])
        defer { stop(capture) }

        #expect(try capture.start())
        #expect(capture.isRunning)
        #expect(capture.process?.executableURL == Self.sleep)
        #expect(capture.process?.arguments == ["30"])
    }

    @Test func startDoesNothingWhileCaptureIsRunning() throws {
        let capture = SelectionCapture(executableURL: Self.sleep, arguments: ["30"])
        defer { stop(capture) }
        try capture.start()
        let first = capture.process

        #expect(try capture.start() == false)
        #expect(capture.process === first)
    }

    @Test func startWorksAgainAfterCaptureEnds() throws {
        let capture = SelectionCapture(executableURL: Self.sleep, arguments: ["0"])
        defer { stop(capture) }
        try capture.start()
        let first = try #require(capture.process)
        first.waitUntilExit()

        #expect(try capture.start())
        #expect(capture.process !== first)
    }

    @Test func startThrowsWhenCommandCannotLaunch() {
        let capture = SelectionCapture(executableURL: URL(fileURLWithPath: "/nonexistent/screencapture"))

        #expect(throws: (any Error).self) { try capture.start() }
        #expect(!capture.isRunning)
        #expect(capture.process == nil)
    }

    private func stop(_ capture: SelectionCapture) {
        guard let process = capture.process, process.isRunning else { return }
        process.terminate()
        process.waitUntilExit()
    }
}
