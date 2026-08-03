# 官方安装与版本检查

> 适用范围：需要确认安装来源、产品类型、当前版本或命令解析位置的 Windows 用户。
> Last verified: 2026-08-03
> 原则：先确认“装了什么、从哪里装、实际运行哪个”，再做修复。

## 区分两个入口

| 名称 | 常见入口 | 版本确认 |
| --- | --- | --- |
| Claude Desktop | Windows 桌面应用 | Windows 已安装应用、应用 About 页面 |
| Claude Code | 终端或编辑器工作流 | `claude --version`、`where.exe claude` |

产品命名和安装方式可能随上游更新而变化。以 [Claude 下载页](https://claude.ai/download) 和 [Claude Code 文档](https://code.claude.com/docs/) 的当前说明为准。

## 安装来源检查

可信的判断顺序：

1. 你是否从官方页面开始；
2. Windows 是否把安装交给 Microsoft Store、App Installer 或官方安装器；
3. 已安装应用中的 Publisher/发布者和安装来源是否符合预期；
4. 文件签名是否有效；
5. 运行中的进程是否来自已安装位置。

不要仅凭文件名、图标或下载页面文案判断来源。不要把官方安装文件上传到 Issue。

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
