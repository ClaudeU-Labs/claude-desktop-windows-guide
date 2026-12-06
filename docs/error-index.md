# Windows 错误索引

> 适用范围：已经看到具体错误文字，希望快速定位到正确排障页的用户。
> Last verified: 2026-08-04
> 使用方法：先按“信号”分类，再进入对应页面；不要仅凭一个状态码推断根因。

| 信号或错误片段 | 类别 | 优先页面 | 第一动作 |
| --- | --- | --- | --- |
| `command not found`、无法识别 `claude` | PATH | [配置](configuration.md) | `where.exe claude` |
| JSON parse、unexpected token | 配置 | [配置](configuration.md) | `ConvertFrom-Json` |
| MSIX/AppX 安装错误 | Windows 安装 | [Windows runtime](windows-runtime.md) | 记录错误码和包状态 |
| 更新后点开始菜单没有窗口，事件 208/215 或 `0x80070020`、`0x80070002` | Windows 应用启动 | [更新后打不开](update-wont-open.md) | 对齐部署与启动的时间，记录包名和错码 |
| 下载页可开但安装文件不匹配 | 来源/架构 | [安装与版本](install-and-version.md) | 确认官方入口和 x64/arm64 |
| 白屏、窗口空白 | 渲染/网络 | [Windows runtime](windows-runtime.md) | 检查 WebView2 和网络层级 |
| 文件被占用、无法更新 | 进程锁 | [Windows runtime](windows-runtime.md) | 记录残留进程后重启 |
| host not found、DNS failure | DNS | [网络](network-diagnostics.md) | `Resolve-DnsName` |
| timeout、connection refused | TCP/服务 | [网络](network-diagnostics.md) | `Test-NetConnection` |
| certificate、自签名、TLS handshake | TLS | [网络](network-diagnostics.md) | 检查系统时间与证书颁发者 |
| 浏览器能开、Desktop 超时 | 进程网络环境 | [网络](network-diagnostics.md) | 比较代理、证书和进程环境 |
| 401、Unauthorized | 认证 | [认证](auth-errors.md) | 重新确认正式登录或凭据来源 |
| 403、Forbidden | 权限/政策 | [认证](auth-errors.md) | 阅读响应和适用政策 |
| 429、rate limit | 限额 | [认证](auth-errors.md) | 按服务响应等待并检查额度 |
| 5xx | 服务端 | [网络](network-diagnostics.md) | 查看对应服务状态 |
| 登录后又回到登录页 | 登录回调 | [认证](auth-errors.md) | 检查时间、浏览器和组织策略 |
| 设备验证失败 | 身份安全 | [认证](auth-errors.md) | 走官方验证或支持渠道 |
| MCP 服务不出现 | 配置发现 | [MCP](mcp-basics.md) | 确认实际配置文件 |
| MCP `command not found` | MCP/PATH | [MCP](mcp-basics.md) | 从桌面进程视角检查 PATH |
| MCP 启动后立即退出 | MCP 进程 | [MCP](mcp-basics.md) | 在终端运行命令并看标准错误 |
| MCP 可见但工具列表为空 | MCP 协议/能力 | [MCP](mcp-basics.md) | 检查初始化、版本和权限 |
| 更新后突然失败 | 版本/配置 | [升级与回滚](upgrade-and-rollback.md) | 记录前后版本与唯一变化 |

## 无法分类时

按以下顺序收集最小信息：

1. 产品与版本；
2. Windows 版本与架构；
3. 安装来源；
4. 故障阶段；
5. 原始错误文字；
6. 最近唯一变化；
7. 脱敏后的最小日志。

然后使用 [问题报告表单](../.github/ISSUE_TEMPLATE/bug-report.yml)。涉及凭据泄露、供应链或可被利用的安全问题时，不要公开提交，参见 [SECURITY](../SECURITY.md)。

常见问题的完整解释见 [FAQ](faq.md)，术语含义见 [术语表](glossary.md)。
