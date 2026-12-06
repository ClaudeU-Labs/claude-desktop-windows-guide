# MCP 基础

> 适用范围：第一次为 Claude Desktop 配置 MCP，或 MCP 服务未出现、启动失败、断开连接的 Windows 用户。
> Last verified: 2026-08-04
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

## Windows 里看不到本地 MCP

如果桌面能打开、命令式本地 MCP 却没有显示，先核对当前应用模式和实际读取的配置。个人漫游位置、MSIX 和第三方部署可能同时留有不同文件。已有 Windows 版本样本报告过编辑入口与应用读写路径不同，只凭文件存在无法判定当前读取了哪一份。 [Claude 本地 MCP 帮助](https://support.claude.com/en/articles/10949351-getting-started-with-local-mcp-servers-on-claude-desktop) · [Windows MSIX 版本样本](https://github.com/anthropics/claude-code/issues/26073#issuecomment-6868988457)

1. 记录 Claude Desktop 版本、安装来源和当前模式。已有 Python 3 时，可在仓库根目录运行下面的第一条命令，只列四个候选文件是否存在。
2. 选择明确要查的本地 JSON 后再运行第二条。把示例路径换成你的文件。
3. `checked_local_stdio_shape` 表示完成了结构检查。查看 `stdio_shape_ok` 确认通过项计数，再从当前应用的 MCP 列表和日志确认客户端读取及进程是否启动。

```powershell
py -3 .\scripts\inspect_local_mcp.py
py -3 .\scripts\inspect_local_mcp.py --config ".\config.json"
```

检查脚本只读本地文件，输出为状态、计数或错误位置。报障时可粘贴这一段输出和版本信息。 [查看脚本源码](../scripts/inspect_local_mcp.py)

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

## MCP 生命周期检查

| 阶段 | 可观察结果 | 失败时先看 |
| --- | --- | --- |
| 配置发现 | 客户端识别到 server 名称 | 实际配置文件与 JSON 结构 |
| 命令解析 | 桌面进程能找到 `command` | PATH、运行时与完整重启 |
| 进程启动 | 子进程保持运行并输出协议数据 | 参数、工作目录、标准错误 |
| 协议初始化 | 客户端与 server 完成能力协商 | 客户端、server 与协议版本 |
| 工具发现 | 预期工具列表出现 | server 配置、权限和依赖 |
| 工具调用 | 最小只读调用成功 | 输入、授权、网络与服务日志 |
| 停用清理 | 配置、进程和凭据可撤销 | 卸载说明与凭据轮换 |

“server 名称出现”只能证明前几个阶段的一部分，不能证明工具安全或全部功能可用。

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

如需查看网页版步骤，可从下方主页搜索「Windows 安装」，在安装指南中选择「本地 MCP 不显示」。 [ClaudeU 产品首页](https://claudeu.com/?utm_source=github&utm_medium=organic&utm_campaign=claude-desktop-windows-guide&utm_content=mcp-basics-footer)。
