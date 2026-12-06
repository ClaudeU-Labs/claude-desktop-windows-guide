# Claude 桌面版在 Windows 自动更新后打不开

> 适用范围：使用官方 Windows MSIX 的用户，Claude 桌面版完成应用内更新后，从开始菜单点击也没有窗口。
> Last verified: 2026-12-07

先记录**最后一次能打开、更新结束和手动启动失败**的时间。如果近期还安装过 Windows 系统更新，也单独留一条时间。再按症状查发生在哪一层。

| 看到的现象 | 优先查什么 |
| --- | --- |
| App Installer 或安装程序直接报错 | 查 `AppxDeployment-Server` 部署事件，记录失败的操作和包版本。 |
| 安装或更新完成，从开始菜单点击没有窗口 | 查 `AppModel-Runtime/Admin` 启动事件。记录失败前后的部署事件、运行事件和错码。 |
| 窗口已出现，内容空白或卡住 | 记录窗口出现时间和截图，按 [渲染与白屏步骤](windows-runtime.md#webview2-与白屏) 核对。 |
| 开始菜单能打开，只有 Claude Code 的 `/desktop` 打不开 | 分开记录两个入口的结果、Claude Code 版本与桌面包版本。 [调用路径案例](https://github.com/anthropics/claude-code/issues/59692) |

## 只读查看包与事件

1. 打开开始菜单，搜索「事件查看器」。展开「应用程序和服务日志 → Microsoft → Windows」。
2. 在 `AppxDeployment-Server` 下找部署操作日志，在 `AppModel-Runtime` 下找管理日志。用出错前后几分钟作过滤范围，核对事件描述中的包名称是否为 Claude。记下事件时间、来源、事件 ID、错码和一句脱敏描述。部署成功后仍可能有启动失败，按实际时间排序。 [Microsoft MSIX 故障排除](https://learn.microsoft.com/zh-cn/windows/msix/msix-troubleshooting-guide)
3. 在**同一 Windows 用户**的 PowerShell 里，可以用下列只读命令记录当前注册包。空结果可能与当前用户、包类型或名称有关，应和 Windows「已安装的应用」及事件一起检查。

```powershell
Get-AppxPackage | Where-Object Name -Match 'Claude' |
  Select-Object Name, Version, Status
```

## 看到错码后如何记录

| 现场信号 | 可以先确认的事项 |
| --- | --- |
| `0x80070020` | Windows 共享冲突。先看它属于部署操作还是启动记录。公开个案发生在创建 AppX 容器，仍需要本机事件说明才能确认冲突对象。 [Microsoft 系统错误码](https://learn.microsoft.com/en-us/windows/win32/debug/system-error-codes--0-499-) · [个案 #98293](https://github.com/anthropics/claude-code/issues/98293) |
| `0x80070002`，同时出现事件 215 或 208 | 这个 Windows 错码是系统找不到指定文件。历史个案在 AppX 容器创建或启动进程阶段发生。记录事件原话中的操作，具体文件仍待本机证据。 [Microsoft 系统错误码](https://learn.microsoft.com/en-us/windows/win32/debug/system-error-codes--0-499-) · [个案 #94241](https://github.com/anthropics/claude-code/issues/94241) |
| 安装时 `0x80073D28` | 如果是组织按用户部署，可把安装方式、权限范围与错误交给管理员，依官方说明核对 Cowork 后台服务的注册要求。 [Anthropic Windows 部署说明](https://support.claude.com/zh-CN/articles/12622703-%E4%B8%BA-windows-%E9%83%A8%E7%BD%B2-claude-desktop) |

旧工单的关闭状态只描述工单处理结果。当前版本能否复现以本机证据为准。只有一条孤立的 208 或 215 时，先核包名、时间和具体操作。

## 给技术支持的一段记录

```text
Windows 版本 / 架构：
Claude 桌面包版本 / 安装来源：
最后成功、应用更新、手动启动的时间：
开始菜单结果 / 窗口是否出现：
部署事件（时间、操作、ID、错误码）：
启动事件（时间、操作、ID、错误码）：
```

公开分享前删去用户名、所在组织、用户目录、账号、聊天或附件路径。现象已经改为白屏时保留新的时间线。考虑重置前先阅读 [升级与回滚](upgrade-and-rollback.md) 中关于备份和本地数据的说明。公司设备的部署、安全或策略问题交给组织管理员。
