# Windows、MSIX 与 WebView2

> 适用范围：Claude Desktop 无法安装、无法启动、白屏、窗口闪退或更新后异常的 Windows 10/11 用户。
> Last verified: 2026-08-03
> 目标：沿 Windows 应用安装与渲染边界定位问题，不直接修改受保护的应用文件。

## 先判断故障阶段

| 阶段 | 典型症状 | 第一检查点 |
| --- | --- | --- |
| 下载 | 页面打不开、下载中断 | 官方状态、DNS、TLS、组织网络 |
| 安装 | App Installer/MSIX 错误 | Windows 更新、架构、应用安装权限 |
| 注册 | 应用已下载但系统找不到 | AppX 包状态、用户会话 |
| 启动 | 闪退、残留进程、文件锁 | 事件日志、进程、更新是否完成 |
| 渲染 | 白屏、窗口空白 | WebView2、GPU/驱动、网络内容加载 |
| 工作区 | 文件夹或虚拟化功能失败 | 权限、磁盘类型、WSL/虚拟化能力 |

桌面版应用内更新完成后，如果点开始菜单仍然没有窗口，先按 [更新后打不开](update-wont-open.md) 核对部署和启动的事件时间。

## 只读检查

```powershell
Get-ComputerInfo | Select-Object WindowsProductName, WindowsVersion, OsArchitecture
Get-AppxPackage | Where-Object Name -Match 'Claude' |
  Select-Object Name, Version, Status, Publisher
Get-Process | Where-Object ProcessName -Match 'Claude' |
  Select-Object ProcessName, Id, Path
```

若 `Path` 无权限显示，不要提升权限去复制受保护文件；记录这一事实即可。

## MSIX/AppX 常见原因

- Windows 版本或 CPU 架构不满足当前包要求；
- App Installer 或 Microsoft Store 组件过旧；
- 企业策略禁止安装或旁加载；
- 同一包的旧进程仍持有文件；
- 当前用户的包注册状态异常；
- 系统磁盘空间不足或更新尚未完成。

先完成 Windows 更新并重启，再从官方入口重试。公司设备上的策略错误应交给管理员，不要修改策略注册表来规避管理要求。

## WebView2 与白屏

桌面壳层可能依赖系统 WebView 组件显示内容。白屏不等同于安装损坏，还可能是：

- WebView2 Runtime 缺失或更新不完整；
- GPU 驱动或远程桌面渲染问题；
- 代理、证书或内容域名被组织网络拦截；
- 应用更新后旧进程仍在运行；
- 用户配置或缓存损坏。

建议顺序：

1. 完整退出相关进程并重新启动；
2. 重启 Windows，排除更新和文件锁；
3. 在“已安装的应用”确认 Microsoft Edge WebView2 Runtime 状态；
4. 检查 [网络诊断](network-diagnostics.md)；
5. 查看 Windows 事件查看器中的应用错误，但只分享脱敏片段；
6. 最后才考虑使用 Windows 提供的应用修复/重置入口。

“重置”可能删除本地应用数据。执行前先确认同步状态，并备份你自己创建的配置。不要备份或传播官方二进制。

## 不建议做的操作

- 直接取得 WindowsApps 所有权并修改其中内容；
- 从未知来源覆盖 DLL、EXE、ASAR 或 WebView 文件；
- 长期关闭 Defender、SmartScreen、证书校验或企业策略；
- 把别人的 AppX 注册信息直接导入本机；
- 在不知道数据边界时删除整个应用数据目录。

更新前后的安全操作见 [升级与回滚](upgrade-and-rollback.md)。
