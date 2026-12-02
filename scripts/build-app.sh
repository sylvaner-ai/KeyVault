#!/usr/bin/env bash
# Build a local KeyVault app bundle (.build/KeyVaultApp.app) from the current
# checkout: xcodebuild + manual bundle assembly + ad-hoc signature.
#
# Usage: scripts/build-app.sh [Release|Debug]   (default: Release)
#   Release -> prod vault/keychain (com.keyvault.vault)
#   Debug   -> dev  vault/keychain (com.keyvault.vault.dev)
set -euo pipefail
cd "$(dirname "$0")/.."

CONFIG="${1:-Release}"
VERSION="$(git describe --tags --abbrev=0 2>/dev/null || echo 0.0.0)"
SHORT_VERSION="${VERSION#v}-local"
DD=".build/dd"
PRODUCTS="$DD/Build/Products/$CONFIG"
APP=".build/KeyVaultApp.app"

# Release : on optimise la taille du binaire et on retire le code inutilisé.
SIZE_FLAGS=()
if [ "$CONFIG" = "Release" ]; then
  SIZE_FLAGS=(SWIFT_OPTIMIZATION_LEVEL=-Osize DEAD_CODE_STRIPPING=YES)
fi

echo "==> Building app with xcodebuild ($CONFIG)…"
xcodebuild build -scheme KeyVaultApp -configuration "$CONFIG" \
  -derivedDataPath "$DD" -destination "platform=macOS" \
  CODE_SIGNING_ALLOWED=NO ${SIZE_FLAGS[@]+"${SIZE_FLAGS[@]}"} >/dev/null

echo "==> Assembling $APP …"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$PRODUCTS/KeyVaultApp" "$APP/Contents/MacOS/KeyVaultApp"
if [ "$CONFIG" = "Release" ]; then
  strip -x "$APP/Contents/MacOS/KeyVaultApp"   # retire les symboles locaux
fi
cp assets/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
cp -R "$PRODUCTS"/*.bundle "$APP/Contents/Resources/" 2>/dev/null || true

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>KeyVault</string>
  <key>CFBundleDisplayName</key><string>KeyVault</string>
  <key>CFBundleExecutable</key><string>KeyVaultApp</string>
  <key>CFBundleIdentifier</key><string>com.keyvault.app</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundleVersion</key><string>${SHORT_VERSION}</string>
  <key>CFBundleShortVersionString</key><string>${SHORT_VERSION}</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleDevelopmentRegion</key><string>fr</string>
  <key>CFBundleLocalizations</key><array><string>fr</string></array>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>LSUIElement</key><true/>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST
printf 'APPL????' > "$APP/Contents/PkgInfo"

codesign --force --deep --sign - "$APP" >/dev/null 2>&1 || true

echo "Taille : $(du -sh "$APP" | cut -f1)"
echo "==> Done."
echo "App: $(cd "$(dirname "$APP")" && pwd)/$(basename "$APP")   (config: $CONFIG, version: $SHORT_VERSION)"
