#!/bin/bash
# Construit build/Sossong.app (binaire universel Intel + Apple Silicon) à partir des sources.
# Usage : ./build.sh            → build/Sossong.app
#         ./build.sh --install  → copie aussi dans /Applications et lance l'app
set -euo pipefail
cd "$(dirname "$0")"
APP=build/Sossong.app
MIN=12.0
FW=(-framework Cocoa -framework AVFoundation -framework NaturalLanguage -framework IOKit -framework EventKit -framework ServiceManagement)

rm -rf "$APP"; mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
for arch in x86_64 arm64; do
  echo "→ compilation $arch"
  swiftc -O -target "$arch-apple-macos$MIN" -o "build/Sossong-$arch" Sources/*.swift "${FW[@]}"
done
lipo -create -output "$APP/Contents/MacOS/Sossong" build/Sossong-x86_64 build/Sossong-arm64
rm build/Sossong-x86_64 build/Sossong-arm64
cp Resources/Info.plist "$APP/Contents/Info.plist"
cp Resources/*.json Resources/AppIcon.icns "$APP/Contents/Resources/"
codesign --force --deep -s - "$APP"
echo "✓ $APP"

if [[ "${1:-}" == "--install" ]]; then
  pkill -x Sossong 2>/dev/null || true
  rm -rf /Applications/Sossong.app && cp -R "$APP" /Applications/
  open /Applications/Sossong.app
  echo "✓ installé dans /Applications et lancé"
fi
