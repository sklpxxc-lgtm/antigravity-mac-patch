# 维护者手册（给自己看的）

> 这份文件**不面向普通用户**，只记录同步上游、发版和回归测试的流程。
> 用户看的说明在 `README.md`。

## 项目结构

```
.
├── README.md                 # 用户说明（中英对照）
├── patch_antigravity.py      # 快速版：4 个补丁 + 检查 + 还原
├── fix-antigravity.command   # 双击入口
├── vendor/                   # 上游原版源码（GPL-3.0）+ 内置 packaging
├── docs/                     # 额外文档（远程 agy 部署方案）
├── tools/sync-upstream.sh    # 对比上游变化
├── build-release.sh          # 打 Release 包（只打用户需要的文件）
├── MAINTAINING.md            # 本文件
├── CHANGELOG.md
├── NOTICE                    # 三方归属
└── LICENSE                   # GPL-3.0
```

## 上游基准

| 项目 | 值 |
|---|---|
| 上游仓库 | https://github.com/trustybird/AvenCores-open-antigravity-patcher（镜像；原 AvenCores 仓库已 404） |
| 收录 commit | `b59258fbc2f4c397e3b752c5a9033b5185bd9641` |
| 上游提交日期 | 2026-09-25 |
| 上游版本号 | v1.3.8（`vendor/patcher/constants.py` 的 `VERSION`） |

## 哪些是原样、哪些是移植

| 上游文件 | 本项目对应 | 改动 |
|---|---|---|
| `source/main.py`、`source/patcher/**` | `vendor/` | 原样收录 |
| `patcher/manager/patcher.py`（`MANAGER_GATE_*`） | `patch_antigravity.py` → `MANAGER_GATES` | 移植 |
| `patcher/agy/patcher.py`（`CLI_GATE_*`） | `patch_antigravity.py` → `AGY_GATES` | 移植 |
| `patcher/ide/patcher.py`（`IDE_RE`/`IDE_DONE`） | `patch_antigravity.py` → `IDE_RE`/`IDE_DONE` | 移植 |
| `patcher/vscode/patcher.py`（`PART1_*`/`PART2_*`） | `patch_antigravity.py` → `PART1_ANCHOR_RE`/`PART1_INJECT`/`PART2_RE` | 移植 |
| — | macOS 签名 / TCC / 启动逻辑 | 本项目新增 |

新增解决的问题：

1. 免 `sudo`（TCC「App 管理」按发起 App 授权，`sudo` 会换掉上下文）
2. 先签二进制，再用原 entitlements 签 `.app`（上游用 `codesign --deep`）
3. `codesign` 超时放宽到 180 秒
4. 启动时剔除 `ELECTRON_RUN_AS_NODE=1`
5. 备份过期自动轮换 `.old`
6. 中文菜单 + `--list/--check/--target/--restore/--version`

## 什么时候要同步上游

- 补丁报 `pattern not found` / `signature not found`
- Antigravity 大版本更新
- 上游宣布支持新版本

## 同步步骤

```bash
./tools/sync-upstream.sh          # 拉上游 + 对比 vendor/ + 打印特征码位置
```

有差异时：

1. 同步 `vendor/`：
   ```bash
   cp -R <upstream>/source/patcher vendor/patcher
   cp <upstream>/source/main.py vendor/main.py
   ```
2. 把新特征码移植到 `patch_antigravity.py` 的 `MANAGER_GATES` / `AGY_GATES` / `IDE_RE` / `PART1_*` / `PART2_RE`
3. 更新本文件顶部的 commit / 日期 / 版本
4. 跑回归测试（下）
5. 发版

## 回归测试清单

- [ ] `python3 patch_antigravity.py --list`
- [ ] `python3 patch_antigravity.py --check`
- [ ] `--restore` → `--check`（unpatched）→ 打补丁 → `--check`（patched）
- [ ] 打完补丁应用能正常启动
- [ ] 日志 `valid=true`（2.0）/ `agy` 不再出现 Eligibility Check
- [ ] 还原后应用仍能启动

## 发版

```bash
# 1) 改 VERSION + CHANGELOG.md
echo 1.0.2 > VERSION
$EDITOR CHANGELOG.md

# 2) 提交
git add -A && git commit -m "release: v1.0.2"

# 3) 打 tag 并推送（CI 会自动打 zip + 建 Release）
git tag v1.0.2
git push && git push origin v1.0.2
```

本地预览打包（和 CI 一样）：

```bash
./build-release.sh 1.0.2
# → dist/antigravity-mac-patch-v1.0.2.zip + .sha256
```

**Release zip 只包含用户需要的文件**：`README.md`、`LICENSE`、`NOTICE`、`VERSION`、
`patch_antigravity.py`、`fix-antigravity.command`、`docs/`、`vendor/`。
`tools/`、`build-release.sh`、`CHANGELOG.md`、`MAINTAINING.md` 不会进包。

## 版本号规则

- 跟随上游大版本，后续小版本是自己的修订：`1.3.8.1` = 基于上游 v1.3.8 的第 1 次本地修订
- 纯文档改动也建议 +0.0.1 并发版，保证 Release 里的 README 是最新的

## 2.41.x 适配（2026-12-18）

- 旧固定特征码只覆盖到 ~2.39；2.41.3 arm64 上 `language_server` 的 layout 变了
- 新逻辑：
  1. 先试旧的固定特征码（兼容老版本）
  2. 不命中则用 `vendor/qnix_manager.py`（QNIX-Dev，MIT）的 `gopclntab` 扫描定位 `authclient.(*PersonalAuthValidator).Validate` 里的 `hasValidAuth` 闸门
  3. 版本 >= 2.40 时自动追加等长字段重命名：`ineligible`→`inexigible`、`license_required`→`licenxe_required`、`licenseRequired`→`licenxeRequired`（来自 agy-unlock / confeden 的思路，等长替换、可逆）
  4. macOS 重签名 `.app` 时自动加 `com.apple.security.cs.disable-library-validation`，否则 ad-hoc 重签后 Electron 加载自带 Framework 会被拒
- 实测：Antigravity 2.41.3 arm64，`--restore` → `--check`（unpatched）→ `--target manager` → `--check`（patched）→ 启动成功
