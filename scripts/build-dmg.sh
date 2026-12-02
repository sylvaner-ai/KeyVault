#!/usr/bin/env bash
# Construit une image disque (.dmg) de KeyVault : l'application et un raccourci vers /Applications.
#
# Usage: scripts/build-dmg.sh [Release|Debug]   (défaut : Release)
# Résultat : .build/KeyVault-<version>.dmg
set -euo pipefail
cd "$(dirname "$0")/.."

CONFIG="${1:-Release}"
VERSION="$(git describe --tags --abbrev=0 2>/dev/null || echo 0.0.0)"
APP=".build/KeyVaultApp.app"
STAGE=".build/dmg-stage"
DMG=".build/KeyVault-${VERSION#v}.dmg"

scripts/build-app.sh "$CONFIG"

echo "==> Assembling $DMG …"
rm -rf "$STAGE" "$DMG"
mkdir -p "$STAGE"
cp -R "$APP" "$STAGE/KeyVault.app"
ln -s /Applications "$STAGE/Applications"

# ULMO : compression LZMA (macOS 10.15+), la plus petite.
hdiutil create -volname "KeyVault" -srcfolder "$STAGE" -ov -format ULMO "$DMG" >/dev/null
rm -rf "$STAGE"

echo "==> Done."
echo "DMG: $(cd "$(dirname "$DMG")" && pwd)/$(basename "$DMG")   (taille : $(du -sh "$DMG" | cut -f1))"
