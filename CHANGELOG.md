# Changelog

All notable changes to this project are documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project uses [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.3.0] - 2026-09-25

### Added
- You can open the menu from the keyboard: press **Control-F8** to move to the icons in the menu bar, select AreaShot, and press **Space**. With VoiceOver, VO-Space still starts a capture.
- **About AreaShot** shows a copyright line and a link to the project page.

### Changed
- Right-click and Control-click open the menu as soon as you press, like other menus in the menu bar. You can press, drag to an item, and release.
- If a screenshot can't be started, AreaShot shows an alert explaining why, instead of only beeping.
- If AreaShot is running from the disk image, **Launch at Login** asks you to move it to Applications first, instead of adding a login item that stops working once the disk image is ejected.
- Clicks and accessibility presses on the icon are now told apart more reliably.
- The app's text can now be translated.
- Releases are built and tested with Xcode 27.0, the same version used for development, instead of the build machine's default.

### Fixed
- The alert shown when Launch at Login can't be changed now includes the reason macOS gives.

### Security
- The release workflow builds with read-only repository access. A separate job, which runs none of the repository's code, publishes the release.
- Dependabot waits a week before proposing a new GitHub Actions release, so a compromised release is likely caught first.

## [1.2.1] - 2026-09-25

### Changed
- Added unit tests for capturing, the menu bar icon and its menu, VoiceOver support, and Launch at Login. CI runs them on every push, and a release is only published if they pass.

## [1.2.0] - 2026-09-25

### Added
- Opening AreaShot again while it's running, for example from Spotlight, starts a capture. This helps when the notch hides the icon.
- **About AreaShot** in the menu shows which version you have.

### Changed
- VoiceOver announces the icon as "AreaShot" and explains how to open the menu, instead of mentioning a right-click.

## [1.1.0] - 2026-09-25

### Added
- VoiceOver users can open the menu (Capture Selection, Launch at Login, Quit): press VO-Command-Space on the icon and choose Show Menu.

## [1.0.3] - 2026-09-25

### Security
- Releases are only published from commits on `main`, and only one release workflow runs at a time.

## [1.0.2] - 2026-09-25

### Fixed
- The menu bar icon now comes back when you open AreaShot again after quitting it by ⌘-dragging the icon out of the menu bar. Before, AreaShot kept running with no icon.
- Clicking the icon with VoiceOver or other assistive tools now starts a capture instead of doing nothing.

### Changed
- Smaller app binary: unused code is now stripped when linking.

## [1.0.1] - 2026-09-25

### Fixed
- Launch at Login now opens System Settings → Login Items when it was switched off there, since only you can turn it back on from there.

### Changed
- Releases are built and published by GitHub Actions, and every push is test-built in CI.
- The app is compiled in Swift 6 language mode with full concurrency checking.
- The build number (`CFBundleVersion`) now goes up with each release.

### Security
- GitHub Actions are pinned to full commit SHAs and don't keep the repository token after checkout. Dependabot keeps the pins up to date.

## [1.0.0] - 2026-09-25

### Added
- Menu bar icon that starts a selection screenshot (like ⌘⇧4) when you click it, using your macOS Screenshot settings.
- Right-click menu with Capture Selection, Launch at Login, and Quit.
- ⌘-drag the icon out of the menu bar to quit.
- No Dock icon or windows.
- Universal build for Apple silicon and Intel, macOS 14 or later.

[Unreleased]: https://github.com/frvnzz/AreaShot/compare/v1.3.0...HEAD
[1.3.0]: https://github.com/frvnzz/AreaShot/compare/v1.2.1...v1.3.0
[1.2.1]: https://github.com/frvnzz/AreaShot/compare/v1.2.0...v1.2.1
[1.2.0]: https://github.com/frvnzz/AreaShot/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/frvnzz/AreaShot/compare/v1.0.3...v1.1.0
[1.0.3]: https://github.com/frvnzz/AreaShot/compare/v1.0.2...v1.0.3
[1.0.2]: https://github.com/frvnzz/AreaShot/compare/v1.0.1...v1.0.2
[1.0.1]: https://github.com/frvnzz/AreaShot/compare/v1.0.0...v1.0.1
[1.0.0]: https://github.com/frvnzz/AreaShot/releases/tag/v1.0.0
