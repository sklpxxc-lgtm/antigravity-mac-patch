#!/bin/bash
# 双击运行：Antigravity 补丁工具（macOS）
cd "$(dirname "$0")" || exit 1

if ! command -v python3 >/dev/null 2>&1; then
  echo "✗ 找不到 python3"
  echo "   安装 Xcode Command Line Tools：xcode-select --install"
  read -r -p "按回车关闭…" _
  exit 1
fi

if ! command -v codesign >/dev/null 2>&1; then
  echo "✗ 找不到 codesign，需要先安装 Xcode Command Line Tools："
  echo "    xcode-select --install"
  echo
  read -r -p "按回车关闭…" _
  exit 1
fi

while true; do
  clear
  echo "=================================================="
  echo "  Antigravity 补丁工具  (macOS)"
  echo "=================================================="
  echo
  echo "  1) 快速版 — 4 个功能（推荐）"
  echo "     IDE / 2.0 / CLI(agy) / VS Code 扩展 + 检查 + 还原"
  echo "     免 sudo、纯 Python、arm64/Intel 通用"
  echo
  echo "  2) 完整版 — 上游原版（备用）"
  echo "     带版本检查、更新检查、下载引导、验证码"
  echo
  echo "  0) 退出"
  echo
  echo "  首次使用先看 README.md 的「App 管理权限」一节。"
  echo
  read -r -p "请选择 [1]: " choice
  echo

  case "$choice" in
    2) (cd vendor && python3 main.py) ;;
    0) exit 0 ;;
    *) python3 patch_antigravity.py --menu ;;
  esac

  echo
  read -r -p "按回车返回菜单…" _
done
