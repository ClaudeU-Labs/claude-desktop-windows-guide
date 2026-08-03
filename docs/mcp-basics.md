# MCP 基础

> 适用范围：第一次为 Claude Desktop 配置 MCP，或 MCP 服务未出现、启动失败、断开连接的 Windows 用户。
> Last verified: 2026-08-03
> 目标：用最小、可解释、可撤销的配置验证一个 MCP 服务。

## MCP 是什么

Model Context Protocol（MCP）让客户端通过定义明确的接口连接本地或远程工具。安装 MCP 服务会扩大应用可访问的数据和操作范围，因此“能运行”不是唯一标准，还要确认来源、权限和数据边界。

协议与客户端能力会演进，请以 [MCP 官方站点](https://modelcontextprotocol.io/) 和当前 Claude 文档为准。

## 安装前检查

对每个 MCP 服务回答：

1. 来源仓库和维护者是谁；
2. License 是否允许当前用途；
3. 最近是否仍维护；
4. 它需要读取哪些目录、环境变量或远程系统；
5. 它能否执行命令或写文件；
6. 凭据如何存储；
7. 如何停止和卸载。

不要因为 README 写了“适用于 Claude”就默认信任。优先选择官方或广泛审查的实现，并锁定可验证版本。

## 最小配置结构

以下示例只展示结构，不指向具体第三方包：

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

先按 [配置 JSON 与 PATH](configuration.md) 验证 JSON 和命令解析。真实凭据不要直接写进共享示例。

## 一次只验证一个服务

1. 退出 Claude Desktop；
2. 备份实际配置文件；
3. 只加入一个 MCP 条目；
4. 验证 JSON 可解析；
5. 在独立终端确认 `command` 可被找到；
6. 重启应用；
7. 观察该服务是否出现；
8. 先调用只读、低风险工具；
9. 失败则恢复配置，不同时添加第二个服务。

## 常见故障

| 症状 | 优先检查 |
| --- | --- |
| 服务完全不出现 | 配置文件是否为当前应用实际读取的文件 |
| `command not found` | 桌面应用进程看到的 PATH，而不只是当前终端 |
| JSON parse error | 引号、尾逗号、路径转义、文件编码 |
| 启动后立即退出 | 在终端直接运行命令，检查标准错误输出 |
| 能启动但工具为空 | 服务版本、协议版本、初始化响应 |
| 连接后超时 | 服务依赖的网络、代理、证书和授权 |
| 重启后才失效 | 环境变量只存在于旧终端会话或临时进程 |

## 安全边界

- 文件系统服务只授权完成任务所需的最小目录；
- 数据库服务使用只读或最小权限账号；
- 不把生产密钥写进仓库或 Issue；
- 不安装来历不明的预编译程序；
- 更新前查看变更记录和权限变化；
- 停用服务时同时移除配置、进程和不再需要的凭据。

## 报告问题

提供服务名称、来源链接、版本、启动命令名称、错误类型和脱敏日志。隐藏参数中的 Token、内部地址、用户名和本地项目名。参见 [日志与隐私](logs-and-privacy.md)。

更多中文配置说明可查看 [ClaudeU 指南](https://claudeu.com/zh-CN/guide?utm_source=github&utm_medium=organic&utm_campaign=claude-desktop-windows-guide&utm_content=mcp-basics)。
