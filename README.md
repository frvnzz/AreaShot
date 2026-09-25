# AreaShot

A tiny macOS menu bar app that starts a selection screenshot, like pressing **⌘⇧4**, with one click.

- One click on the menu bar icon starts the capture.
- Uses your macOS Screenshot settings for save location, floating thumbnail, and so on.
- No Dock icon, no settings window, no network access.
- Requires macOS 14 or later. Runs natively on Apple silicon and Intel Macs.

## Install

1. Download `AreaShot-<version>.dmg` from the [latest release](https://github.com/frvnzz/AreaShot/releases/latest).
2. Open the DMG and drag **AreaShot** into **Applications**.
3. Open AreaShot. It isn't notarized by Apple, so macOS blocks the first launch:
   - Open **System Settings → Privacy & Security**, scroll down, and click **Open Anyway** next to the AreaShot message.
   - Or run `xattr -dr com.apple.quarantine /Applications/AreaShot.app` in Terminal, then open it again.
4. Look for the viewfinder icon in the menu bar.

To check your download, put `SHA256SUMS.txt` from the release next to it and run `shasum -a 256 -c SHA256SUMS.txt`.

## Usage

### The menu bar icon

| Action | Result |
| --- | --- |
| **Click** | Start a selection screenshot |
| **Right-click** or **Control-click** | Open the menu: Capture Selection, Launch at Login, About AreaShot, Quit AreaShot |
| **⌘-drag** the icon out of the menu bar | Quit AreaShot |
| Open AreaShot again while it's running, e.g. from Spotlight | Start a selection screenshot |

With **VoiceOver**, press **VO-Space** on the icon to capture, or press **VO-Command-Space** and choose **Show Menu** to open the menu.

With the **keyboard**, press **Control-F8** (on some keyboards **Fn-Control-F8**) to move to the icons at the right of the menu bar, use the arrow keys to select AreaShot, and press **Space** to open the menu.

### While selecting

AreaShot uses the macOS screenshot tool, so the usual ⌘⇧4 controls work:

| Key or action | Result |
| --- | --- |
| Drag | Select an area. The screenshot is taken when you release. |
| **Space** before dragging | Switch to window mode, then click a window to capture it |
| **Option**-click a window | Capture the window without its shadow |
| Hold **Space** while dragging | Move the selection |
| Hold **Shift** while dragging | Lock the width or the height |
| Hold **Option** while dragging | Resize from the center |
| Hold **Control** when you finish | Copy the screenshot to the clipboard instead of saving a file |
| **Esc** | Cancel |

### Quit AreaShot

Right-click the icon and choose **Quit AreaShot**. You can also hold ⌘ and drag the icon out of the menu bar.

To start it again, open AreaShot from Applications, Spotlight or Launchpad.

### Start AreaShot at login

Right-click the icon and choose **Launch at Login**. A checkmark means it's on. Choose it again to turn it off.

It also appears in **System Settings → General → Login Items**. If you switch it off there, choosing **Launch at Login** opens that settings page, because macOS only lets you turn it back on there.

AreaShot has to be in your Applications folder for this. If you opened it straight from the disk image, it asks you to move it first.

### Change where screenshots are saved

AreaShot has no settings of its own. It follows the macOS Screenshot settings:

1. Press **⌘⇧5**.
2. Click **Options** in the toolbar.
3. Choose a folder under **Save to**, or turn **Show Floating Thumbnail** on or off.
4. Press **Esc** to close the toolbar.

The next AreaShot capture uses the new settings.

## Privacy and permissions

AreaShot only starts macOS's own `/usr/sbin/screencapture -i -p` when you click the icon or choose **Capture Selection**. It never captures anything by itself.

- **Screen Recording:** macOS gives this permission to the app that starts `screencapture`, so the first capture may ask you to allow AreaShot. The permission covers the whole screen, but AreaShot uses it only for captures you start. You can revoke it at any time in **System Settings → Privacy & Security → Screen & System Audio Recording**.
- **No network access.** No analytics, no update checks, no background activity.
- **No other permissions:** no Accessibility, no keyboard monitoring or global hotkeys, no clipboard or file access. Screenshots go wherever your macOS Screenshot settings put them. AreaShot never reads them.
- **No stored data.** AreaShot saves no settings or files. Launch at Login is kept by macOS in its Login Items list, and macOS remembers the icon's place in the menu bar.

## Update

To see which version you have, right-click the icon and choose **About AreaShot**.

1. Quit AreaShot.
2. Download the new DMG from the [latest release](https://github.com/frvnzz/AreaShot/releases/latest) and drag AreaShot into Applications. Choose **Replace** when asked.
3. Open AreaShot again.

AreaShot is ad-hoc signed, not signed with an Apple Developer ID. macOS ties the Screen Recording permission to the exact build, so you'll need to allow it again after each update. If the old AreaShot entry stays in the Screen Recording list, remove it with **−** first.

## Uninstall

1. If **Launch at Login** is on, right-click the icon and choose it to turn it off.
2. Quit AreaShot.
3. Move **AreaShot** from Applications to the Trash.
4. Optional: remove AreaShot from **System Settings → Privacy & Security → Screen & System Audio Recording**.
5. Optional: remove the menu bar position macOS remembered for the icon by running `defaults delete com.frvnzz.AreaShot` in Terminal.

Nothing else is left behind.

## Troubleshooting

**I can't find the icon.**
On MacBooks with a notch, macOS hides menu bar icons that don't fit. Quit or hide some other menu bar apps, or hold ⌘ and drag icons to rearrange them. Don't drag AreaShot's icon out of the menu bar, because that quits it. Until then, you can still capture by opening AreaShot again from Spotlight or Applications.

**Screenshots show only the desktop wallpaper, or macOS keeps asking for permission.**
AreaShot doesn't have Screen Recording permission, or you allowed an older build. In **System Settings → Privacy & Security → Screen & System Audio Recording**, remove AreaShot with **−**, then capture again and allow it. You can also reset the permission in Terminal:

```sh
tccutil reset ScreenCapture com.frvnzz.AreaShot
```

**macOS says AreaShot can't be opened.**
It isn't notarized. Follow step 3 under [Install](#install).

**AreaShot says it couldn't start a screenshot.**
AreaShot couldn't start the macOS screenshot tool. Try ⌘⇧4. If that doesn't work either, the problem is with macOS, not AreaShot.

## Building and releasing

See [CONTRIBUTING.md](CONTRIBUTING.md). Changes in each version are listed in [CHANGELOG.md](CHANGELOG.md).
