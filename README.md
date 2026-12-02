# Antigravity macOS 补丁工具（非官方）

让 Google **Antigravity** 在 macOS 上跳过本地的「地区 / 资格」校验，解决
**登录后提示 `ineligible`、进不去、用不了** 的问题。

> ⚠️ **非官方项目**，与 Google、AvenCores 均无隶属关系。
> 工具只修改本机文件，不改服务器；可能违反 Google 服务条款，账号风险自负。
> 服务端返回的 `403 SUBSCRIPTION_REQUIRED`、`429`、`500` 它解决不了。

---

## 一、它到底改什么

| # | 目标 | 改的东西 | 解决的现象 |
|---|---|---|---|
| 1 | **Antigravity IDE** | `main.js` 里的 `isGoogleInternal` → `true` | IDE 登录后提示地区不支持 |
| 2 | **Antigravity 2.0** | `language_server` 里的 `hasValidAuth` → `true` | 桌面版登录后被判 `ineligible` |
| 3 | **Antigravity CLI（`agy`）** | Go 二进制里关闭 Eligibility Check | 终端里 `agy` 卡在资格校验 |
| 4 | **VS Code 扩展** | `extension.js` 注入 + `isChannelChanged=false` | 扩展反复重下二进制、补丁被覆盖 |

只改 8 个字节 / 一段字符串，**文件长度不变**，全部可还原。
用的是字节特征码定位，不依赖固定偏移，小版本更新通常还能命中。

---

## 二、三分钟上手（照着做就行）

### 第 1 步：下载

从本仓库的 **Releases** 页面下载 `antigravity-mac-patch-vX.Y.Z.zip`，解压到任意目录
（例如「下载」或桌面）。

### 第 2 步：安装命令行工具（只需一次）

打开「终端」（Terminal），粘贴：

```bash
xcode-select --install
```

弹出窗口点「安装」，等它装完（几分钟）。已经装过会提示 `already installed`，直接下一步。

### 第 3 步：给终端开「App 管理」权限（只需一次，**最关键**）

1. 打开 **系统设置 → 隐私与安全性 → App 管理**
2. 点左下角 **`+`**
3. 选择 `/System/Applications/Utilities/Terminal.app`（或你用的终端）
4. 把「终端」右边的开关 **打开**

> 不开这个，打补丁时会报 `Operation not permitted`。`sudo` 也没用，因为这是「按 App 授权」的。

### 第 4 步：关掉 Antigravity

`Cmd+Q` 退出，确认 Dock 里图标下面的小点消失。

### 第 5 步：运行

在解压出来的目录里，**双击 `fix-antigravity.command`**。

- 如果 macOS 提示「无法打开，因为无法验证开发者」：
  **右键点它 → 打开 → 再点「打开」**
- 或者终端里执行：
  ```bash
  xattr -dr com.apple.quarantine fix-antigravity.command
  ```

### 第 6 步：按菜单选

```
1) 快速版 — 4 个功能（推荐）      ← 选这个
2) 完整版 — 上游原版（备用）
```

选 `1` 之后：

```
1) 打补丁 IDE
2) 打补丁 Antigravity 2.0          ← 大多数人选这个
3) 打补丁 CLI (agy)
4) 打补丁 VS Code 扩展
5) 全部打一遍
6) 检查状态
7~10) 还原
```

打完会自动启动应用。看到 `✓` 就成功了。

---

## 三、我该选哪个？

| 你的情况 | 选 |
|---|---|
| 桌面版 Antigravity 登录后提示 ineligible / 进不去 | **2) Antigravity 2.0** |
| 用的是 Antigravity IDE（不是桌面版） | 1) IDE |
| 在终端里用 `agy` | 3) CLI (agy) |
| VS Code 里装了 Google Antigravity 扩展 | 4) VS Code 扩展 |
| 不确定 | 先选 **6) 检查状态**，看它检测到了什么 |

---

## 四、怎么确认成功

