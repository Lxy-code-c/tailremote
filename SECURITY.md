# Security

TailRemote 能对 tailnet 内设备发起远程桌面与网络唤醒，请把它当作高权限运维工具。

- 默认只监听 `127.0.0.1`；暴露到 tailnet 时务必设置 `-token`，并用 Tailscale ACL 限制来源设备。
- 目标 IP 经过私网/tailnet 段校验，端口经过白名单；VNC 仅 5900–5999。
- 不接受用户提供的任意命令，不执行 shell，不写目标磁盘。
- 令牌只通过 URL 首次换取 HttpOnly Cookie，不写入日志或仓库。
- 发现漏洞请开私密 Security Advisory，不要公开提交利用细节。
