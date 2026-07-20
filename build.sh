#!/bin/bash
# Build Caffeinated.app from source. No Xcode project needed.
set -euo pipefail
cd "$(dirname "$0")"

APP="build/Caffeinated.app"
MACOS="$APP/Contents/MacOS"

rm -rf "$APP"
mkdir -p "$MACOS"

echo "Compiling…"
swiftc -O \
    -o "$MACOS/Caffeinated" \
    Sources/*.swift \
    -framework SwiftUI -framework AppKit -framework IOKit

cp Info.plist "$APP/Contents/Info.plist"

mkdir -p "$APP/Contents/Resources"
cp AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"

echo "Ad-hoc signing…"
codesign --force --sign - "$APP" >/dev/null 2>&1 || true

echo "Built $APP ($(du -sh "$APP" | cut -f1))"
