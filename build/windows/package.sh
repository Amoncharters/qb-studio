#!/usr/bin/env bash
# QB Studio — Windows Packaging Script
# .exe (System + User installer) + .msi + .zip oluşturur

set -e

ARCH="${VSCODE_ARCH:-x64}"
QB_VERSION="${QB_VERSION:-1.0.0}"
QUALITY="${QUALITY:-stable}"

echo "=== Windows Packaging: QB Studio v$QB_VERSION ($ARCH) ==="
mkdir -p dist

cd vscode

echo ">>> Windows paketi oluşturuluyor..."
node_modules/.bin/gulp "vscode-win32-$ARCH-archive" --max_old_space_size=4096 || true
node_modules/.bin/gulp "vscode-win32-$ARCH-setup" --max_old_space_size=4096 || true
node_modules/.bin/gulp "vscode-win32-$ARCH-user-setup" --max_old_space_size=4096 || true

cd ..

# Artifact'ları dist klasörüne taşı
find . -name "*.exe" -not -path "./dist/*" -exec cp {} dist/ \; 2>/dev/null || true
find . -name "*.msi" -not -path "./dist/*" -exec cp {} dist/ \; 2>/dev/null || true
find . -name "*.zip" -not -path "./dist/*" -exec cp {} dist/ \; 2>/dev/null || true

# İsimlendir
for f in dist/*.exe; do
  [ -f "$f" ] || continue
  BASE=$(basename "$f" .exe)
  if echo "$BASE" | grep -qi "user"; then
    mv "$f" "dist/QBStudio-${QB_VERSION}-win32-${ARCH}-user-setup.exe"
  else
    mv "$f" "dist/QBStudio-${QB_VERSION}-win32-${ARCH}-setup.exe"
  fi
done

for f in dist/*.zip; do
  [ -f "$f" ] || continue
  mv "$f" "dist/QBStudio-${QB_VERSION}-win32-${ARCH}.zip"
done

echo ""
echo "=== Windows paketleme tamamlandı ==="
ls -lh dist/
