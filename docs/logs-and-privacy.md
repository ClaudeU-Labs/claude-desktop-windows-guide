# 日志与隐私

> 适用范围：准备自行分析日志、向组织管理员或 GitHub Issue 提供诊断信息的用户。
> Last verified: 2026-08-03
> 原则：只分享复现问题所需的最小证据；先脱敏，再上传。

## 永远不要公开

- API key、OAuth token、Authorization header；
- Cookie、会话文件、设备验证码、恢复代码；
- 私钥、证书私钥、密码；
- 完整用户 profile、浏览器 profile 或应用数据目录；
- 公司内部域名、代理凭据和未公开服务地址；
- 客户数据、源码、聊天正文和私有仓库内容；
- 官方安装包、官方二进制或应用资源。

如果上述信息已经进入公开 Issue，应立即撤销或轮换相关凭据；仅编辑 Issue 文本并不能保证信息未被缓存或通知邮件保存。

## 推荐报告字段

```text
Product: Claude Desktop | Claude Code
Product version: <version>
Windows: <edition, version, architecture>
Install source: <official page / store / managed deployment>
Stage: install | launch | login | network | config | MCP
Expected: <one sentence>
Actual: <one sentence>
Error category: DNS | TCP | TLS | HTTP | process | JSON | MCP
Reproduction: <minimal numbered steps>
Changed recently: <version/config/network change>
```

## 脱敏方法

把稳定但敏感的值替换为一致占位符，以保留关系：

```text
真实用户名 -> <USER>
真实项目名 -> <PROJECT>
内部主机 -> <INTERNAL_HOST>
邮箱 -> <EMAIL>
Token -> <REDACTED_TOKEN>
请求 ID -> 保留；若组织要求保密则替换为 <REQUEST_ID>
```

不要只截掉字符串中间几位；某些凭据的前缀和长度也可能泄露类型或账户信息。

## 最小日志片段

建议只保留：

- 错误发生前后少量相关行；
- 时间戳与错误代码；
- 组件名称和版本；
- 已执行的检查和结果；
- 能关联官方支持请求的 request ID。

不要上传从启动到退出的完整日志。截图前检查窗口标题、侧边栏、通知、任务栏和路径是否泄露信息。

## 提交前自检

1. 用文本编辑器搜索 `token`、`key`、`authorization`、`cookie`、`password`；
2. 搜索用户名、邮箱、公司域名和项目名；
3. 删除无关聊天正文与文件内容；
4. 确认附件不是完整配置或 profile；
5. 重新打开最终附件检查，而不是只检查原文件。

安全漏洞不要提交公开 Issue，按 [SECURITY](../SECURITY.md) 的私下报告流程处理。
