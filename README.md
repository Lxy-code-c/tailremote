> **已被源码级分支取代：** 新主线是 [Lxy-code-c/tailscale-ext](https://github.com/Lxy-code-c/tailscale-ext)，直接基于官方 `tailscale/tailscale v1.106.5` 源码新增 `cmd/tnext`，上游零改动。本仓库 v1.1.0 保留为历史实现，不再单独发版。

# TailRemote

**真实的 Tailscale 节点 + 远程控制台。** 它直接使用官方 [`tailscale/tailscale`](https://github.com/tailscale/tailscale) 源码里的 `tsnet` 与 `LocalAPI` 加入/读取 tailnet，在同一个 Go 进程里提供设备总览、VNC 远程桌面、RDP 连接文件、Wake-on-LAN 远程开机、端口探测、只读文件浏览、全程活动记录与 HTTP 服务直达。

没有演示数据。没有模拟设备。没有假连接。没有 tailnet 时，页面会明确告诉你失败原因。

![首次运行真实状态](docs/screenshot-login.png)

> 上图是首次运行、尚未登录时的真实界面：0 台设备、明确提示后端状态，不塞任何假数据。登录真实 tailnet 后才会出现设备。

[![Go](https://img.shields.io/badge/Go-1.27.4-00ADD8)](https://go.dev) [![Tailscale](https://img.shields.io/badge/tailscale.com-v1.106.5-black)](https://github.com/tailscale/tailscale)

## 它到底是什么

Tailscale 由两部分组成：开源客户端 + 闭源协调服务器（control plane）。本仓库**不假装重写控制面**，而是：

- 以 `tailscale.com v1.106.5` 为依赖，复用官方 NAT 穿透、WireGuard、DERP、MagicDNS、ACL 与 `tsnet`；
- 用 `tsnet` 让本程序自己成为一个真实 tailnet 节点，或用 `LocalAPI` 接管本机已登录的 `tailscaled`；
- 在真实节点之上，增加官方客户端没有集中提供的远程运维能力。

想完全自托管控制面，可把 `-control-url` 指向 [Headscale](https://github.com/juanfont/headscale)。官方 SaaS 控制面不开源，任何声称“复制官方控制台”的项目都只能做到界面相似。

## 功能

| 能力 | 真实性 | 说明 |
| --- | --- | --- |
| 只读文件 | 真实 | `-files` 配置根目录，逐段拒绝符号链接与 `..`，单文件 20 MB；无写入/上传 |
| 设备总览 | 真实 | 读取 `ipnstate.Status`：在线、OS、IPv4/IPv6、直连/DERP、流量、密钥到期、标签 |
| VNC 远程桌面 | 真实 | 浏览器内嵌 noVNC，经本程序 WebSocket 代理到目标 tailnet IP 的 5900–5999；tsnet 模式走用户态拨号器 |
| RDP 远程桌面 | 真实 | 生成原生 `.rdp` 文件，交给 Windows `mstsc`，支持预填用户名与端口 |
| 远程开机 | 真实 | 发送标准 WoL 魔术包（6×0xFF + 16×MAC）到广播 9/7 与目标 IP:9；可等待 3389/5900/22 上线 |
| 访问设备服务 | 真实 | 对 80/3000/5000/8000/8080 开放端口给出 `http://IP:端口` 直达链接 |
| 端口探测 | 真实 | TCP 连接 14 个白名单端口，单次最多 12 个，4 路并发；tsnet 模式经 `tsnet.Dial` |
| 收藏/备注/MAC | 本地 | JSON 原子写入，仅保存在运行本程序的机器 |
| 活动记录 | 本地 | 探测、WoL、RDP、文件下载、备注全部记录，环形保留 80 条 |
| 登录 | 真实 | `tsnet` 模式输出 Tailscale `AuthURL`；本机模式沿用已登录的 tailscaled |

## 只读文件浏览

启动时用 `-files` 指定一个或多个根目录，逗号分隔：

```bash
./tailremote -addr 127.0.0.1:3290 -files "D:/共享/只读资料,/Users/me/Public"
```

页面左侧会出现 **文件** 视图：选根目录、进子目录、点文件名直接下载。没有配置 `-files` 时接口返回 404，不会暴露本机任意路径。

![只读文件](docs/screenshot-files.png)

边界：绝对路径与 `..` 拒绝、逐段拒绝符号链接、只读、单文件 20 MB、目录最多 500 项。文件响应强制 `application/octet-stream` + `Content-Disposition: attachment` + `nosniff`。

## 两种运行模式

### 1. local：接管本机 Tailscale

适合 Windows / macOS / Linux 上已经安装并登录 Tailscale 的机器。

```bash
tailremote -addr 127.0.0.1:3290
```

它通过 LocalAPI 读取状态，远程桌面流量直接走这台机器已有的 tailnet 连接。

### 2. tsnet：本程序自己加入 tailnet

适合服务器、容器、没有安装 Tailscale 的机器。首次运行会给出登录链接：

```bash
TS_AUTHKEY=tskey-auth-xxxx tailremote -tsnet -hostname tailremote -state data/tsnet
```

没有 `TS_AUTHKEY` 时也可以启动，页面/API 会返回 `authUrl`，在浏览器完成登录后状态目录会保存节点身份。**不要把 authkey 写进仓库或聊天记录。**

## 快速开始

需要 Go 1.27.4（`GOTOOLCHAIN=auto` 会自动拉对应工具链）。

```bash
git clone https://github.com/Lxy-code-c/tailremote.git
cd tailremote
go build -trimpath -ldflags="-s -w" -o tailremote .
./tailremote -addr 127.0.0.1:3290
```

打开 <http://127.0.0.1:3290>。默认只监听回环地址，不会把控制台暴露到公网。

### 暴露到 tailnet

```bash
./tailremote -tsnet -hostname ops -token "$TAILREMOTE_TOKEN"
```

`-token` 设置后，首次访问需带 `?token=…`，服务会写入 HttpOnly Cookie 并跳转到无 token 的干净 URL；之后前端同源请求自动携带。通过 HTTPS 反代时加 `-secure-cookie`。未设置 token 时，任何能访问该端口的 tailnet 设备都可操作，建议配合 Tailscale ACL 限制。

## 远程桌面怎么用

1. 在设备详情里点 **VNC 远程桌面**。前提是目标机运行了 VNC Server（如 TigerVNC、RealVNC、macOS 屏幕共享），并监听 5900–5999。
2. 点 **下载 RDP**。Windows 双击 `.rdp` 即可用系统自带远程桌面连接；可加 `?port=3390`、`?username=Administrator` 覆盖端口与用户名。
3. 目标关机时，填好 MAC，点 **远程开机**。程序真实发送魔术包，并可等待 3389/5900/22 上线后再提示。

> 浏览器内嵌 RDP 需要 Apache Guacamole/guacd，本版不做“假 RDP 画面”，而是交回系统原生客户端，保证真能用。

## 安全边界

- 目标 IP 必须属于当前 tailnet：`100.64.0.0/10`、`10/8`、`172.16/12`、`192.168/16`、`fd7a:115c:a1e0::/48`、`fe80::/10`；拒绝回环与公网。
- 端口白名单：22、23、53、80、443、445、3000、3389、5000、5900、8000、8080、8443、9100；单次 ≤12。
- VNC 仅允许 5900–5999。
- 不执行 shell、不调用 nmap、不写入目标设备。
- 文件接口只读：根目录白名单、拒绝符号链接与路径穿越、单文件 20 MB。
- CSP、`X-Frame-Options: DENY`、`nosniff`、同源限制；令牌 Cookie 为 HttpOnly + SameSite=Strict。
- WoL 是二层广播：云主机/跨网段无法直接广播到家庭 LAN，需要目标侧有常开中继或同网段机器。

## API

| 方法 | 路径 | 作用 |
| --- | --- | --- |
| GET | `/api/health` | 进程存活与引擎标识 |
| GET | `/api/overview` | 真实状态快照 |
| GET | `/api/export` | 导出当前快照 JSON |
| POST | `/api/device/{id}/favorite` | 收藏 |
| POST | `/api/device/{id}/notes` | 备注 |
| POST | `/api/device/{id}/mac` | 保存 MAC |
| POST | `/api/device/{id}/probe` | 探测白名单端口 |
| POST | `/api/device/{id}/wol` | 发送魔术包，`?wait=1` 等待上线 |
| GET | `/api/device/{id}/rdp` | 下载 `.rdp` |
| GET | `/api/files?root=&path=` | 列目录；文件路径返回只读下载 |
| GET | `/ws/vnc/{id}?port=5900` | VNC WebSocket 代理 |

## 构建与测试

```bash
make test        # 状态解析、魔术包、私网判定、端口校验、令牌网关
make dist        # Windows/Linux/macOS 双架构六个平台
make smoke       # 启动进程并检查 health/overview
```

已验证：`go test ./...` 全部通过；Windows amd64/arm64、Linux amd64/arm64、macOS amd64/arm64 交叉编译成功。

## 已知限制

- 云主机/本仓库 CI 无法替你登录 tailnet：需要你的 `TS_AUTHKEY`，或在已登录 Tailscale 的机器上用 local 模式。
- 官方控制面闭源；若要完全自建，请部署 Headscale 并使用 `-control-url`。
- 真实远程桌面依赖目标机自己开启 VNC/RDP，程序不会替目标安装服务。
- 真实联调需要两端都在同一 tailnet；单机单元测试不能替代端到端验收。

## 许可证

本仓库新增代码 MIT。`LICENSE-TAILSCALE` 为 Tailscale 客户端 BSD-3-Clause；`public/NOVNC-LICENSE.txt` 为 noVNC (MPL-2.0)。再分发时请保留。

## 与 Tailnet Gateway 的关系

本项目 v1.1.0 已合并原 `tailnet-gateway` 的只读文件与活动审计能力，作为唯一的 Tailscale 扩展主线继续维护。`tailnet-gateway` 仓库已归档，不再单独发版。

保留的能力：设备总览、VNC、RDP、WoL、端口探测、服务直达、文件浏览、活动记录、令牌网关。
