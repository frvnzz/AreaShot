# AreaShot

A tiny macOS menu bar app that starts a selection screenshot, like pressing **⌘⇧4**, with one click.

## Usage

| Action | Result |
| --- | --- |
| Click the viewfinder icon | Start a selection screenshot. Drag to select, press Space to switch to window mode, press Esc to cancel. |
| Right-click (or Control-click) | Menu: Capture Selection, Launch at Login, Quit |
| ⌘-drag the icon out of the menu bar | Quit AreaShot |

Screenshots follow your regular macOS Screenshot settings for save location, floating thumbnail, and so on. AreaShot has no Dock icon and no windows.

## Install

1. Download `AreaShot-<version>.dmg` from the [latest release](https://github.com/frvnzz/AreaShot/releases/latest).
2. Open the DMG and drag **AreaShot** into **Applications**.
3. Open AreaShot. It isn't notarized by Apple, so macOS blocks the first launch:
   - Open **System Settings → Privacy & Security**, scroll down, and click **Open Anyway** next to the AreaShot message.
   - Or run `xattr -dr com.apple.quarantine /Applications/AreaShot.app` in Terminal, then open it again.
4. Optional: right-click the menu bar icon and choose **Launch at Login**.

Requires macOS 14 or later. It runs natively on both Apple silicon and Intel Macs.

## Privacy and permissions

AreaShot only starts macOS's own `/usr/sbin/screencapture -i -p` when you click the icon or choose **Capture Selection**. It never captures anything by itself.

- **Screen Recording:** macOS gives this permission to the app that starts `screencapture`, so the first capture may ask you to allow AreaShot. The permission covers the whole screen, but AreaShot uses it only for captures you start. You can revoke it at any time in System Settings → Privacy & Security → Screen & System Audio Recording.
- **No network access.** No analytics, no update checks, no background activity.
- **No other permissions:** no Accessibility, no keyboard monitoring or global hotkeys, no clipboard or file access. Screenshots go wherever your macOS Screenshot settings put them. AreaShot never reads them.
- **Launch at Login** is off by default and only turns on when you choose it. It uses the system Login Items list, so you can also remove it in System Settings → General → Login Items.

AreaShot is ad-hoc signed, not signed with an Apple Developer ID. macOS ties the Screen Recording permission to the exact build, so you'll need to grant it again after each update or rebuild. If the old entry stays in the list, remove it with **−** before you add AreaShot again.

## Build

Open `AreaShot.xcodeproj` in Xcode and run it, or build from the command line:

```sh
xcodebuild -project AreaShot.xcodeproj -scheme AreaShot -configuration Release -derivedDataPath build build
cp -R build/Build/Products/Release/AreaShot.app /Applications/
```

The first capture may ask for **Screen Recording** permission (see [Privacy and permissions](#privacy-and-permissions)).

## Release

Releases are built and published by GitHub Actions when you push a version tag:

1. Set `MARKETING_VERSION` in the Xcode project, for example `1.1.0`, following [Semantic Versioning](https://semver.org). Also increase `CURRENT_PROJECT_VERSION` (the build number) by one.
2. Move the `Unreleased` entries in `CHANGELOG.md` into a new `## [1.1.0] - YYYY-MM-DD` section.
3. Commit, then tag and push:
   ```sh
   git tag -a v1.1.0 -m "AreaShot 1.1.0"
   git push origin main --follow-tags
   ```

The workflow checks that the tag matches the app version, runs `scripts/release.sh`, and publishes the DMG, zip and checksums. It uses that version's CHANGELOG section as the release notes. You can run `scripts/release.sh` locally to test packaging; the output goes to `build/release/`.

## App icon

The app icon is generated from the `camera.viewfinder` SF Symbol:

```sh
swift scripts/make-icon.swift
```
