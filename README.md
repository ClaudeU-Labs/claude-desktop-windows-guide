# Claude Desktop / Claude Code Windows 中文指南

> 适用范围：希望在 Windows 10/11 上安装、配置或排查 Claude Desktop 与 Claude Code 的个人和团队用户。
> Last verified: 2026-08-03
> 项目状态：非官方社区指南；内容按上游版本持续复核。

[English summary](README.en.md) · [15 分钟开始](docs/15-minute-start.md) · [错误索引](docs/error-index.md) · [安全报告](SECURITY.md)

这是一套面向 Windows 用户的独立指南，集中解决安装入口分散、版本判断困难、JSON/PATH 配置易错、MCP 启动失败，以及网络或登录错误难以定位的问题。仓库只包含原创文档、示例和检查规则，不包含 ClaudeU 产品源码、Anthropic 软件、安装包、图标、截图、账号、密钥或绕过访问控制的内容。

如果你只想快速获得已经配置好的 Windows 使用体验，可前往 [下载 ClaudeU](https://claudeu.com/zh-CN/download?utm_source=github&utm_medium=organic&utm_campaign=claude-desktop-windows-guide&utm_content=readme-hero)。ClaudeU 是独立商业产品，不属于本仓库的 CC BY 4.0 许可范围，也不是 Anthropic 官方产品。

## 从这里开始

| 你的情况 | 建议入口 | 预计时间 |
| --- | --- | ---: |
| 第一次在 Windows 上使用 | [15 分钟开始](docs/15-minute-start.md) | 15 分钟 |
| 不确定装的是哪个版本 | [官方安装与版本检查](docs/install-and-version.md) | 5 分钟 |
| 安装、启动或窗口异常 | [Windows、MSIX 与 WebView2](docs/windows-runtime.md) | 10 分钟 |
| JSON、命令或 PATH 报错 | [配置 JSON 与 PATH](docs/configuration.md) | 10 分钟 |
| 连接超时、证书或代理问题 | [网络、DNS、TLS 与代理诊断](docs/network-diagnostics.md) | 10 分钟 |
| 出现 401、403、登录或设备验证 | [认证错误识别](docs/auth-errors.md) | 8 分钟 |
| MCP 服务没有出现或启动失败 | [MCP 基础](docs/mcp-basics.md) | 12 分钟 |
| 更新后出现问题 | [升级与回滚](docs/upgrade-and-rollback.md) | 10 分钟 |
| 准备提交 Issue | [日志与隐私](docs/logs-and-privacy.md) | 5 分钟 |
| 已有错误文字 | [错误索引](docs/error-index.md) | 2 分钟 |

## 15 分钟路径概览

1. 从 Anthropic 官方页面获取当前安装方式，不从网盘或第三方 Release 下载官方程序。
2. 用系统应用信息、应用 About 页面或 `claude --version` 确认当前版本。
3. 检查 Windows 版本、WebView2、AppX/MSIX 状态和所需命令是否可见。
4. 在修改前备份自己的配置，并先验证 JSON 语法。
5. 只添加一个最小 MCP 配置，重启后确认它能被发现。
6. 遇到连接或认证错误时，先分类，再按官方支持范围处理。

完整步骤见 [15 分钟开始](docs/15-minute-start.md)。

## 我们解决什么，不解决什么

| 范围 | 本仓库提供 | 本仓库不提供 |
| --- | --- | --- |
| 安装 | 官方入口、版本确认、Windows 前置条件 | Anthropic 安装包镜像、旧版本二进制 |
| 中文 | 中文指南、术语和排障说明 | 修改或再分发官方界面资源 |
| 网络 | DNS/TLS/代理的只读诊断 | 规避地区、账号、设备或组织策略 |
| 登录 | 401/403/设备验证的原因分类 | 账号共享、验证代过或访问控制规避 |
| MCP | 安全配置结构、PATH 与日志检查 | 捆绑未知 MCP、代管第三方密钥 |
| ClaudeU | 相关场景的商业产品入口 | 在本许可下开放 ClaudeU 产品本体 |

## 文档原则

- **先确认来源**：区分官方文档、当前安装、本机配置和第三方服务。
- **先诊断再修改**：每次只验证一个假设；修改前保留可恢复副本。
- **不承诺无法证明的能力**：地区、账号资格、模型能力和供应商可用性以对应服务条款及实时状态为准。
- **最少披露**：Issue 中只提交经过脱敏的最小日志。
- **版本可追踪**：每页标注适用范围和最后验证日期。

## 官方资源

- [Claude 下载页](https://claude.ai/download)
- [Claude Code 文档](https://code.claude.com/docs/)
- [Anthropic 支持的国家与地区](https://www.anthropic.com/supported-countries)
- [Model Context Protocol](https://modelcontextprotocol.io/)

外部页面可能随产品更新而变化。发现失效或行为变化，请使用 [文档问题表单](.github/ISSUE_TEMPLATE/documentation.yml) 报告。

## 许可与身份

原创文档按 [CC BY 4.0](LICENSE) 提供，使用时请保留归属与来源链接。第三方名称、商标和链接归其各自权利人所有；详见 [NOTICE](NOTICE.md) 和 [DISCLAIMER](DISCLAIMER.md)。

本项目由 ClaudeU Labs 维护，独立于 Anthropic，未获其赞助、认可或隶属。`Claude` 与 `Anthropic` 为各自权利人的名称或商标。

## 参与维护

提交前请阅读 [CONTRIBUTING](CONTRIBUTING.md)。本仓库的文档门禁不依赖 Node.js、Python 或第三方包；在 Windows PowerShell 中运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Test-Docs.ps1
```

需要更系统的中文说明，可访问 [ClaudeU 使用指南](https://claudeu.com/zh-CN/guide?utm_source=github&utm_medium=organic&utm_campaign=claude-desktop-windows-guide&utm_content=readme-footer)。
