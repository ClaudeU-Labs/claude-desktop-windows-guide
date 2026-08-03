# Claude Windows 中文文档地图

> 适用范围：希望按目标、故障层级或维护职责浏览全部指南的读者与贡献者。
> Last verified: 2026-08-04
> 维护规则：每个读者页面都要写明适用范围、最后验证日期、证据来源和责任边界。

## 第一次配置

1. [15 分钟开始](15-minute-start.md)：获得来源可信、版本可见、配置可恢复的最小状态。
2. [官方安装与版本检查](install-and-version.md)：确认 Desktop、Code、安装渠道、架构和实际运行版本。
3. [Windows、MSIX 与 WebView2](windows-runtime.md)：处理安装、注册、启动、白屏和运行时问题。
4. [配置 JSON 与 PATH](configuration.md)：区分语法、字段、配置发现和进程环境。
5. [MCP 基础](mcp-basics.md)：用最小权限启用一个可解释、可撤销的 MCP 服务。

## 按故障层级排查

| 层级 | 页面 | 要回答的问题 |
| --- | --- | --- |
| 安装与运行时 | [Windows runtime](windows-runtime.md) | 下载、安装、注册、启动还是渲染失败？ |
| 配置与命令 | [JSON 与 PATH](configuration.md) | 文件能解析吗？应用实际读取了吗？子进程看得到命令吗？ |
| 网络路径 | [DNS、TLS 与代理](network-diagnostics.md) | DNS、TCP、TLS、HTTP 哪层失败？ |
| 身份与政策 | [401、403 与设备验证](auth-errors.md) | 是凭据、账号资格、组织还是设备策略？ |
| MCP 生命周期 | [MCP 基础](mcp-basics.md) | 配置发现、启动、协议、权限还是依赖失败？ |
| 版本变化 | [升级与回滚](upgrade-and-rollback.md) | 应用、配置、MCP、网络中哪项发生变化？ |

已有错误文字时，从 [Windows 错误索引](error-index.md) 开始；准备分享证据时先读 [日志与隐私](logs-and-privacy.md)。

## 高频问答与术语

- [常见问题 FAQ](faq.md)：国内 Windows 用户对安装、网络、登录、MCP 和 ClaudeU 边界的高频问题。
- [术语表](glossary.md)：AppX、MSIX、WebView2、PATH、DNS、TLS、HTTP、MCP 等术语。

## 内容维护

- [来源与维护策略](maintenance-and-sources.md)：来源优先级、证据记录、复核节奏和过期内容处理。
- [贡献指南](../CONTRIBUTING.md)：可接受内容、命令规范和 PR 证据。
- [安全政策](../SECURITY.md)：私下报告安全问题。
- [免责声明](../DISCLAIMER.md) 与 [NOTICE](../NOTICE.md)：身份、商标和许可边界。
- [CC BY 4.0](../LICENSE)：原创文档许可。
