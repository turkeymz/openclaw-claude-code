# Claude Code 中文文档

Claude Code 是 Anthropic 的 AI 驱动编码助手，可直接在你的开发环境中工作。在需要 Claude Code 设置、配置或高级工作流时使用此 skill。

---

## 快速开始

### 安装

Claude Code 可以通过多种方式安装：

**原生安装（推荐）：**
```bash
# macOS/Linux/WSL
curl -fsSL https://claude.ai/install.sh | bash

# Windows PowerShell
irm https://claude.ai/install.ps1 | iex

# Windows CMD
curl -fsSL https://claude.ai/install.cmd -o install.cmd && install.cmd && del install.cmd
```

**包管理器：**
```bash
# Homebrew (macOS)
brew install --cask claude-code

# WinGet (Windows)
winget install Anthropic.ClaudeCode
```

### 第一次使用

```bash
cd your-project
claude
```

首次使用时会提示你登录，可选择以下账户之一：
- Claude 订阅（Pro、Max、Teams 或 Enterprise）
- Claude Console 账户
- 云服务商（Amazon Bedrock、Google Vertex AI、Microsoft Foundry）

## 核心概念

### 会话类型

Claude Code 支持多种交互模式：

**交互模式：**
```bash
claude
# 启动 REPL，用自然语言输入命令
# 使用 /help 查看可用命令
```

**一次性查询：**
```bash
claude "query"
# 执行并退出，无持久化
```

**打印模式（SDK）：**
```bash
claude -p "query"
# 输出结构化响应，适用于脚本
```

**恢复会话：**
```bash
claude -r session-name
# 继续之前的对话
```

### MCP（模型上下文协议）

MCP 使 Claude Code 能够连接外部工具、数据库和 API。

**添加 MCP 服务器：**
```bash
# HTTP 服务器
claude mcp add --transport http notion https://mcp.notion.com/mcp

# SSE 服务器
claude mcp add --transport sse asana https://mcp.asana.com/sse

# 本地 stdio 服务器
claude mcp add --transport stdio airtable -- npx -y airtable-mcp-server
```

**作用域：**
- `--scope local`：项目专用，存储在项目 `.mcp.json`
- `--scope project`：通过项目根的 `.mcp.json` 共享
- `--scope user`：跨项目，存储在 `~/.claude.json`

**管理 MCP：**
```bash
claude mcp list           # 列出所有服务器
claude mcp get github      # 获取服务器详情
claude mcp remove github    # 移除服务器
/mcp                      # 在 Claude Code 中检查状态
```

## CLI 参考

### 基本命令

| 命令 | 描述 | 示例 |
|------|------|------|
| `claude` | 启动交互式 REPL | `claude` |
| `claude "query"` | 一次性查询 | `claude "解释这个函数"` |
| `claude -p "query"` | 打印模式（SDK） | `claude -p "列出文件"` |
| `claude -c` | 继续最近对话 | `claude -c` |
| `claude -r <session>` | 恢复指定会话 | `claude -r auth-refactor` |
| `claude commit` | Git 提交 | `claude commit` |
| `claude update` | 更新到最新版本 | `claude update` |

### 重要标志

| 标志 | 描述 | 示例 |
|-------|------|------|
| `--model` | 设置模型（sonnet/opus/haiku） | `claude --model sonnet` |
| `--agents` | 定义自定义子代理 | `claude --agents '{...}'` |
| `--tools` | 限制可用工具 | `claude --tools "Read,Edit"` |
| `--mcp-config` | 从 JSON 加载 MCP | `claude --mcp-config ./mcp.json` |
| `--chrome` | 启用浏览器集成 | `claude --chrome` |
| `--system-prompt` | 替换系统提示 | `claude --system-prompt "你是 Python 专家"` |

## 常见工作流

### 编码任务

```bash
# 添加功能
claude "为用户注册表单添加输入验证"

# 重构代码
claude "将认证模块重构为使用 async/await 而非回调"

# 修复 Bug
claude "有一个 Bug，用户可以提交空表单 - 修复它"

# 编写测试
claude "为计算器函数编写单元测试"
```

### Git 操作

```bash
# 检查更改
claude "我更改了哪些文件？"

# 创建提交
claude "用描述性信息提交我的更改"

# 创建分支
claude "创建一个名为 feature/authentication 的新分支"

# 解决冲突
claude "帮我解决合并冲突"
```

### 调试

```bash
# 解释错误
claude "解释这个错误：TypeError: Cannot read property 'x' of undefined"

# 分析日志
tail -f app.log | claude -p "分析这个日志流，如果有异常则提醒我"

# 代码审查
claude "审查我的更改并建议改进"
```

### 自定义代理

为特定任务定义子代理：

```bash
claude --agents '{
  "code-reviewer": {
    "description": "专家代码审查员。在代码更改后主动使用。",
    "prompt": "你是高级代码审查员。专注于代码质量、安全性和最佳实践。",
    "tools": ["Read", "Grep", "Glob", "Bash"],
    "model": "sonnet"
  },
  "debugger": {
    "description": "错误和测试失败调试专家。",
    "prompt": "你是专家调试器。分析错误，识别根本原因，并提供修复方案。"
  }
}'
```

## 高级功能

### 权限控制

Claude Code 支持细粒度的工具权限控制：

```bash
# 允许特定工具而无需提示
claude --allowedTools 'Bash(git log *)' 'Bash(git diff *)' 'Read' "query"

# 限制工具
claude --disallowedTools 'Bash' 'Edit' "query"

# 计划模式（无执行）
claude --permission-mode plan "为我展示这个功能的计划"
```

### 企业功能

**管理的 MCP 配置：**

在系统范围内部署 `/Library/Application Support/ClaudeCode/managed-mcp.json`（macOS）以实现集中控制：

```json
{
  "mcpServers": {
    "github": {
      "type": "http",
      "url": "https://api.githubcopilot.com/mcp/"
    },
    "company-internal": {
      "type": "stdio",
      "command": "/usr/local/bin/company-mcp-server"
    }
  }
}
```

## 参考文档

- **MCP 集成**：参见 [MCP 集成](./references/mcp-integration.md) 获取详细的 MCP 服务器设置和管理
- **CLI 命令**：参见 [CLI 参考](./references/cli-commands.md) 获取完整的命令参考
- **最佳实践**：参见 [最佳实践](./references/best-practices.md) 获取编码工作流和模式
- **设置**：参见 [设置参考](./references/settings.md) 获取所有配置选项

## 环境变量

| 变量 | 描述 | 示例 |
|--------|------|------|
| `API_KEY` | Claude API 密钥 | `export API_KEY=sk-xxx` |
| `MAX_MCP_OUTPUT_TOKENS` | MCP 工具的最大 token 数 | `export MAX_MCP_OUTPUT_TOKENS=50000` |
| `ENABLE_TOOL_SEARCH` | 启用 MCP 工具搜索 | `export ENABLE_TOOL_SEARCH=true` |

## 在 OpenClaw 中使用

1. 将此 skill 放置在 OpenClaw 的 skills 目录中
2. （可选）添加到 skills 配置
3. 当用户询问 Claude Code 相关问题时，此 skill 将被自动触发

## 贡献

欢迎提交 Issue 和 Pull Request！
