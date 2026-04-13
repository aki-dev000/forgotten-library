#!/usr/bin/env bash
# Noto Serif JP (Regular) を game/assets/fonts/ にダウンロードする.
# OFLライセンス、商用配布可。
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST_DIR="${SCRIPT_DIR}/../game/assets/fonts"
DEST_FILE="${DEST_DIR}/NotoSerifJP-Regular.ttf"

URL="https://github.com/notofonts/noto-cjk/raw/main/Serif/Variable/TTF/Subset/NotoSerifJP-VF.ttf"

mkdir -p "${DEST_DIR}"
if [ -f "${DEST_FILE}" ]; then
  echo "already exists: ${DEST_FILE}"
  exit 0
fi

echo "downloading Noto Serif JP → ${DEST_FILE}"
curl -fL "${URL}" -o "${DEST_FILE}"
echo "done. size: $(stat -f%z "${DEST_FILE}" 2>/dev/null || stat -c%s "${DEST_FILE}") bytes"
echo ""
echo "次のステップ:"
echo "  1) Godotエディタで game/project.godot を再インポート"
echo "  2) game/theme/default_theme.tres を開く"
echo "  3) Default Font に game/assets/fonts/NotoSerifJP-Regular.ttf を設定"
