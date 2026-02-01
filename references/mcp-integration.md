# MCP Integration Reference

## MCP Overview

Model Context Protocol (MCP) is an open standard for AI-tool integrations. MCP servers expose tools, resources, and prompts that Claude Code can access.

## Transport Types

### HTTP Transport

Best for cloud-based services. Recommended for most remote servers.

**Syntax:**
```bash
claude mcp add --transport http <name> <url> [--header "Key: Value"]
```

**Examples:**
```bash
# Simple HTTP
claude mcp add --transport http notion https://mcp.notion.com/mcp

# With authentication
claude mcp add --transport http stripe \
  https://api.example.com/mcp \
  --header "Authorization: Bearer your-token"
```

### SSE Transport

Server-Sent Events for streaming responses.

**Syntax:**
```bash
claude mcp add --transport sse <name> <url> [--header "Key: Value"]
```

**Examples:**
```bash
# Basic SSE
claude mcp add --transport sse asana https://mcp.asana.com/sse

# With auth header
claude mcp add --transport sse private-api \
  https://api.company.com/sse \
  --header "X-API-Key: your-key"
```

### Stdio Transport

Local processes with direct system access.

**Syntax:**
```bash
claude mcp add --transport stdio <name> -- <command> [args...] [--env KEY=VALUE]
```

**Examples:**
```bash
# With npx
claude mcp add --transport stdio airtable \
  -- npx -y airtable-mcp-server \
  --env AIRTABLE_API_KEY=YOUR_KEY

# With Python script
claude mcp add --transport stdio db-tools \
  -- python /path/to/server.py \
  --env DB_URL=postgresql://...

# Multiple args
claude mcp add --transport stdio my-server \
  -- node ./server.js --port 8080 --config ./config.json
```

## Scopes

### Local Scope (Default)

Stored in `~/.claude.json` under project path.

```bash
# Implicitly local
claude mcp add --transport http my-api https://api.example.com/mcp

# Explicitly local
claude mcp add --transport http my-api --scope local https://api.example.com/mcp
```

**Use case:** Personal tools, experimental servers, project-specific credentials.

### Project Scope

Stored in `.mcp.json` at project root. Version controlled and team-shared.

```bash
claude mcp add --transport http shared --scope project https://api.example.com/mcp
```

**Resulting `.mcp.json`:**
```json
{
  "mcpServers": {
    "shared": {
      "command": "/path/to/server",
      "args": [],
      "env": {}
    }
  }
}
```

**Use case:** Team collaboration, shared tools, project-specific services.

### User Scope

Stored in `~/.claude.json`, accessible across all projects.

```bash
claude mcp add --transport http utils --scope user https://api.example.com/mcp
```

**Use case:** Personal utilities, dev tools used across projects.

### Scope Precedence

When same server name exists at multiple scopes:
1. Local scope (highest priority)
2. Project scope
3. User scope (lowest priority)

## Environment Variables

### In `.mcp.json`

Supported expansion syntax:
- `${VAR}` - Expand variable value
- `${VAR:-default}` - Expand or use default

**Example:**
```json
{
  "mcpServers": {
    "api-server": {
      "type": "http",
      "url": "${API_BASE_URL:-https://api.example.com}/mcp",
      "headers": {
        "Authorization": "Bearer ${API_KEY}"
      },
      "env": {
        "DATABASE_URL": "${DB_URL:-sqlite:///default.db}"
      }
    }
  }
}
```

### Env Variables Available

`${CLAUDE_PLUGIN_ROOT}` - Plugin root directory (for plugin MCP servers only)

## Resource References

Claude Code can reference MCP resources using `@resource` mentions.

**Syntax:**
```bash
# Reference a resource
> "Show me @github/issue/123"

# Reference with parameters
> "What's in @notion/page/my-project-tasks?"
```

**Resources as Commands:**
MCP servers can expose prompts that become CLI commands:
```bash
# MCP server definition in server prompt:
# @mcp-server-name prompt "Create draft" -> Creates a "draft" command

# Use in Claude Code:
> /draft create a new email draft
```

## Tool Search

Automatically loads MCP tools on-demand when descriptions exceed 10% of context.

**Enable/Disable:**
```bash
# Auto mode (default, triggers at 10%)
export ENABLE_TOOL_SEARCH=auto

# Custom threshold
export ENABLE_TOOL_SEARCH=auto:5

# Always enabled
export ENABLE_TOOL_SEARCH=true

# Disabled
export ENABLE_TOOL_SEARCH=false
```

**Configure via settings:**
```json
{
  "permissions": {
    "deny": ["MCPSearch"]
  }
}
```

## Popular MCP Servers

| Server | Purpose | Install Command |
|---------|-----------|-----------------|
| GitHub | Code review, PR management | `claude mcp add --transport http github https://api.githubcopilot.com/mcp/` |
| Notion | Docs, wiki access | `claude mcp add --transport http notion https://mcp.notion.com/mcp` |
| Slack | Messaging, notifications | `claude mcp add --transport sse slack https://mcp.slack.com/sse` |
| Google Drive | Files, documents | `claude mcp add --transport stdio gdrive -- npx -y @modelcontextprotocol/server-gdrive` |
| Sentry | Error monitoring | `claude mcp add --transport http sentry https://mcp.sentry.dev/mcp` |
| PostgreSQL | Database queries | `claude mcp add --transport stdio db -- npx -y @bytebase/dbhub --dsn "postgresql://..."` |

## Troubleshooting

### Server Not Connecting

```bash
# Check server details
claude mcp get <server-name>

# Test connection manually
curl -H "Authorization: Bearer $TOKEN" https://api.example.com/mcp

# View debug logs
claude --debug mcp
```

### Output Too Large

Claude Code warns when MCP output exceeds 10,000 tokens.

**Increase limit:**
```bash
export MAX_MCP_OUTPUT_TOKENS=50000
claude
```

### Dynamic Tool Updates

MCP servers send `list_changed` notifications to update tools.

**Manual refresh:**
```bash
# Reconnect all MCP servers
claude mcp reset
```

## Managed MCP

For enterprise deployments, use managed configuration:

**Deployment Paths:**
- macOS: `/Library/Application Support/ClaudeCode/managed-mcp.json`
- Linux/WSL: `/etc/claude-code/managed-mcp.json`
- Windows: `C:\Program Files\ClaudeCode\managed-mcp.json`

**Format:**
```json
{
  "mcpServers": {
    "github": {
      "type": "http",
      "url": "https://api.githubcopilot.com/mcp/"
    },
    "company-db": {
      "type": "stdio",
      "command": "/usr/local/bin/db-server",
      "args": ["--config", "/etc/company/db-config.json"]
    }
  }
}
```

**With Allowlist/Denylist:**
```json
{
  "allowedMcpServers": [
    {"serverName": "github"},
    {"serverUrl": "https://*.internal.corp/*"}
  ],
  "deniedMcpServers": [
    {"serverName": "unapproved-tool"},
    {"serverUrl": "https://*.external.com/*"}
  ]
}
```
