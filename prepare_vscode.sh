#!/usr/bin/env bash
# ==========================================================
# QB Studio — VS Code Fork Hazırlık Scripti
# VSCodium yaklaşımını kullanır: MS repo klonla + patch uygula
# ==========================================================

set -e

VSCODE_VERSION="${VSCODE_VERSION:-1.99.0}"
QB_VERSION="${QB_VERSION:-1.0.0}"
QUALITY="${QUALITY:-stable}"

echo "=== QB Studio Build ==="
echo "VS Code base: $VSCODE_VERSION"
echo "QB Version:   $QB_VERSION"
echo "Quality:      $QUALITY"
echo ""

# ── 1. VS Code kaynak kodunu indir ──────────────────────────
if [ ! -d "vscode" ]; then
  echo ">>> VS Code $VSCODE_VERSION indiriliyor..."
  git clone --depth 1 --branch "$VSCODE_VERSION" \
    https://github.com/microsoft/vscode.git vscode
else
  echo ">>> VS Code zaten mevcut, güncelleniyor..."
  cd vscode && git fetch --depth 1 origin "$VSCODE_VERSION" && \
    git checkout FETCH_HEAD && cd ..
fi

cd vscode

# ── 2. product.json üzerine yaz ─────────────────────────────
echo ">>> product.json güncelleniyor..."
cp ../product.json product.json

# Commit hash ve tarih yerleştir
COMMIT=$(git rev-parse --short HEAD)
DATE=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

# Quality bazlı App ID (GUID üret — sabit tutmak için hardcode)
if [ "$QUALITY" = "insider" ]; then
  WIN32_APPID="{B2CC5BFF-0000-4444-BBBB-111111111111}"
  WIN32_X64_APPID="{B2CC5BFF-0000-4444-BBBB-222222222222}"
  WIN32_ARM64_APPID="{B2CC5BFF-0000-4444-BBBB-333333333333}"
  WIN32_USERAPPID="{B2CC5BFF-0000-4444-BBBB-444444444444}"
  WIN32_X64_USERAPPID="{B2CC5BFF-0000-4444-BBBB-555555555555}"
  WIN32_ARM64_USERAPPID="{B2CC5BFF-0000-4444-BBBB-666666666666}"
else
  WIN32_APPID="{A1BB0000-1111-CCCC-DDDD-111111111111}"
  WIN32_X64_APPID="{A1BB0000-1111-CCCC-DDDD-222222222222}"
  WIN32_ARM64_APPID="{A1BB0000-1111-CCCC-DDDD-333333333333}"
  WIN32_USERAPPID="{A1BB0000-1111-CCCC-DDDD-444444444444}"
  WIN32_X64_USERAPPID="{A1BB0000-1111-CCCC-DDDD-555555555555}"
  WIN32_ARM64_USERAPPID="{A1BB0000-1111-CCCC-DDDD-666666666666}"
fi

# Placeholder'ları gerçek değerlerle değiştir
sed -i.bak "s/{{COMMIT}}/$COMMIT/g" product.json
sed -i.bak "s/{{DATE}}/$DATE/g" product.json
sed -i.bak "s/{{QUALITY}}/$QUALITY/g" product.json
sed -i.bak "s/{{WIN32_APPID}}/$WIN32_APPID/g" product.json
sed -i.bak "s/{{WIN32_X64_APPID}}/$WIN32_X64_APPID/g" product.json
sed -i.bak "s/{{WIN32_ARM64_APPID}}/$WIN32_ARM64_APPID/g" product.json
sed -i.bak "s/{{WIN32_USERAPPID}}/$WIN32_USERAPPID/g" product.json
sed -i.bak "s/{{WIN32_X64_USERAPPID}}/$WIN32_X64_USERAPPID/g" product.json
sed -i.bak "s/{{WIN32_ARM64_USERAPPID}}/$WIN32_ARM64_USERAPPID/g" product.json
rm -f product.json.bak

echo ">>> product.json hazır: commit=$COMMIT date=$DATE"

# ── 3. İkon dosyalarını kopyala ─────────────────────────────
if [ -d "../icons" ] && [ "$(ls ../icons/*.png 2>/dev/null | wc -l)" -gt 0 ]; then
  echo ">>> QB Studio ikonları kopyalanıyor..."
  cp ../icons/qbstudio-512.png resources/linux/code.png 2>/dev/null || true
  cp ../icons/qbstudio-512.png resources/linux/code-snap.png 2>/dev/null || true
  cp ../icons/qbstudio.icns resources/darwin/code.icns 2>/dev/null || true
  cp ../icons/qbstudio.ico resources/win32/code.ico 2>/dev/null || true
  cp ../icons/qbstudio.ico resources/win32/code_70x70.png 2>/dev/null || true
fi

# ── 4. Telemetry temizle ────────────────────────────────────
echo ">>> Telemetry kaldırılıyor..."
# Microsoft telemetry endpoint'lerini boşalt
if command -v jq &>/dev/null; then
  jq 'del(.aiConfig) | .enableTelemetry = false' product.json > product.tmp.json
  mv product.tmp.json product.json
fi

# ── 5. Patch'leri uygula ────────────────────────────────────
apply_patch() {
  local patch_file="$1"
  if [ -f "$patch_file" ]; then
    echo "  Applying: $patch_file"
    git apply --reject "$patch_file" || {
      echo "  WARN: Patch kısmen uygulandı: $patch_file"
    }
  fi
}

echo ">>> Core patch'ler uygulanıyor..."
for p in ../patches/*.patch; do
  apply_patch "$p"
done

echo ">>> $QUALITY patch'leri uygulanıyor..."
for p in ../patches/"$QUALITY"/*.patch; do
  apply_patch "$p"
done

echo ">>> Platform patch'leri uygulanıyor..."
OS_NAME="${OS_NAME:-$(uname -s | tr '[:upper:]' '[:lower:]')}"
case "$OS_NAME" in
  darwin) PATCH_OS="osx" ;;
  linux)  PATCH_OS="linux" ;;
  win32)  PATCH_OS="windows" ;;
  *)      PATCH_OS="$OS_NAME" ;;
esac

for p in ../patches/"$PATCH_OS"/*.patch; do
  apply_patch "$p"
done

echo ""
echo "=== QB Studio hazırlık tamamlandı ==="
cd ..
