#!/bin/bash
# 对比上游最新源码与本项目 vendor/ 的差异，提示需要同步的特征码。
# 用法：./tools/sync-upstream.sh
set -euo pipefail
cd "$(dirname "$0")/.."

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "== 拉取上游 =="
git clone --depth 1 https://github.com/trustybird/AvenCores-open-antigravity-patcher.git "$TMP/upstream" >/dev/null 2>&1
UP="$(git -C "$TMP/upstream" rev-parse --short HEAD)"
CUR="$(grep -oE '`[0-9a-f]{40}`' MAINTAINING.md | head -1 | tr -d '`' || true)"

echo "上游最新 : $UP"
echo "当前基准 : ${CUR:0:7}（见 MAINTAINING.md）"
echo

echo "== vendor/patcher 与上游 source/patcher 的差异 =="
if diff -rq "vendor/patcher" "$TMP/upstream/source/patcher" >/dev/null 2>&1; then
  echo "  无差异 ✓"
else
  diff -ru "vendor/patcher" "$TMP/upstream/source/patcher" | head -150 || true
fi
echo

echo "== vendor/main.py 与上游 main.py 的差异 =="
if diff -q vendor/main.py "$TMP/upstream/source/main.py" >/dev/null 2>&1; then
  echo "  无差异 ✓"
else
  diff -u vendor/main.py "$TMP/upstream/source/main.py" | head -60 || true
fi
echo

echo "== 上游当前的特征码定义位置（需要同步到 patch_antigravity.py） =="
grep -n "MANAGER_GATE_ARM64\|MANAGER_GATE_X64\|CLI_GATE_X64\|CLI_GATE_ARM64\|^IDE_RE = \|^PART2_RE = " \
  "$TMP/upstream/source/patcher"/*/patcher.py 2>/dev/null | sed 's|.*/source/||' | head -20

echo
echo "有差异时，按 MAINTAINING.md 的「同步步骤」处理。"
