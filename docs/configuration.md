# 配置 JSON 与 PATH

> 适用范围：遇到 JSON 解析、命令找不到、MCP 进程无法启动或环境变量未生效的 Windows 用户。
> Last verified: 2026-08-03
> 目标：证明应用读取的是哪份配置，并用最小修改定位错误。

## 不要先猜配置路径

不同安装渠道、产品版本和组织策略可能使用不同配置位置。正确顺序是：

1. 查当前产品的官方设置说明；
2. 从应用设置或日志确认实际配置文件；
3. 记录修改前的文件时间与内容摘要；
4. 复制一份仅由你自己保管的备份；
5. 每次只改一个字段。

本指南用环境变量指向实际文件，避免把某位开发者的绝对路径写进命令：

```powershell
$env:CLAUDE_CONFIG_FILE = Read-Host '请输入实际配置文件路径'
Get-Content -Raw -LiteralPath $env:CLAUDE_CONFIG_FILE | ConvertFrom-Json | Out-Null
```

没有输出且退出成功，表示 JSON 语法可解析，但不代表每个字段都被当前版本支持。

## 最小 JSON 规则

- 属性名和字符串使用双引号；
- 最后一项后不要保留逗号；
- Windows 路径中的反斜杠需要按 JSON 规则转义；
- 不在文档、截图或 Issue 中写真实 API key；
- 先保留一个最小配置，确认后再逐项加入。

结构示例使用占位符，不代表具体服务：

```json
{
  "mcpServers": {
    "example": {
      "command": "COMMAND_AVAILABLE_ON_PATH",
      "args": ["ARGUMENT_1"],
      "env": {
        "SERVICE_TOKEN": "READ_FROM_A_SECURE_LOCAL_SOURCE"
      }
    }
  }
}
```

更安全的做法是让进程从操作系统安全存储或当前用户环境读取凭据，不把真实值提交到仓库。

## PATH 诊断

```powershell
where.exe claude
where.exe node
where.exe npx
Get-Command claude -All
Get-Command node -All
Get-Command npx -All
```

常见差异：

- 在终端里可见，但从桌面应用启动的子进程不可见；
- 修改 PATH 后，旧应用进程没有重新读取环境；
- 同名命令存在多个版本；
- 命令实际是 `.cmd`、`.ps1` 或 shim，执行策略不同；
- 配置使用相对路径，但应用工作目录不是你预期的位置。

修复时优先使用受信任程序的稳定命令入口，并在重启应用后验证。不要把机器特定的绝对路径提交到共享配置。

## 修改后验证

1. 再次运行 `ConvertFrom-Json`；
2. 完整退出并重启应用；
3. 只观察本次修改对应的行为；
4. 失败则恢复备份，不继续叠加修改；
5. MCP 相关问题转到 [MCP 基础](mcp-basics.md)。
