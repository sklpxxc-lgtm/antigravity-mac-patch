# 上游同步记录（UPSTREAM）

本项目的补丁逻辑来自上游，**上游更新后本项目的特征码可能会失效**（Antigravity 每次升级都可能改机器码）。
这份文件记录「当前基于哪个版本」以及「怎么同步」。

## 当前基准

| 项目 | 值 |
|---|---|
| 上游仓库 | https://github.com/trustybird/AvenCores-open-antigravity-patcher（原 AvenCores 仓库已不可访问，此为镜像） |
| 收录 commit | `b59258fbc2f4c397e3b752c5a9033b5185bd9641` |
| 备注 | 2026-12-02 检查：`AvenCores/open-antigravity-patcher` 已 404（私有/删除），镜像仓库仍在该 commit |
| 上游提交日期 | 2026-09-25 |
| 上游版本号 | v1.3.8（`vendor/patcher/constants.py` 里的 `VERSION`） |
| 收录方式 | `vendor/` 原样放入 `source/` 的 `main.py` + `patcher/`，另内置 `packaging` |

## 哪些是原样、哪些是我们改的

| 上游文件 | 本项目对应 | 改动 |
|---|---|---|
| `source/main.py`、`source/patcher/**` | `vendor/` | **原样**，只做收录 |
| `patcher/manager/patcher.py`（`MANAGER_GATE_*`） | `patch_antigravity.py` → `MANAGER_GATES` | 移植 |
| `patcher/agy/patcher.py`（`CLI_GATE_*`） | `patch_antigravity.py` → `AGY_GATES` | 移植 |
| `patcher/ide/patcher.py`（`IDE_RE`/`IDE_DONE`） | `patch_antigravity.py` → `IDE_RE`/`IDE_DONE` | 移植 |
| `patcher/vscode/patcher.py`（`PART1_*`/`PART2_*`） | `patch_antigravity.py` → `PART1_ANCHOR_RE`/`PART1_INJECT`/`PART2_RE` | 移植 |
| — | macOS 签名 / TCC / 启动逻辑 | 新增（见下） |

我们**额外解决**的问题（上游没有或实现不同）：

1. 免 `sudo`：TCC「App 管理」按发起 App 授权，`sudo` 会换掉上下文反而失败
2. 签名顺序：先签二进制，再用原 entitlements 签 `.app`（上游用 `codesign --deep`）
3. 超时：`codesign` 放宽到 180 秒（188 MB 二进制上 `--deep` 60 秒有风险）
4. 启动时剔除 `ELECTRON_RUN_AS_NODE=1`（否则 Electron 应用会当 Node 跑、秒退）
5. 备份过期自动轮换 `.old`
6. 中文菜单、`--list` / `--check` / `--target` / `--restore` 命令行

## 什么时候需要同步

出现下面任意情况就该看上游了：

- 补丁报 `pattern not found` 或 `signature not found`（Antigravity 升级改了机器码）
- Antigravity 大版本更新（菜单里显示的版本号变了）
- 上游 README 宣布支持了新版本

## 同步步骤

```bash
# 1) 拉取上游最新源码，自动对比 vendor/
./tools/sync-upstream.sh

# 2) 看它输出的 diff，重点比对这 4 处（见上表）

# 3) 上游有变化时，同步 vendor/（整目录替换）：
#    下载上游 zip 或 git clone，然后
#      cp -R <upstream>/source/patcher vendor/patcher
#      cp <upstream>/source/main.py vendor/main.py

# 4) 把新特征码移植到 patch_antigravity.py 的对应常量

# 5) 更新本文件顶部的 commit / 日期 / 版本号

# 6) 回归测试（见下），通过后发版
```

## 回归测试清单

- [ ] `python3 patch_antigravity.py --list` —— 能发现已安装的目标
- [ ] `python3 patch_antigravity.py --check` —— 状态显示正确
- [ ] 对一个真实目标跑 `--restore` → `--check`（应显示 unpatched）→ 打补丁 → `--check`（应显示 patched）
- [ ] 打完补丁的应用能正常启动（macOS 签名封条没坏）
- [ ] 日志确认 `valid=true`（2.0）或不再出现 Eligibility Check（agy）
- [ ] 用 `.agybak` / `.bak` 还原后应用仍能启动

## 版本号规则

- `VERSION` 主版本随上游大版本走，次版本是我们自己的改动（例如 `1.3.8.1` 表示“基于上游 v1.3.8 的第 1 次本地修订”）
- 每次同步上游后在 `CHANGELOG.md` 记一笔
