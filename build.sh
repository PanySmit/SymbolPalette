#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

CONFIG="${1:-release}"

echo "==> swift build -c $CONFIG"
swift build -c "$CONFIG"

BIN_DIR="$(swift build -c "$CONFIG" --show-bin-path)"
APP="build/SymbolPalette.app"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

cp "$BIN_DIR/SymbolPalette" "$APP/Contents/MacOS/SymbolPalette"
cp Resources/Info.plist "$APP/Contents/Info.plist"
cp Resources/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"

# Ad-hoc signature. Rebuilding changes the cdhash, so macOS may ask for
# accessibility permission again. See README for a stable-signing workaround.
codesign --force --sign - --identifier com.pany.symbolpalette "$APP"

echo "==> built: $PWD/$APP"

# Optional: ./build.sh release install
if [ "${2:-}" = "install" ]; then
  ditto "$APP" /Applications/SymbolPalette.app
  echo "==> installed: /Applications/SymbolPalette.app"
fi
