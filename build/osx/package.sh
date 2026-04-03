#!/usr/bin/env bash
# QB Studio — macOS Packaging Script
# .app bundle → kod imzala → .dmg ve .zip oluştur → notarize

set -e

ARCH="${VSCODE_ARCH:-x64}"
QB_VERSION="${QB_VERSION:-1.0.0}"
QUALITY="${QUALITY:-stable}"
APP_NAME="QB Studio"
BUNDLE_ID="com.qbplatform.qbstudio"

if [ "$QUALITY" = "insider" ]; then
  APP_NAME="QB Studio - Insider"
  BUNDLE_ID="com.qbplatform.qbstudio-insider"
fi

echo "=== macOS Packaging: $APP_NAME v$QB_VERSION ($ARCH) ==="
mkdir -p dist

cd vscode

# VS Code'un gulp package task'ını kullan
echo ">>> .app bundle oluşturuluyor..."
node_modules/.bin/gulp vscode-darwin-"$ARCH" --max_old_space_size=4096

# Çıktı klasörü
APP_PATH="$(pwd)/../VSCode-darwin-$ARCH/QB Studio.app"

if [ ! -d "$APP_PATH" ]; then
  # Alternatif path
  APP_PATH="$(ls -d /tmp/vscode-*-darwin-"$ARCH"/*.app 2>/dev/null | head -1)"
fi

if [ -z "$APP_PATH" ] || [ ! -d "$APP_PATH" ]; then
  echo "HATA: .app bundle bulunamadı"
  exit 1
fi

cd ..

# ── Kod imzalama (Apple Developer sertifikası varsa) ────────
SIGN=false
if [ -n "$CERTIFICATE_OSX_P12_DATA" ] && [ -n "$CERTIFICATE_OSX_P12_PASSWORD" ]; then
  SIGN=true
  echo ">>> Kod imzalanıyor..."

  KEYCHAIN_PATH="$RUNNER_TEMP/qbstudio-sign.keychain"
  KEYCHAIN_PWD="$(openssl rand -hex 16)"

  security create-keychain -p "$KEYCHAIN_PWD" "$KEYCHAIN_PATH"
  security set-keychain-settings -lut 21600 "$KEYCHAIN_PATH"
  security unlock-keychain -p "$KEYCHAIN_PWD" "$KEYCHAIN_PATH"

  echo "$CERTIFICATE_OSX_P12_DATA" | base64 --decode -o "$RUNNER_TEMP/cert.p12"
  security import "$RUNNER_TEMP/cert.p12" \
    -k "$KEYCHAIN_PATH" \
    -P "$CERTIFICATE_OSX_P12_PASSWORD" \
    -T /usr/bin/codesign \
    -T /usr/bin/productsign

  security list-keychain -d user -s "$KEYCHAIN_PATH"
  security set-key-partition-list -S apple-tool:,apple: \
    -s -k "$KEYCHAIN_PWD" "$KEYCHAIN_PATH"

  # .app imzala
  codesign --deep --force --options runtime \
    --sign "$CERTIFICATE_OSX_NEW_ID" \
    --entitlements "build/osx/entitlements.plist" \
    "$APP_PATH"
fi

# ── .dmg oluştur ────────────────────────────────────────────
echo ">>> .dmg oluşturuluyor..."
DMG_NAME="QBStudio-${QB_VERSION}-darwin-${ARCH}.dmg"
DMG_PATH="dist/$DMG_NAME"

# hdiutil ile .dmg
TEMP_DMG="$RUNNER_TEMP/qbstudio-temp.dmg"
hdiutil create \
  -volname "QB Studio" \
  -srcfolder "$APP_PATH" \
  -ov -format UDZO \
  "$DMG_PATH"

# ── Notarize (sertifika + Apple ID varsa) ───────────────────
if [ "$SIGN" = "true" ] && [ -n "$APPLE_ID" ]; then
  echo ">>> Apple Notarization gönderiliyor..."
  xcrun notarytool submit "$DMG_PATH" \
    --apple-id "$APPLE_ID" \
    --team-id "$APPLE_TEAM_ID" \
    --password "$APPLE_APP_SPECIFIC_PASSWORD" \
    --wait

  echo ">>> Notarization ticket staple ediliyor..."
  xcrun stapler staple "$DMG_PATH"
fi

# ── .zip oluştur (portable) ─────────────────────────────────
echo ">>> .zip oluşturuluyor..."
ZIP_NAME="QBStudio-${QB_VERSION}-darwin-${ARCH}.zip"
(cd "$(dirname "$APP_PATH")" && zip -r "$(pwd)/../dist/$ZIP_NAME" "QB Studio.app")

echo ""
echo "=== Paketleme tamamlandı ==="
ls -lh dist/
