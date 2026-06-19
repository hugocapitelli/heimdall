---
title: Quickstart
summary: 'First-run walkthrough for permissions, capture, see, click, type, agent mode, and MCP setup.'
description: First capture, first click, first agent run with Heimdall. Five minutes from install to working automation.
read_when:
  - 'validating a fresh Heimdall install'
  - 'showing users the shortest path from install to working automation'
---

# Quickstart

This page assumes you've already followed [install.md](install.md). If `heimdall --version` prints a version, you're ready.

## 1. Grant permissions

```bash
heimdall permissions status
heimdall permissions grant
heimdall permissions request-screen-recording
```

`grant` opens System Settings to the right pane. You need **Screen Recording** (required) and **Accessibility** (recommended). Re-run `permissions status` until both are green. Background keyboard input, coordinate clicks, and synthetic click fallback also need **Event Synthesizing**; element/query clicks can use Accessibility actions alone. See [permissions.md](permissions.md).

## 2. Take a screenshot

```bash
# whole screen -> ./screen.png
heimdall image --mode screen --path screen.png

# only the focused window
heimdall image --mode frontmost --path focused.png

# a specific app's frontmost window
heimdall image --app Safari --path safari.png
```

The output is a regular PNG. Add `--format jpeg --quality 85` for smaller files. See [commands/image.md](commands/image.md) for every flag.

If you are running from SSH, a LaunchAgent, Codex, or another background launchd session, use a Heimdall Bridge
host with Screen Recording permission. Local capture-engine overrides are for debugging and can produce
wallpaper-only screenshots in background sessions.

Normal CLI automation uses a healthy reusable daemon, then a capable Heimdall.app Bridge host, and otherwise starts
the daemon on demand. `heimdall bridge status --verbose` shows the selected runtime.

## 3. Inspect the UI

`see` returns a structured map of clickable elements with stable IDs:

```bash
heimdall see --app Safari --json | jq '.elements[0:3]'
```

Add `--annotate` to write a labelled PNG you can eyeball:

```bash
heimdall see --app Safari --annotate --path safari.png
```

Each element has `id`, `role`, `label`, `frame`, and `actions`. Pass an `id` to other commands to act on it.

## 4. Click and type

```bash
heimdall click "Address and search bar" --app Safari
heimdall type "github.com/hugocapitelli/heimdall" --app Safari --return
```

Coordinates also work: `heimdall click --coords 480,120 --app Safari`. With app/window target flags, click coordinates are target-window-relative; add `--global-coords` for screen coordinates. Add `--foreground` only when the target app requires focused input. See [automation.md](automation.md) for the full input vocabulary.

By default these targeted commands use background delivery: Safari can receive the click and text without becoming frontmost. If the target field ignores background input, rerun the same command with `--foreground` to focus the target first.

## 5. Run an agent

The agent picks tools, plans, and executes — give it a goal in natural language:

```bash
heimdall agent "Open Safari, go to github.com, and search for Heimdall"
```

Watch the visualizer overlay as it works. Pause/resume with `heimdall agent --resume <session-id>`. See [commands/agent.md](commands/agent.md) for provider switching and session management.

## 6. (Optional) Wire up MCP

Want Codex, Claude Code, or Cursor to drive Heimdall? Drop this into your MCP client config:

```json
{
  "mcpServers": {
    "heimdall": {
      "command": "npx",
      "args": ["-y", "@hugocapitelli/heimdall", "mcp"]
    }
  }
}
```

Full setup, including environment variables and provider keys, is in [MCP.md](MCP.md).

## What next?

- [Automation overview](automation.md) — every input primitive, when to use which.
- [Agent](commands/agent.md) — providers, sessions, tools.
- [MCP](MCP.md) — expose Heimdall to any MCP client.
- [Configuration](configuration.md) — env vars, profiles, credentials.
