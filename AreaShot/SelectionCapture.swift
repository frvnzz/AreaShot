import Foundation

/// Runs the same interactive selection capture as Cmd-Shift-4, honoring the
/// user's Screenshot settings (save location, floating thumbnail, etc.).
@MainActor
final class SelectionCapture {
    /// An absolute path, so a changed PATH can't substitute another binary.
    static let screencaptureURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
    /// `-i`: interactive selection. `-p`: use the Screenshot settings.
    static let screencaptureArguments = ["-i", "-p"]

    private let executableURL: URL
    private let arguments: [String]
    private(set) var process: Process?

    init(executableURL: URL = SelectionCapture.screencaptureURL, arguments: [String] = SelectionCapture.screencaptureArguments) {
        self.executableURL = executableURL
        self.arguments = arguments
    }

    var isRunning: Bool { process?.isRunning == true }

    /// Starts a capture unless one is already running.
    /// - Returns: `false` if a capture was already running.
    @discardableResult
    func start() throws -> Bool {
        guard !isRunning else { return false }

        let process = Process()
        process.executableURL = executableURL
        process.arguments = arguments
        try process.run()
        self.process = process
        return true
    }
}
