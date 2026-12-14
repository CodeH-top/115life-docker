# 115life-docker

将 115 官方 Linux 客户端 **115生活 (`115Life_*.deb`)** 封装为开箱即用的 Docker 镜像，提供 **KasmVNC（主推版）** 与 **noVNC（轻量版）** 双版本。

## 核心特性

1. **纯应用全屏 Kiosk 模式**：打开网页即全屏无边框的 **115生活** 主窗口（登录窗随分辨率变化自动居中），隐藏多余 Linux 桌面，关闭窗口自动拉起。
2. **四重登录态持久化（重启/重建不掉登录）**：
   - `HOME`、`XDG_CONFIG_HOME`、`XDG_DATA_HOME`、`XDG_CACHE_HOME` 全部映射至持久化卷 `/config`。
   - 内置 `dbus` + 无密码自动解锁的 `gnome-keyring-daemon`（`org.freedesktop.secrets`），密钥环持久化至 `/config/.local/share/keyrings/`，完美适配 `115Life` 的 `libsecret-1-0`。
   - 持久化 `/config/.machine-id` 同步至 `/etc/machine-id` 与 `/var/lib/dbus/machine-id`，防止容器重建后设备指纹变化导致踢下线。
   - 支持 `PUID`/`PGID`（KasmVNC）与 `USER_ID`/`GROUP_ID`（noVNC）权限映射。
3. **双版本定位**：
   - **KasmVNC (`:latest`, `:kasmvnc`, `:37.2.2-kasmvnc`)**：基于 `Xvnc`，支持自适应分辨率、无损画质、HTTPS 双向无缝剪贴板、Fontconfig 字体锐化与 `UI_SCALE` 高分屏缩放，已内置修复 KasmVNC 1.3.3 `lastActiveAt` 断线报错。Web 端口 `3000` (HTTP) / `3001` (HTTPS)。
   - **noVNC (`:novnc`, `:37.2.2-novnc`)**：基于 `jlesage/baseimage-gui` (`Xvnc`)，体积极简（约 `1.17 GB`），纯 HTTP 免证书警告开箱即用。Web 端口 `5800` (HTTP) / `5900` (VNC)。

## 环境变量

### 通用变量
| 变量名 | 默认值 | 说明 |
|---|---|---|
| `TZ` | `Asia/Shanghai` | 时区 |
| `LANG` | `zh_CN.UTF-8` | 界面语言 |
| `UI_SCALE` | 空 | 高分屏矢量缩放（如 `1.25` / `1.5` / `2`，透传 `AVALONIA_GLOBAL_SCALE_FACTOR` 与 `GDK_SCALE`） |
| `DOWNLOAD_DIR` | `/download` | 容器内下载目录（自动软链至 `~/Downloads`） |
| `AUTO_RESTART_APP` | `true` | 应用退出后自动重新拉起 |
| `APP_EXTRA_ARGS` | 空 | 传给 `/opt/115life/Life115` 的额外启动参数 |

### KasmVNC 版专属变量
| 变量名 | 默认值 | 说明 |
|---|---|---|
| `PUID` / `PGID` | `1000` / `1000` | 运行用户 UID/GID（Unraid 建议 `99` / `100`） |
| `TITLE` | `115生活` | 浏览器标签页标题 |
| `CUSTOM_USER` / `PASSWORD` | 空 | 可选 Web Basic Auth 账号密码（纯内网可留空） |
| `ENABLE_KIOSK` | `true` | 强制全屏无边框模式，隐藏 Linux 桌面 |
| `NO_DECOR` | `true` | 隐藏窗口标题栏装饰 |
| `SUBFOLDER` | `/` | 反向代理子路径 |

### noVNC 版专属变量
| 变量名 | 默认值 | 说明 |
|---|---|---|
| `USER_ID` / `GROUP_ID` | `1000` / `1000` | 运行用户 UID/GID（Unraid 建议 `99` / `100`） |
| `DISPLAY_WIDTH` / `DISPLAY_HEIGHT` | `1920` / `1080` | 虚拟屏幕分辨率 |
| `VNC_PASSWORD` | 空 | 可选 Web/VNC 密码（纯内网可留空） |
| `DARK_MODE` | `1` | 暗黑主题 Web 界面 |
| `KEEP_APP_RUNNING` | `1` | 自动保持应用运行 |

## 四仓库自动发布（GitHub Actions）

在 GitHub 仓库 `Settings -> Secrets and variables -> Actions` 配置以下 Secrets 后，推送 `main` 或在 Actions 页面手动触发即可一次构建双版本并发推送至 **GHCR + Docker Hub + 腾讯云 TCR + 阿里云 ACR**（未配置对应 Secrets 的仓库会自动跳过）：

| 目标仓库 | 需配置的 Secrets | 说明 |
|---|---|---|
| **GHCR** (`ghcr.io`) | 无需配置 | 自动使用内置 `GITHUB_TOKEN` |
| **Docker Hub** | `DOCKERHUB_USERNAME`, `DOCKERHUB_TOKEN` | Token 在 Docker Hub Account Settings → Personal access tokens 生成 |
| **腾讯云 TCR** | `TCR_USERNAME`, `TCR_PASSWORD`, `TCR_NAMESPACE`（可选 `TCR_REGISTRY`，默认 `ccr.ccs.tencentyun.com`） | 腾讯云 TCR 个人版控制台创建命名空间与访问凭证 |
| **阿里云 ACR** | `ACR_USERNAME`, `ACR_PASSWORD`, `ACR_NAMESPACE`（可选 `ACR_REGISTRY`，默认 `registry.cn-hangzhou.aliyuncs.com`） | 阿里云容器镜像服务个人版控制台创建命名空间与固定密码 |
