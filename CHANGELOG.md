# 更新日志

## 1.0.2 — 2026-12-02

### 文档
- README 只保留用户内容，移除目录结构、上游同步、发版等维护者信息
- 新增 `MAINTAINING.md`（维护者手册：上游同步 + 发版 + 回归清单）
- Release 包不再包含 `tools/`、`build-release.sh`、`CHANGELOG.md`、`MAINTAINING.md`

## 1.0.1 — 2026-12-02

### 文档
- README 改为中英对照（每段一句中文、一句英文）
- 补充双语仓库描述
- 同步上游镜像地址说明

## 1.0.0 — 2026-12-02

首个可发布版本，基于上游 `b59258f`（v1.3.8）。

### 新增

- 快速版 `patch_antigravity.py`：4 个补丁（IDE / 2.0 / agy / VS Code）+ 检查 + 还原
- 中文菜单入口 `fix-antigravity.command`
- `vendor/` 内置上游原版（菜单里的「完整版」，含 `packaging` 依赖）
- macOS 专用处理：免 sudo、二进制+`.app` 分步重签名、`ELECTRON_RUN_AS_NODE` 规避、备份过期轮换
- 命令行：`--list` / `--check` / `--target` / `--restore` / `--menu` / `--version`
- `tools/sync-upstream.sh`：对比上游变化
- `build-release.sh`：打 Release 包
- `UPSTREAM.md` / `NOTICE` / `LICENSE`（GPL-3.0）

### 已验证

- Antigravity 2.0（2.35.x，arm64）：还原 → 打补丁 → 启动 → 日志 `valid=true`
- 菜单、发现、检查、还原

### 未验证

- IDE / `agy` / VS Code 扩展：本机未安装，仅验证了特征码移植与“未安装”分支
