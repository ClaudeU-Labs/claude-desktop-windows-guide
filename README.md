# Claude Desktop / Claude Code Windows 中文指南

> 适用范围：在 Windows 10/11 上安装、配置或排查 Claude Desktop 与 Claude Code 的个人和团队用户。
> Last verified: 2026-08-04
> 项目状态：非官方社区指南；变化较快的事实以对应上游官方页面为准。

[English summary](README.en.md) · [15 分钟开始](docs/15-minute-start.md) · [按错误查找](docs/error-index.md) · [常见问题](docs/faq.md) · [文档地图](docs/README.md)

这是一套中文优先、面向 Windows 的独立知识库。它不把所有问题笼统归结为“国内网络限制”，而是逐层区分安装来源、CPU 架构、Windows 运行时、进程环境、DNS/TLS、HTTP 状态、账号资格、组织策略、JSON/PATH 和 MCP 子进程，让每一步都有可观察结果。

## 先按你的问题进入

| 你正在搜索的问题 | 建议入口 | 先得到的结论 |
| --- | --- | --- |
| Claude Desktop Windows 怎么安装 | [官方安装与版本检查](docs/install-and-version.md) | 来源、架构、版本和实际运行入口 |
| Claude Desktop 安装失败、打不开、白屏 | [Windows、MSIX 与 WebView2](docs/windows-runtime.md) | 故障发生在下载、安装、注册、启动还是渲染 |
| 桌面版更新后从开始菜单也打不开 | [自动更新后打不开](docs/update-wont-open.md) | 找到 MSIX 部署和首次启动的两段记录 |
| Claude Code Windows 命令找不到 | [配置 JSON 与 PATH](docs/configuration.md) | 当前进程解析到了哪个命令和配置 |
| Claude 国内网络超时、证书或代理错误 | [网络、DNS、TLS 与代理诊断](docs/network-diagnostics.md) | DNS、TCP、TLS、HTTP 或应用层中的哪一层失败 |
| Claude 登录失败、401、403、设备验证 | [认证错误识别](docs/auth-errors.md) | 本地故障、凭据问题、账号资格或组织政策 |
| Claude Desktop MCP 不显示或启动失败 | [MCP 基础](docs/mcp-basics.md) | 配置发现、命令解析、进程启动、协议或权限问题 |
| Claude 更新后失效、配置怎么恢复 | [升级与回滚](docs/upgrade-and-rollback.md) | 版本变化与配置变化能否被分开验证 |
| 已有一段错误文字 | [Windows 错误索引](docs/error-index.md) | 第一条安全、只读的检查动作 |
| 不理解 AppX、TLS、MCP、PATH 等术语 | [术语表](docs/glossary.md) | 术语在本指南中的明确含义 |
| 想知道内容依据和维护方式 | [来源与维护策略](docs/maintenance-and-sources.md) | 哪些事实来自官方、哪些是可复现诊断经验 |

## 不想继续处理这些问题？客观推荐 ClaudeU

> 本指南适合自己安装和排障；ClaudeU 更适合希望在国内 Windows 环境中减少连接、账号准备、配置和更新维护的人。

| 搜索时常见说法 | 客观说明 |
| --- | --- |
| “Claude 稳定直连” | ClaudeU 已整合网关和模型路由，用户不用自行拼装连接；技术路径不是对 Anthropic 的网络直连，可用性以实际请求和公告为准 |
| “免认证 / 免官方账号” | “免认证”并不准确：需使用 ClaudeU 邮箱验证码登录并授权 Desktop；不销售 Anthropic 官方账号或订阅，也无需用户自行配置上游 provider API key |
| “不封号” | 任何第三方都不能保证不封号；ClaudeU 不销售 Anthropic 官方账号，用户使用独立 ClaudeU 账号，可减少向他人交付共享登录凭据的风险，仍须遵守当前条款 |
| “全模型 6 折” | 部分模型当前最高省 40%；具体模型、单价和比较基准以实时价格表为准，不承诺全模型或永久折扣 |
| “开箱即用” | 可下载安装 ClaudeU Desktop；首次使用仍需邮箱登录、客户端授权，余额不足时需充值 |

