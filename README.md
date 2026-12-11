# PJX110_Mihomo

专门适配 **OPPO PJX110** 的 Mihomo 透明代理 KernelSU 模块，支持国内 IP 流量绕过代理核心。

> [!WARNING]
> ## ⚠️ 机型专用模块声明
>
> **本模块为 OPPO PJX110（ColorOS 16 / Android 16）专门适配模块。**
>
> | 项目 | 适配版本 |
> |---|---|
> | 机型 | OPPO PJX110 |
> | 系统 | ColorOS V16.0.0（Android 16, API 36） |
> | 版本号 | PJX110_16.0.2.400(CN01) |
> | 内核 | 6.1.118-android14-11-o-g16ddc6ff732a |
> | 架构 | arm64-v8a |
>
> 模块内包含按上述**内核版本**编译的 `ipset` / `iptables` 内核模块（`etc/netfilter/`），
> 并依赖该机型的网络栈与分区布局。**其他机型、其他系统版本刷入需自行测试**，
> 可能出现内核模块加载失败、网络中断、开机异常等问题。
>
> **作者不对本模块产生的任何破坏性行为负责**，包括但不限于：
> 系统无法开机、网络功能失效、数据丢失、设备损坏、账号或订阅信息泄露等。
>
> 刷入即表示你已理解并接受上述风险，并自行承担全部后果。
> **请务必在刷入前完整备份当前系统与模块配置。**

## 特性

- **透明代理**：基于 ATP（AndroidTProxyShell）+ ipset 实现 TPROXY 分流，无需 TUN
- **国内 IP 绕过**：`cn_ipv4.list` 规则集让国内 IP 直连，不经过代理核心，降低延迟与负载
- **面板管理**：内置 Zashboard 面板，通过 `external-controller` 管理节点与规则
- **配置热重载**：inotifyd 监听模块状态与网络变化，自动启停
- **模块自愈**：核心进程异常退出时自动重启

## 设备适配

| 项目 | 说明 |
|---|---|
| 设备 | OPPO PJX110 |
| 系统 | ColorOS V16.0.0 / Android 16（API 36） |
| 版本号 | PJX110_16.0.2.400(CN01) |
| 内核 | 6.1.118-android14-11-o-g16ddc6ff732a |
| 架构 | arm64-v8a |
| Root | KernelSU |

> 以上为本模块的适配基准版本。**其他机型或其他系统版本刷入需自行测试。**

## 安装

1. 从 [Releases](../../releases) 下载最新 `ProxyBox-*.zip`
2. 在 KernelSU 管理器中安装模块
3. 重启设备
4. **配置订阅**：编辑 `/data/adb/modules/ProxyBox/etc/mihomo/config.yaml`，将其中的
   `https://example.com/your-subscription` 替换为你自己的订阅链接
5. 重新启动模块或重启设备

> 模块安装后不会自动拉取订阅。`proxy-providers` 中的地址为占位符，
> 填入真实地址后 mihomo 才会下载节点列表到 `etc/mihomo/proxies/`。

## 面板

```
http://127.0.0.1:9090/ui
```

默认 `external-controller: 0.0.0.0:9090`，`secret` 为空。
如需局域网访问，注意在防火墙中放行并自行设置 `secret`。

## 目录结构

```
ProxyBox/
├── module.prop          模块信息
├── customize.sh         安装脚本（创建软链、生成 service.d 入口）
├── config.sh            公共函数与路径定义
├── service.d.sh         启动流程主体
├── inotifyd.sh          文件/网络事件监听
├── bin/
│   ├── mihomo           代理核心
│   ├── atp              透明代理规则工具
│   ├── ipset            ipset 用户态工具
│   └── ko-loader        内核模块加载器
├── etc/
│   ├── atp/             ATP 配置与国内 IP 列表
│   ├── netfilter/       ipset/iptables 内核模块
│   └── mihomo/
│       ├── config.yaml  主配置
│       ├── rules/       分流规则
│       ├── proxies/     订阅缓存（初始为空文件）
│       └── webroot/     Zashboard 面板
└── log/                 运行日志
```

## 配置要点

- `mixed-port: 7890` — HTTP/SOCKS 混合端口
- `tproxy-port: 1536` — TPROXY 透明代理端口
- `redir-port: 7891` — REDIRECT 透明代理端口
- `dns.enhanced-mode: fake-ip` — fake-ip 模式，避免 DNS 泄露
- `find-process-mode: always` — 按进程匹配规则

国内 IP 分流由 `etc/atp/cn_ipv4.list` 与 ipset 完成，`config.sh` 中 `START_ATP=1` 控制是否启用。

## 声明

本模块使用了以下开源项目，在此致谢：

- [TanakaLun/IPSET_LKM](https://github.com/TanakaLun/IPSET_LKM) — ipset 内核模块
- [CHIZI-0618/AndroidTProxyShell](https://github.com/CHIZI-0618/AndroidTProxyShell) — ATP 透明代理脚本
- [MetaCubeX/mihomo](https://github.com/MetaCubeX/mihomo) — 代理核心

模块原始作者：TanakaLun && 夜间看星辰。本仓库针对 PJX110 做了去敏与适配整理。

## 免责声明

**本模块为 OPPO PJX110（ColorOS 16 / Android 16）专门适配模块。**

- 适配基准：ColorOS V16.0.0（Android 16, API 36）、内核 6.1.118-android14-11-o-g16ddc6ff732a、版本号 PJX110_16.0.2.400(CN01)。
- 其他机型、其他系统版本刷入需自行测试，作者不保证任何兼容性。
- 模块内含为该机型内核编译的内核模块，跨机型使用可能直接导致内核模块加载失败或系统异常。
- **作者不对本模块产生的破坏性行为负责**，包括但不限于系统无法启动、网络中断、数据丢失、设备损坏等。
- 刷入前请务必备份；刷入即视为你已理解并接受全部风险，自行承担一切后果。

本项目仅供学习与技术研究使用。请遵守当地法律法规。
