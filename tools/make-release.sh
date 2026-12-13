#!/bin/bash
# Builds a release DMG + ZIP in the project root.
# Usage: ./tools/make-release.sh [version]
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION="${1:-0.1.0}"

./build.sh release

STAGE="$(mktemp -d "${TMPDIR:-/tmp}/sp-release.XXXXXX")"
ditto build/SymbolPalette.app "$STAGE/SymbolPalette.app"
ln -s /Applications "$STAGE/Applications"

hdiutil create -volname "SymbolPalette" \
  -srcfolder "$STAGE" \
  -ov -format UDZO \
  "SymbolPalette-$VERSION.dmg" >/dev/null

ditto -c -k --keepParent build/SymbolPalette.app "SymbolPalette-$VERSION.zip"
rm -rf "$STAGE"

echo "==> SymbolPalette-$VERSION.dmg"
echo "==> SymbolPalette-$VERSION.zip"
