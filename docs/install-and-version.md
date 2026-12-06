# 官方安装与版本检查

> 适用范围：需要确认安装来源、产品类型、当前版本或命令解析位置的 Windows 用户。
> Last verified: 2026-08-04
> 原则：先确认“装了什么、从哪里装、实际运行哪个”，再做修复。

## 区分两个入口

| 名称 | 常见入口 | 版本确认 |
| --- | --- | --- |
| Claude Desktop | Windows 桌面应用 | Windows 已安装应用、应用 About 页面 |
| Claude Code | 终端或编辑器工作流 | `claude --version`、`where.exe claude` |

产品命名和安装方式可能随上游更新而变化。以 [Claude 下载页](https://claude.com/download) 和 [Claude Code 文档](https://code.claude.com/docs/) 的当前说明为准。官方 Claude 下载页当前分别列出 Windows 与 Windows arm64 入口；选择前先确认本机架构，不要只根据电脑品牌判断。

## 国内 Windows 用户容易混淆的四件事

| 容易混淆 | 正确区分 |
| --- | --- |
| 能找到下载链接 = 来源可信 | 必须从官方页面进入，并核对发布者、签名与安装渠道 |
| 安装完成 = 当前运行的是新版本 | 还要检查运行进程和命令解析位置 |
| Claude Desktop = Claude Code | 桌面应用和终端工具有不同入口、版本与配置边界 |
| 页面打不开 = 安装包损坏 | 先区分下载网络、安装、包注册和启动阶段 |

## 安装来源检查

可信的判断顺序：

1. 你是否从官方页面开始；
2. Windows 是否把安装交给 Microsoft Store、App Installer 或官方安装器；
3. 已安装应用中的 Publisher/发布者和安装来源是否符合预期；
4. 文件签名是否有效；
5. 运行中的进程是否来自已安装位置。

不要仅凭文件名、图标或下载页面文案判断来源。不要把官方安装文件上传到 Issue。


### 已下载文件的只读核对

在当前用户的 PowerShell 中，把示例路径换成实际安装文件。先阅读[核对脚本](../scripts/Inspect-DesktopInstaller.ps1)，再使用组织允许的运行方式。

```powershell
./Inspect-DesktopInstaller.ps1 -LiteralPath 'C:/Downloads/ClaudeSetup.exe'
```

脚本读取 Windows 签名状态、签名者及 SHA-256。单个 MSIX 或 AppX 还会显示清单声明的版本和架构。使用来源可信、与该版本对应的 SHA-256 时，可以传入 `-ExpectedSha256` 进行比对。EXE 的 MSIX 清单字段留空。若状态异常或发布者不符，记录结果并回到官方来源或交给 IT。

建议为自己的环境保留一条不含敏感信息的来源记录：

```text
Product: Claude Desktop | Claude Code
Official entry page: <URL>
Install channel: <store / app installer / official documented method>
Windows architecture: <x64 / arm64>
Installed version: <version>
Verified on: <YYYY-MM-DD>
```

这里记录的是来源链，不是安装包副本。不要把二进制、签名证书或受保护安装目录提交到仓库。

## Claude Code 版本与命令解析

```powershell
claude --version
where.exe claude
Get-Command claude -All | Select-Object CommandType, Name, Source, Version
```

如果出现多个结果，说明系统可能存在多套安装。先记录顺序，不要立即删除。PowerShell 实际使用 `Get-Command` 返回的首个可执行入口。

## Claude Desktop 版本

优先从以下位置记录：

1. 应用内 About/关于；
2. Windows 设置中的“已安装的应用”；
3. AppX/MSIX 包信息：

```powershell
Get-AppxPackage | Where-Object Name -Match 'Claude' |
  Select-Object Name, Version, Publisher, InstallLocation
```

`InstallLocation` 可能受系统保护。查看信息不代表应该修改该目录。

## 报告版本问题时

至少提供：

- 产品：Desktop 或 Code；
- 版本号；
- Windows 版本与架构；
- 安装来源；
- 问题是否在更新前存在；
- 脱敏后的错误文字。

不要提供安装包、官方资源文件、完整用户 profile 或个人凭据。参见 [日志与隐私](logs-and-privacy.md)。
