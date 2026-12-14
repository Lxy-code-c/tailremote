# Changelog

## 1.1.0 — 2026-12-14

合并 Tailnet Gateway，成为唯一的 Tailscale 扩展。

- 上游升级：`tailscale.com v1.88.4 → v1.106.5`，Go 1.27.4。
- 新增只读文件浏览：`-files` 根目录白名单、拒符号链接/穿越、20 MB 上限、附件下载头。
- 活动记录扩展：文件浏览/下载、WoL、RDP 全部写入本机活动。
- 新增文件视图（响应式，无外部依赖）。
- 新增 6 组文件安全测试；全部测试通过。
- 六平台交叉编译：Windows/Linux/macOS 双架构。

## 1.0.0 — 2026-12-14

首个真实版本。

- 基于 `tailscale.com v1.88.4` 的 `tsnet` / `LocalAPI` 双模式，无演示数据。
- 设备总览：在线、OS、IP、直连/DERP、流量、密钥到期、标签、告警。
- VNC 浏览器远程桌面（noVNC + WebSocket 代理，5900–5999）。
- RDP 原生 `.rdp` 文件下载，支持预填用户名与端口。
- Wake-on-LAN 真实魔术包，支持等待 3389/5900/22 上线。
- 端口探测并发化，HTTP 服务直达链接。
- 访问令牌网关、CSP、私网 IP 守卫、端口白名单。
- 单元测试与 Windows/Linux ARM64/macOS ARM64 交叉编译。
