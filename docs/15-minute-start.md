# 15 分钟开始

> 适用范围：首次在 Windows 10/11 上安装并验证 Claude Desktop 或 Claude Code 的用户。
> Last verified: 2026-08-04
> 目标：形成“来源可信、版本可见、配置可恢复、错误可分类”的最小可用状态。

## 0–2 分钟：先确认适用条件

1. 确认使用的是受支持的 64 位 Windows 版本，并完成系统更新。
2. 打开 [Anthropic 支持的国家与地区](https://www.anthropic.com/supported-countries)，确认你的使用主体和所在地符合当前服务范围。
3. 如果是公司设备，先确认组织是否要求代理、证书、应用商店或软件安装审批。

地区、账号、组织策略或设备验证不属于本地安装故障。本指南只帮助识别原因，不提供规避方法。

## 2–6 分钟：从官方入口安装

- Claude Desktop：从 [Claude 下载页](https://claude.com/download) 进入当前 Windows 安装流程，并核对 x64/arm64 与本机架构。
- Claude Code：从 [Claude Code 官方文档](https://code.claude.com/docs/) 选择当前 Windows 安装方式。

不要从网盘、论坛附件或陌生 GitHub Release 获取声称是“官方”的安装包。本仓库不镜像任何官方二进制。

安装后先不要复制网上的复杂配置。打开应用或终端，确认基础入口能启动。

## 6–8 分钟：记录版本

Claude Desktop 可在 Windows“已安装的应用”和应用自身的 About/关于页面查看版本。Claude Code 可运行：

```powershell
claude --version
where.exe claude
```

如果 `where.exe` 找不到命令，转到 [配置 JSON 与 PATH](configuration.md)。如果桌面应用安装失败或被 Microsoft Store/App Installer 拦截，转到 [Windows、MSIX 与 WebView2](windows-runtime.md)。

## 8–11 分钟：检查本机基础状态

```powershell
[Environment]::OSVersion.VersionString
Get-ComputerInfo | Select-Object WindowsProductName, WindowsVersion, OsArchitecture
where.exe node
where.exe npx
netsh winhttp show proxy
```

解释：

- `node`/`npx` 只在你的安装方式或 MCP 服务需要它们时才是必需项。
- 有系统代理不等于代理一定生效；还要区分 WinHTTP、当前用户和应用自己的代理路径。
- 不要为了“试一下”关闭杀毒软件、证书校验或组织安全策略。

## 11–13 分钟：只做一个最小配置

1. 退出相关应用。
2. 找到当前安装实际使用的配置文件，不凭旧教程猜路径。
3. 复制一份由你自己保管的备份。
4. 用 PowerShell 检查 JSON：

```powershell
Get-Content -Raw -LiteralPath $env:CLAUDE_CONFIG_FILE | ConvertFrom-Json | Out-Null
```

上例要求你先把 `$env:CLAUDE_CONFIG_FILE` 设置为实际文件路径。不要把包含密钥的配置粘贴到 Issue。

如果需要 MCP，只添加一个最小服务，确认成功后再逐个增加。参见 [MCP 基础](mcp-basics.md)。

## 13–15 分钟：做一次可复现验证

记录以下事实：

- Windows 版本和架构；
- Claude Desktop 或 Claude Code 版本；
- 安装来源；
- 问题发生在启动、登录、网络、配置还是 MCP 阶段；
- 完整错误文字，但先按 [日志与隐私](logs-and-privacy.md) 脱敏。

如果你看到 401、403、登录循环或设备验证，直接进入 [认证错误识别](auth-errors.md)，不要反复重装。

## 完成标准

满足以下条件即可结束首次配置：

- 能明确说出安装来源和版本；
- 基础入口能启动；
- 配置文件 JSON 可解析；
- 只启用了你理解且信任的 MCP；
- 出错时能落入 [错误索引](error-index.md) 的一个类别；
- 保存的诊断信息不含密钥、Cookie 或完整用户路径。

如果你希望减少手动安装和配置步骤，可直接访问 [ClaudeU 产品首页](https://claudeu.com/?utm_source=github&utm_medium=organic&utm_campaign=claude-desktop-windows-guide&utm_content=15-minute-completion)。商业产品与本开源文档的边界见 [免责声明](../DISCLAIMER.md)。