```bash
grep 'auth-status' ~/Library/Logs/Antigravity/language_server.log | tail -3
```

看到 `rpc=get_auth_status valid=true` 就是成功（打之前是 `valid=false reason=ineligible`）。

CLI 的话，重新运行 `agy`，不再出现 `Eligibility check failed` 即可。

---

## 五、常见问题（按症状查）

| 症状 | 原因 / 解决 |
|---|---|
| 双击 `.command` 没反应 | 右键 → 打开；或 `xattr -dr com.apple.quarantine fix-antigravity.command` |
| `Operation not permitted` | 没开「App 管理」权限 → 回到第 3 步；改完要**完全退出终端重开** |
| 补丁成功但应用打不开，提示 `sealed resource is missing or invalid` | 重新跑一次（会重新签名）；还不行用菜单 8 还原 |
| 应用一启动就退出、日志没内容 | 环境里有 `ELECTRON_RUN_AS_NODE=1`，用 `env -u ELECTRON_RUN_AS_NODE open /Applications/Antigravity.app` |
| 打完还是 `ineligible` | 拦截在**服务端**（账号资格/订阅），不是本地补丁能解决的 → 需要改账号地区或换账号 |
| 更新后又不能用了 | Antigravity 自动更新会覆盖整个 app，**重跑一次补丁**即可 |
| `pattern not found` / `signature not found` | Antigravity 版本太新，特征码还没适配；**文件不会被改动**，等更新 |
| 我的 Mac 是 Intel | 可以用，脚本 arm64 / x86-64 都支持 |

---

## 六、还原

菜单里选对应的还原项（7~10），或命令行：

```bash
python3 patch_antigravity.py --restore --target manager   # 2.0
python3 patch_antigravity.py --restore --target ide
python3 patch_antigravity.py --restore --target agy
python3 patch_antigravity.py --restore --target vscode
```

备份文件都在原地：`main.js.bak`、`language_server.agybak`、`agy.agybak`、`extension.js.vscodebak`。

---

## 七、命令行用法

```bash
python3 patch_antigravity.py --list             # 检测装了什么
python3 patch_antigravity.py --check            # 查看状态
python3 patch_antigravity.py --target manager   # 只补 2.0
python3 patch_antigravity.py --target all       # 全部补一遍
python3 patch_antigravity.py --menu             # 菜单模式
python3 patch_antigravity.py --version
```

---

## 八、目录结构

```
.
├── fix-antigravity.command   # 双击入口（总菜单）
├── patch_antigravity.py      # 快速版：4 个补丁 + 检查 + 还原
├── vendor/                   # 上游原版源码（GPL-3.0），菜单里的「完整版」
│   ├── main.py
│   ├── patcher/
│   └── packaging/            # 内置依赖
├── docs/                     # 额外文档
├── tools/sync-upstream.sh    # 与上游同步用
├── build-release.sh          # 打 Release 包
├── UPSTREAM.md               # 上游版本记录 + 同步方法
├── CHANGELOG.md
├── NOTICE                    # 第三方归属
└── LICENSE                   # GPL-3.0
```

---

## 九、许可证与致谢

- 本项目：**GPL-3.0**（见 [LICENSE](LICENSE)）
- 补丁逻辑来自 [AvenCores/open-antigravity-patcher](https://github.com/trustybird/AvenCores-open-antigravity-patcher)（GPL-3.0），
  源码收录在 `vendor/`
- 上游声明部分实现参考 [QNIX-Dev/eligibility-antigravity-patcher](https://github.com/QNIX-Dev/eligibility-antigravity-patcher)（MIT）
- 内置依赖 [packaging](https://github.com/pypa/packaging)（Apache-2.0 OR BSD-2-Clause）

完整归属见 [NOTICE](NOTICE)。

---

## 十、给开发者

- 上游更新了怎么同步：见 [UPSTREAM.md](UPSTREAM.md)
- 发版：`./build-release.sh 1.0.0`，然后按 `CHANGELOG.md` 写 release notes
