---
summary: 'Run Heimdall as an MCP server via heimdall mcp'
read_when:
  - 'exposing Heimdall as an MCP server'
  - 'debugging MCP server startup or transport options'
---

# `heimdall mcp`

`mcp` runs Heimdall as a Model Context Protocol server. `heimdall mcp` defaults to `serve`, so you can launch the server without specifying a subcommand.

## Subcommands
| Name | Purpose | Key options |
| --- | --- | --- |
| `serve` | Run Heimdall’s MCP server over stdio/HTTP/SSE. | `--transport stdio|http|sse` (default stdio), `--port <int>` for HTTP/SSE; global `--bridge-socket <path>` attaches to an existing Bridge host. |

## Implementation notes
- `serve` instantiates `HeimdallMCPServer` and maps the transport string to `HeimdallCore.TransportType`. Stdio is the default for Claude Code integrations.
- HTTP/SSE server transports are stubbed; they currently throw “not implemented.”
- The MCP process owns its stdio lifecycle and never hosts a Bridge listener. Support stays process-local by default;
  an explicit `--bridge-socket <path>` uses that existing Bridge host and skips the embedded daemon.
- The native tool catalog includes bounded `capture` for live screen/window/region recording or video ingest. It writes retained frames, `contact.png`, `metadata.json`, and optional MP4 output, so use tool allow/deny filters when exposing MCP to untrusted clients.
- UI automation tools include action-first additions: `set_value` directly mutates a settable accessibility value, and `perform_action` invokes a named accessibility action on an element from `see`.
- `click` preserves element IDs and queries when forwarding to automation, so action-first policy can use accessibility actions before synthetic fallback.

## Examples
```bash
# Start the Heimdall MCP server (defaults to stdio)
heimdall mcp

# Explicit transport selection
heimdall mcp serve --transport stdio

# Route MCP tools through an existing Bridge host
heimdall mcp serve --bridge-socket "$HOME/Library/Application Support/Heimdall/bridge.sock"
```

## Troubleshooting
- Verify Screen Recording + Accessibility permissions (`heimdall permissions status`).
- Confirm your target (app/window/selector) with `heimdall list`/`heimdall see` before rerunning.
- Re-run with `--json` or `--verbose` to surface detailed errors.
