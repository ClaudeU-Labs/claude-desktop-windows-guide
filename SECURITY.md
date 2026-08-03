# 安全政策

> 适用范围：本仓库的文档、示例、GitHub 配置和未来只读辅助脚本。
> Last verified: 2026-08-03
> 目标：避免公开泄露可利用细节、凭据和用户数据。

## 报告安全问题

请不要为以下内容创建公开 Issue：

- 可被利用的命令注入、路径越界或供应链问题；
- 文档示例可能导致凭据泄露；
- 意外提交的 Token、Cookie、私钥或个人数据；
- 可影响用户设备、账号或组织网络的未公开问题。

优先使用 GitHub 仓库的 **Security → Report a vulnerability** 私下报告功能。仓库公开后，维护者应在 GitHub Settings 中启用 Private vulnerability reporting。

如果该入口尚未启用，请通过 [ClaudeU 指南站](https://claudeu.com/zh-CN/guide?utm_source=github&utm_medium=organic&utm_campaign=claude-desktop-windows-guide&utm_content=security-contact) 提供的当前安全联系方式联系维护者；不要在普通表单中粘贴凭据或完整利用代码。

## 报告内容

- 受影响页面或文件；
- 问题类型和可能影响；
- 最小复现步骤；
- 建议修复方向；
- 你希望采用的署名方式。

删除所有真实凭据、用户数据、官方二进制和私有源码。如果问题本身涉及泄露，请只说明凭据类型、出现位置和是否已经撤销。

## 支持范围

维护者会处理本仓库自身内容造成的安全风险。Anthropic、Windows、MCP 服务或其他第三方产品中的漏洞应通过相应厂商的安全渠道报告。

普通安装和使用问题请先查 [错误索引](docs/error-index.md)，再使用 Issue Forms。
