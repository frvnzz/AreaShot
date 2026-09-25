# Contributing

## Build

Open `AreaShot.xcodeproj` in Xcode and run it, or build from the command line:

```sh
xcodebuild -project AreaShot.xcodeproj -scheme AreaShot -configuration Release -derivedDataPath build build
cp -R build/Build/Products/Release/AreaShot.app /Applications/
```

Requires Xcode 27 or later. The app is ad-hoc signed, so macOS asks for Screen Recording permission again after each rebuild.

## Test

Run the unit tests in Xcode with ⌘U, or from the command line:

```sh
xcodebuild test -project AreaShot.xcodeproj -scheme AreaShot -destination 'platform=macOS'
```

The tests use [Swift Testing](https://developer.apple.com/documentation/testing) and run inside the app, so an AreaShot icon appears in the menu bar while they run. They never start a real screenshot or change Launch at Login: capture tests run `/bin/sleep` in place of `screencapture`.

CI builds and tests every push to `main` and every pull request with warnings treated as errors. Releases are only published if the tests pass.

## Release

Releases are built and published by GitHub Actions when you push a version tag:

1. Set `MARKETING_VERSION` in the Xcode project, for example `1.1.0`, following [Semantic Versioning](https://semver.org). Also increase `CURRENT_PROJECT_VERSION` (the build number) by one.
2. Move the `Unreleased` entries in `CHANGELOG.md` into a new `## [1.1.0] - YYYY-MM-DD` section and update the compare links at the bottom.
3. Commit, then tag and push:
   ```sh
   git tag -a v1.1.0 -m "AreaShot 1.1.0"
   git push origin main --follow-tags
   ```

The workflow checks that the tagged commit is on `main` and that the tag matches the app version, then runs `scripts/release.sh`, and publishes the DMG, zip and checksums. It uses that version's CHANGELOG section as the release notes, followed by `.github/release-footer.md`.

You can run `scripts/release.sh` locally to test packaging. The output goes to `build/release/`.

## App icon

The app icon is generated from the `camera.viewfinder` SF Symbol:

```sh
swift scripts/make-icon.swift
```