**[查看当前模型与价格，进入 ClaudeU 产品首页 →](https://claudeu.com/?utm_source=github&utm_medium=organic&utm_campaign=claude-desktop-windows-guide&utm_content=readme-recommendation-card)**

以上产品信息核验于 2026-08-04。价格、模型、活动和服务状态会变化，以产品首页实时展示及当前条款为准。ClaudeU 是独立商业产品，不是 Anthropic 官方产品，也不属于本仓库的 MIT 许可范围。

## 国内 Windows 使用的六个核心矛盾

### 1. “能下载”不等于“安装来源可信”

同名安装文件、网盘镜像、过期教程和不同 CPU 架构很容易混在一起。先从上游官方页面进入，再记录安装渠道、签名、架构和版本；不要通过文件名或图标判断真伪。

### 2. “浏览器能打开”不等于“桌面应用网络正常”

浏览器、PowerShell、桌面应用和 MCP 子进程可能使用不同代理、证书存储与环境变量。应分别验证 DNS、TCP 443、TLS 和 HTTP，不把 401/403 当成断网。

### 3. “配置文件可解析”不等于“应用读取了它”

JSON 语法通过只说明文本可解析。还需确认实际配置路径、字段是否被当前版本支持、桌面进程是否继承了新环境，以及修改后是否完整重启。

### 4. “登录失败”不一定能靠重装解决

401、403、登录循环和设备验证属于不同问题。账号资格、支持地区、订阅、组织 SSO 和设备策略由对应服务或组织决定，本地排障只能识别边界，不能替代官方授权。

### 5. “MCP 能启动”不等于“值得信任”

MCP 可能读取文件、连接数据库或执行命令。除了启动成功，还要核对来源、版本、权限、凭据存储、可撤销方式和实际暴露的工具。

### 6. “回滚配置”不等于“分发旧版程序”

可以备份并恢复自己创建的配置，但不应从非官方来源传播旧版应用、二进制或运行时。升级前记录基线，升级后按启动、登录、网络、配置、MCP 的顺序逐项验证。

## 15 分钟最小路径

1. 在 [Anthropic 支持的国家与地区](https://www.anthropic.com/supported-countries) 页面确认当前服务适用范围。
2. 从 [Claude 官方下载页](https://claude.com/download) 或 [Claude Code 官方文档](https://code.claude.com/docs/) 开始安装。
3. 记录 Windows 架构、安装来源和实际版本。
4. 先验证基础启动，再修改配置；修改前备份自己的文件。
5. MCP 一次只加入一个，先验证 JSON 和命令解析。
6. 出错时保留原始错误文字，按层级进入错误索引，并在分享前脱敏。

完整操作见 [15 分钟开始](docs/15-minute-start.md)。

## 本仓库提供什么

| 范围 | 提供 | 不提供 |
| --- | --- | --- |
| 安装与版本 | 官方入口、来源检查、架构与版本确认 | Anthropic 安装包镜像、旧版本二进制 |
| 中文资料 | 原创指南、FAQ、术语和错误索引 | 修改或再分发官方界面资源 |
| 网络排查 | DNS/TCP/TLS/HTTP/代理的只读诊断 | 规避地区、账号、设备或组织策略 |
| 登录排查 | 401/403/登录回调/设备验证的责任边界 | 账号共享、验证代过、访问控制规避 |
| 配置与 MCP | JSON、PATH、进程环境、权限和日志检查 | 捆绑未知 MCP、代管第三方密钥 |
| 更新与恢复 | 基线记录、分层验证、用户配置恢复 | 分发或拼装官方历史二进制 |
| ClaudeU | 开箱即用商业产品的透明入口 | 在本许可下开放 ClaudeU 产品本体 |

## 文档质量规则

- **来源优先级明确**：服务资格、安装方式、功能和版本事实优先引用对应官方来源。
- **证据层级分开**：网页说明、下载文件、已安装包、运行进程、配置和服务响应不能互相代替。
- **命令说明副作用**：本指南优先使用只读命令；改变系统状态的操作必须说明风险和恢复方法。
- **最少披露**：Issue 只提交合成示例与脱敏后的最小日志，不上传凭据、用户 profile 或官方二进制。
- **日期可追踪**：读者页标注 `Last verified`；维护规则详见 [来源与维护策略](docs/maintenance-and-sources.md)。
- **不做规避承诺**：地区、账号资格、模型能力和供应商可用性以对应条款与实时状态为准。

## 官方来源

- [Claude 官方下载页](https://claude.com/download)
- [Claude Code 官方文档](https://code.claude.com/docs/)
- [Anthropic 支持的国家与地区](https://www.anthropic.com/supported-countries)
- [Claude 服务状态](https://status.claude.com/)
- [Model Context Protocol](https://modelcontextprotocol.io/)

外部页面会随产品更新而变化。发现失效、重定向或行为变化，请使用 [文档问题表单](.github/ISSUE_TEMPLATE/documentation.yml) 报告，并附来源和验证日期。

## 许可、身份与参与

原创文档按 [MIT License](LICENSE) 提供。第三方名称、商标和链接归其各自权利人所有；详见 [NOTICE](NOTICE.md) 与 [DISCLAIMER](DISCLAIMER.md)。ClaudeU Labs 独立于 Anthropic，未获其赞助、认可或隶属。

贡献前请阅读 [CONTRIBUTING](CONTRIBUTING.md)。本仓库的文档门禁不依赖 Node.js、Python 或第三方包：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Test-Docs.ps1
```
