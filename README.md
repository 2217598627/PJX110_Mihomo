# PJX110_Mihomo

专门适配 **OPPO PJX110** 的 Mihomo 透明代理 KernelSU 模块，支持国内 IP 流量绕过代理核心。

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
| 系统 | Android 16 / ColorOS |
| 架构 | arm64-v8a |
| Root | KernelSU |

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

本项目仅供学习与技术研究使用。请遵守当地法律法规，使用者需自行承担使用风险。
