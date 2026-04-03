#!/usr/bin/env bash
# ==========================================================
# QB Studio — Ana Build Scripti
# Kullanım: ./build.sh [stable|insider]
# ==========================================================

set -e

QUALITY="${1:-stable}"
export QUALITY
export VSCODE_VERSION="${VSCODE_VERSION:-1.99.0}"
export QB_VERSION="1.0.0"

echo "======================================"
echo "  QB STUDIO BUILD"
echo "  Quality: $QUALITY | v$QB_VERSION"
echo "  Base: VS Code $VSCODE_VERSION"
echo "======================================"

# Gereksinimler kontrol
for cmd in node npm python3 git; do
  if ! command -v "$cmd" &>/dev/null; then
    echo "HATA: $cmd bulunamadı"
    exit 1
  fi
done

NODE_VERSION=$(node --version | cut -d'v' -f2 | cut -d'.' -f1)
if [ "$NODE_VERSION" -lt 20 ]; then
  echo "HATA: Node.js 20+ gerekli (mevcut: $NODE_VERSION)"
  exit 1
fi

# VS Code hazırla + patch uygula
bash prepare_vscode.sh

cd vscode

# Node modüllerini yükle
echo ">>> npm install..."
npm install

# Build
echo ">>> Derleniyor... (10-20 dk sürebilir)"
NODE_OPTIONS="--max-old-space-size=8192" npm run compile

echo ""
echo "=== BUILD TAMAMLANDI ==="
echo "Sonraki adım: prepare_assets.sh ile paketleme"
