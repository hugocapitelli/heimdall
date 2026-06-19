---
summary: 'Diagnose Heimdall Bridge host connectivity via heimdall bridge'
read_when:
  - 'verifying whether the CLI is using Heimdall.app / Clawdbot.app as a Bridge host'
  - 'debugging codesign / TeamID failures for bridge.sock connections'
  - 'checking which socket path Heimdall is probing'
---

# `heimdall bridge`

`heimdall bridge` reports how the CLI resolves a Heimdall Bridge host (the socket-based TCC broker used for Screen Recording / Accessibility / AppleScript operations).

## Subcommands
| Name | Purpose |
| --- | --- |
| `status` (default) | Probes the configured socket paths, attempts a Bridge handshake, and reports which host would be selected (or if Heimdall will fall back to local in-process execution). |

## Notes
- Host discovery order is documented in `docs/bridge-host.md`.
- `--no-remote` (or `HEIMDALL_NO_REMOTE`) skips remote probing and forces local execution.
- `--bridge-socket <path>` (or `HEIMDALL_BRIDGE_SOCKET`) overrides host discovery and probes only that socket.
- Hosts validate callers by code signature TeamID. If the host rejects the client (`unauthorizedClient`), install a signed Heimdall CLI build or enable the debug-only escape hatch on the host.
- If `bridge status` reports `internalError` / “Bridge host returned no response”, the probed host likely closed the socket without replying (older host builds). Hosts built from `main` after 2025-12-18 return a structured `unauthorizedClient` error instead, which is much easier to debug.
- If a candidate reports `perm: SR=N`, grant Screen Recording to that host app. For capture-only subprocesses whose caller already has Screen Recording, bypass Bridge with `--no-remote --capture-engine cg`.

## Examples
```bash
# Human-readable status (selected host only)
heimdall bridge status

# Full probe results + structured output for agents
heimdall bridge status --verbose --json | jq '.data'

# Probe a specific host socket path
heimdall bridge status --bridge-socket \
  ~/Library/Application\ Support/clawdbot/bridge.sock

# Probe Claude Desktop host socket path (if Claude.app hosts HeimdallBridge)
heimdall bridge status --bridge-socket \
  ~/Library/Application\ Support/Claude/bridge.sock

# Force local (skip Heimdall.app / Clawdbot.app hosts)
heimdall bridge status --no-remote

# OpenClaw/subprocess capture workaround when the caller already has Screen Recording
heimdall see --mode screen --screen-index 0 \
  --no-remote --capture-engine cg --json
```
