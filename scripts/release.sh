#!/bin/zsh
# Builds a universal Release archive of AreaShot and packages it for distribution.
# Output (in build/release): AreaShot-<version>.dmg, AreaShot-<version>.zip, SHA256SUMS.txt
# Usage: scripts/release.sh
set -euo pipefail
cd "$(dirname "$0")/.."

OUT=build/release
ARCHIVE="$OUT/AreaShot.xcarchive"
rm -rf "$OUT"
mkdir -p "$OUT"

xcodebuild archive \
  -project AreaShot.xcodeproj \
  -scheme AreaShot \
  -configuration Release \
  -destination 'generic/platform=macOS' \
  -archivePath "$ARCHIVE" \
  -quiet

APP="$ARCHIVE/Products/Applications/AreaShot.app"
VERSION=$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$APP/Contents/Info.plist")
NAME="AreaShot-$VERSION"

codesign --verify --deep --strict "$APP"
ARCHS=$(lipo -archs "$APP/Contents/MacOS/AreaShot")
echo "Architectures: $ARCHS"
if [[ " $ARCHS " != *" arm64 "* || " $ARCHS " != *" x86_64 "* ]]; then
  echo "error: expected a universal (arm64 + x86_64) binary" >&2
  exit 1
fi

# Zip: ditto preserves bundle metadata, symlinks and code signatures.
ditto -c -k --sequesterRsrc --keepParent "$APP" "$OUT/$NAME.zip"

# DMG: the app plus an Applications shortcut, so users can drag to install.
STAGING="$OUT/dmg"
mkdir -p "$STAGING"
ditto "$APP" "$STAGING/AreaShot.app"
ln -s /Applications "$STAGING/Applications"
hdiutil create -volname "AreaShot $VERSION" -srcfolder "$STAGING" -fs HFS+ -format UDZO -ov "$OUT/$NAME.dmg" -quiet
rm -rf "$STAGING"

(cd "$OUT" && shasum -a 256 "$NAME.dmg" "$NAME.zip" > SHA256SUMS.txt)
echo "Built $NAME:"
ls -lh "$OUT"/*.dmg "$OUT"/*.zip "$OUT"/SHA256SUMS.txt
