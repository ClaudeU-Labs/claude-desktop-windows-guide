# 网络、DNS、TLS 与代理诊断

> 适用范围：连接超时、证书错误、DNS 失败、公司代理或应用能打开但请求失败的 Windows 用户。
> Last verified: 2026-08-03
> 边界：只做网络路径与策略诊断，不规避地区、账号、设备、组织或安全控制。

## 先记录错误层级

| 层级 | 常见信号 | 含义 |
| --- | --- | --- |
| DNS | 找不到主机、名称解析失败 | 域名未解析到地址 |
| TCP | 超时、连接被拒绝 | 到目标端口的连接未建立 |
| TLS | 证书链、自签名、握手失败 | 加密连接或组织检查链异常 |
| HTTP | 401、403、429、5xx | 已连接到服务，由服务返回状态 |
| 应用 | 白屏、登录循环、MCP 断开 | 还需结合应用日志和配置 |

不要把所有问题都称为“网络不通”。HTTP 401/403 已经说明请求到达了某个服务。

## DNS 与端口

```powershell
Resolve-DnsName claude.ai
Test-NetConnection claude.ai -Port 443
```

在公司网络中，如果解析结果或证书与个人网络不同，应先联系网络管理员确认安全代理和允许域。不要用修改 hosts 或关闭安全软件来掩盖根因。

## HTTP 与 TLS

```powershell
curl.exe -I --max-time 15 https://claude.ai/
curl.exe -I --max-time 15 https://www.anthropic.com/
```

记录状态码、失败阶段和时间，不要在命令中加入 Token、Cookie 或 Authorization header。

证书错误常见来源：

- Windows 根证书或系统时间异常；
- 公司 TLS 检查代理使用组织证书；
- 应用进程没有信任组织证书链；
- 安全软件拦截连接；
- 目标域名与证书名称不一致。

正确处理通常是让管理员修复证书部署或允许策略，而不是关闭验证。

## 代理分层

```powershell
netsh winhttp show proxy
Get-ChildItem Env: | Where-Object Name -Match '^(HTTP|HTTPS|NO)_PROXY$'
```

Windows 可能同时存在：

- WinHTTP 代理；
- 当前用户的系统代理；
- 环境变量代理；
- 应用自身代理；
- 公司 VPN 或安全代理。

一个层级可用不代表另一个层级也可用。报告问题时说明“浏览器、PowerShell、Claude Desktop、Claude Code”中哪些能访问、哪些不能访问。

## 401、403 与连接错误的分界

- 无法完成 DNS/TCP/TLS：继续本页排查。
- 收到 401/403：进入 [认证错误识别](auth-errors.md)。
- 收到 429：等待响应给出的重试时间，检查账户或组织限额。
- 收到 5xx：先查看对应服务的官方状态，再做有界重试。

不要通过频繁重试、切换身份或更改地区信息来处理策略性拒绝。

## 可安全分享的网络证据

- 命令名称和时间；
- DNS 成功/失败，不必公开完整内网地址；
- TCP 443 成功/失败；
- HTTP 状态码；
- 证书颁发者是否为组织证书；
- 是否存在代理，但隐藏用户名、密码和内部主机名。

完整脱敏清单见 [日志与隐私](logs-and-privacy.md)。
