---
summary: 'Review Model Context Protocol (MCP) in Heimdall guidance'
read_when:
  - 'planning work related to model context protocol (mcp) in heimdall'
  - 'debugging or extending features described here'
---

# Model Context Protocol (MCP) in Heimdall

This document explains how Heimdall exposes its automation tools as an MCP server and how to install it in MCP clients.

## Overview

Heimdall runs as an MCP server over stdio, exposing its native tools (image, see, click, etc.) to external MCP clients such as Codex, Claude Code, or Cursor.
Heimdall no longer hosts or manages external MCP servers; configure your MCP client to launch `heimdall mcp` directly.
By default, the MCP process owns its lifecycle and keeps support services process-local. An explicit
`--bridge-socket <path>` instead attaches MCP tools to that existing Bridge host and skips the embedded support daemon.
In both modes, MCP never publishes `daemon.sock`, `bridge.sock`, or another Bridge listener itself.

Action-oriented UI tools include:

- `click`, `scroll`, `type`, `hotkey` for the common interaction surface.
- `set_value` for direct accessibility value mutation on settable fields and controls.
- `perform_action` for invoking a named accessibility action such as `AXPress`, `AXShowMenu`, or `AXIncrement`.

Call `see` first and pass element IDs through these tools when possible. Element-targeted calls preserve action-first routing; coordinate calls always use the synthetic path.
The same action tools are available to CLI users as `heimdall set-value` and `heimdall perform-action`.
`set_value` and `perform_action` are exposed only when their resolved input strategy enables action invocation
(`actionFirst` or `actionOnly`). They are hidden under `synthFirst` or `synthOnly`, because these operations do not
have a synthetic-input equivalent.

Supported transports:

- **stdio**: supported and default.
- **http / sse**: recognized flags, but server transports are not implemented yet.

## Install in MCP clients

Most MCP clients can launch Heimdall through either the npm package or a local binary.

Use npm when you want the published release:

```json
{
  "mcpServers": {
    "heimdall": {
      "command": "npx",
      "args": ["-y", "@eximia-ventures/heimdall", "mcp"]
    }
  }
}
```

Use a local binary when developing Heimdall or testing a checkout:

```json
{
  "mcpServers": {
    "heimdall": {
      "command": "/path/to/heimdall",
      "args": ["mcp"]
    }
  }
}
```

If your client supports environment variables, add provider and logging settings under `env`:

```json
{
  "mcpServers": {
    "heimdall": {
      "command": "npx",
      "args": ["-y", "@eximia-ventures/heimdall", "mcp"],
      "env": {
        "HEIMDALL_AI_PROVIDERS": "openai/gpt-5.5,anthropic/claude-opus-4-8",
        "HEIMDALL_LOG_LEVEL": "info"
      }
    }
  }
}
```

Common environment variables:

- `HEIMDALL_AI_PROVIDERS`: comma-separated provider list.
- `HEIMDALL_LOG_LEVEL`: `debug`, `info`, `warn`, or `error`.
- `OPENAI_API_KEY`: OpenAI API key for GPT models.
- `ANTHROPIC_API_KEY`: Anthropic API key for Claude models.
- `X_AI_API_KEY` or `XAI_API_KEY`: xAI API key for Grok models.
- `HEIMDALL_OLLAMA_BASE_URL`: Ollama server URL, defaults to `http://localhost:11434`.

## Verify client setup

Run the server manually first:

```
heimdall mcp
```

Then restart your MCP client and ask it to list available tools or take a screenshot. Heimdall should expose the same native tools that `heimdall tools` reports.

## CLI usage

Show help:

```
heimdall mcp --help
```

Start the server (defaults to stdio):

```
heimdall mcp
```

Explicit transport:

```
heimdall mcp serve --transport stdio
```

## Observation Targets

The MCP `image` and `see` tools share target parsing with the desktop observation pipeline:

- omit `app_target`, pass `screen`, or pass `screen:N` for display capture;
- pass `frontmost` for the current foreground app window;
- pass `menubar` for menu-bar capture;
- pass `PID:1234`, `PID:1234:2`, `App Name`, `App Name:2`, or `App Name:Window Title` for app/window capture.

The MCP `image` tool stores logical 1x captures by default. Pass `scale: "native"` or `retina: true` to request native display pixels.

## Troubleshooting

- Ensure Screen Recording + Accessibility permissions are granted (`heimdall permissions status`).
- If the MCP client cannot connect, confirm you are launching Heimdall with `mcp` or `mcp serve` and that the client is using stdio transport.
- Use absolute binary paths for local checkouts.
- Confirm the binary is executable (`chmod +x /path/to/heimdall`).
- Set `HEIMDALL_LOG_LEVEL=debug` while diagnosing startup issues.
- Check Heimdall logs with `./scripts/pblog.sh -f` from a source checkout.
