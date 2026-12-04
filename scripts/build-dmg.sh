#!/usr/bin/env bash
# Construit une image disque (.dmg) de KeyVault : l'application et un raccourci vers /Applications.
#
# Usage: scripts/build-dmg.sh [Release|Debug]   (défaut : Release)
# Résultat : .build/KeyVault-<version>.dmg
set -euo pipefail
cd "$(dirname "$0")/.."

CONFIG="${1:-Release}"
APP=".build/KeyVaultApp.app"
STAGE=".build/dmg-stage"

# build-app.sh incrémente le numéro de build et écrit la version obtenue.
scripts/build-app.sh "$CONFIG"
VERSION="$(cat .build/last-version)"
DMG=".build/KeyVault-${VERSION}.dmg"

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
