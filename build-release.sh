#!/bin/bash
# 打 Release 包：./build-release.sh [版本号]
# 产物：dist/antigravity-mac-patch-v<版本>.zip + .sha256
set -euo pipefail
cd "$(dirname "$0")"

VER="${1:-$(cat VERSION | tr -d '[:space:]')}"
NAME="antigravity-mac-patch-v${VER}"

echo "== 打包 ${NAME} =="
rm -rf dist
mkdir -p "dist/$NAME"

# 只把用户需要的文件放进 Release，维护者文件（tools/、MAINTAINING.md 等）不进包
cp -R LICENSE NOTICE README.md VERSION \
      patch_antigravity.py fix-antigravity.command docs vendor "dist/$NAME/"

# 清理可能的缓存
find "dist/$NAME" -name '__pycache__' -type d -exec rm -rf {} + 2>/dev/null || true
find "dist/$NAME" -name '.DS_Store' -delete 2>/dev/null || true

cd dist
zip -r -X "$NAME.zip" "$NAME" >/dev/null
if command -v shasum >/dev/null 2>&1; then
  shasum -a 256 "$NAME.zip" > "$NAME.zip.sha256"
else
  sha256sum "$NAME.zip" > "$NAME.zip.sha256"
fi

echo "✓ dist/$NAME.zip"
cat "$NAME.zip.sha256"
