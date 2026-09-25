# AreaShot

A tiny macOS menu bar app that starts a selection screenshot, like pressing **⌘⇧4**, with one click.

## Usage

| Action | Result |
| --- | --- |
| Click the viewfinder icon | Start a selection screenshot. Drag to select, press Space to switch to window mode, press Esc to cancel. |
| Right-click (or Control-click) | Menu: Capture Selection, Launch at Login, Quit |
| ⌘-drag the icon out of the menu bar | Quit AreaShot |

Screenshots follow your regular macOS Screenshot settings for save location, floating thumbnail, and so on. AreaShot has no Dock icon and no windows.

## Build

Open `AreaShot.xcodeproj` in Xcode and run it, or build from the command line:

```sh
xcodebuild -project AreaShot.xcodeproj -scheme AreaShot -configuration Release -derivedDataPath build build
cp -R build/Build/Products/Release/AreaShot.app /Applications/
```

Requires macOS 14 or later.

The first capture may ask for **Screen Recording** permission (System Settings → Privacy & Security). The app is ad-hoc signed, so you may need to grant it again after rebuilding.

## App icon

The app icon is generated from the `camera.viewfinder` SF Symbol:

```sh
swift scripts/make-icon.swift
```
