---
summary: 'Review Heimdall 3.0 System Specification guidance'
read_when:
  - 'planning work related to heimdall 3.0 system specification'
  - 'debugging or extending features described here'
---

# Heimdall 3.0 System Specification

**Status:** Living document · **Last updated:** 2025-11-14

Heimdall 3.0 is the single automation stack powering the CLI, macOS app, agent runtime, and MCP integrations. This spec replaces older menu-bar-only drafts and captures the source-of-truth architecture reflected in the current codebase (`HeimdallAutomation`, `HeimdallAgentRuntime`, `HeimdallVisualizer`, CLI targets, and the Heimdall.app bundle).

---

## 1. Vision & Scope

Heimdall’s mission is to make macOS GUI automation as deterministic—and debuggable—as modern web automation. Key principles:

1. **CLI-first:** Every capability must be exposed through the `heimdall` binary. Other surfaces (Heimdall.app, agents, MCP) are thin shells over the same Swift services.
2. **Semantic interaction:** Commands operate on accessibility metadata (roles, labels, element IDs) instead of raw coordinates wherever possible.
3. **Visual transparency:** All interactions should be explainable via JSON output, logs, and annotated screenshots so humans/agents can reason about state.
4. **Reliability by default:** Commands autofocus windows (`FocusCommandOptions`), wait for actionable elements, and reuse sessions instead of forcing manual sleeps.
5. **Agent awareness:** Outputs are machine-friendly (`--json`), and behaviors are documented in `docs/commands/*.md` so autonomous clients receive the same guidance as humans.

**Scope:**
- CLI automation (`Apps/CLI`) built on `HeimdallCore` services.
- Heimdall.app menu-bar UI + inspector/visualizer overlays.
- Agent runtime (Tachikoma + HeimdallAgentService) including `heimdall agent` & MCP server (`heimdall mcp`).
- Shared infrastructure such as session caching, configuration, permissions, and logging.

Not in scope: backwards compatibility with pre-3.0 CLIs, legacy argument parser usage, or duplicate menu-bar prototypes.

---

## 2. Product Surfaces

| Surface | Entry point | Purpose | Notes |
| --- | --- | --- | --- |
| CLI | `heimdall …` | Primary automation surface with Commander-based command tree, JSON outputs, and agent-friendly logging. | Default actor is `@MainActor`. Commands live under `Apps/CLI/Sources/HeimdallCLI/Commands`. |
| Heimdall.app | `Apps/Heimdall` | Menu-bar UI + inspector. Shares `HeimdallServices()` with CLI and registers defaults via `services.installAgentRuntimeDefaults()`. | Running via `polter heimdall …` during local development starts the UI alongside the CLI binary. |
| Visualizer | `HeimdallVisualizer` target | Animations, overlays, and progress indicators consumed by both CLI and app. | Communicates through the service layer (no direct AppKit glue inside commands). |
| Agent runtime | `HeimdallAgentRuntime` + Tachikoma | Implements `heimdall agent`, GPT‑5/Sonnet integrations, dry-run planners, audio input, and MCP tools. | System prompt + tool descriptions live in `HeimdallAgentService.generateSystemPrompt()` and `create*Tool()` helpers. |
| MCP server | `heimdall mcp` | Exposes native tools via Model Context Protocol. | Uses `HeimdallMCPServer`. |

---

## 3. Core Modules & Services

### 3.1 HeimdallAutomation (`Core/HeimdallCore/Sources/HeimdallAutomation`)
- Capture: `ScreenCaptureService`, `ImageCaptureBridge`, ScreenCaptureKit integration.
- Automation: `UIAutomationService`, `AutomationServiceBridge` for click/type/scroll/etc.
- Windows/Spaces/Menus/Dock/Dialog services with high-level bridges consumed by commands.
- Snapshot management: `SnapshotManager` (stores UI automation snapshots under `~/.heimdall/snapshots/<snapshot-id>/`).

### 3.2 HeimdallAgentRuntime
- `HeimdallAgentService`: orchestrates tools, system prompt, MCP tool registry.
- `AgentDisplayTokens`: maps tool names to icons/text for progress output.
- Tachikoma integrations for GPT‑5, Claude, Grok, Ollama, including audio streams (`--audio`, `--audio-file`, `--realtime`).

### 3.3 HeimdallVisualizer
- Animation + overlay payloads for CLI/app progress indicators.
- Receives structured events from `HeimdallServices` so both CLI and UI show the same feedback.

### 3.4 Command Runtime (`Apps/CLI/Sources/HeimdallCLI/Commands/Base`)
- `CommandRuntime` wires Commander parsing to the services layer.
- Global options (verbose/log-level/json) are hydrated in `CommandRuntimeOptions` and made available through `RuntimeOptionsConfigurable`.
- `FocusCommandOptions` and `WindowIdentificationOptions` are reusable option groups; they map CLI flags to strongly typed structs used by automation services.

### 3.5 HeimdallServices lifecycle
```swift
@MainActor
let services = HeimdallServices()
services.installAgentRuntimeDefaults()
```
- Required in every surface that instantiates `HeimdallServices` directly (tests, custom daemons, etc.).
- Registers agent runtime defaults so MCP tools, CLI, and Heimdall.app share the same service instances.
- CLI entry point (`HeimdallEntryPoint.swift`) creates a single `HeimdallServices` per process through `CommandRuntimeExecutor`.

---

## 4. Snapshot Lifecycle & Storage

1. **Creation:** `heimdall see` captures the target, runs element detection, and writes a snapshot under `~/.heimdall/snapshots/<snapshot-id>/` via `SnapshotManager` (`snapshot.json`, plus `raw.png` / `annotated.png` when available).
2. **Resolution:** Interaction commands call `services.snapshots.getMostRecentSnapshot()` when `--snapshot` is omitted. Coordinate-only commands skip snapshot usage entirely to avoid stale data.
3. **Reuse:** Commands that focus applications (`click`, `type`, etc.) merge snapshot info with explicit `--app` or `FocusCommandOptions` to bring the right window/Space forward before interacting.
4. **Cleanup:** `heimdall clean` proxies into `services.files.clean*Snapshots` helpers. Users can delete all snapshots, those older than N hours, or a single snapshot ID; `--dry-run` reports would-be deletions without touching disk.

This shared cache is the hand-off mechanism between CLI invocations, custom scripts, and agents. Nothing else should read/write UI maps manually.

---

## 5. CLI Runtime Overview

- Commands are pure Swift structs conforming to `ParsableCommand` + optional protocols (`ApplicationResolvable`, `ErrorHandlingCommand`, `RuntimeOptionsConfigurable`).
- Commander metadata (`CommanderSignatureProviding`) replaces the previous ArgumentParser reflection and feeds both `heimdall help` and `heimdall learn`.
- Long-running or high-level commands (agents, MCP) still run on the main actor but hand heavy work to services that may hop threads internally.
- Every command documents its behavior in `docs/commands/<command>.md`. Use those docs for flag-level reference; this spec only covers architecture coupling.

Common helpers:
- `AutomationServiceBridge`: click/type/scroll/sleep wrappers that add waits and error hints.
- `ensureFocused(...)`: centralizes Space switching, retries, and no-auto-focus overrides.
- `ProcessServiceBridge`: loads and executes `.heimdall.json` automation scripts for `heimdall run`.

---

## 6. Heimdall.app & Visualizer

- SwiftUI menu-bar app housed in `Apps/Heimdall`. Maintains a long-lived `@State private var services = HeimdallServices()` and registers runtime defaults immediately.
- Presents chat/voice UI tied to `HeimdallAgentService`, progress timeline (Visualizer feed), and inspector overlays.
- Shares the same logging + configuration stack as the CLI; `HeimdallServices` guarantees parity between app and CLI behaviors.
- Visualizer target listens for events (captures, element highlights, agent step updates) and renders them both in the app and as CLI overlays when supported.

---

## 7. Agent Runtime & MCP

### 7.1 `heimdall agent`
- Lives under `Apps/CLI/Sources/HeimdallCLI/Commands/AI/AgentCommand.swift`.
- Supports natural-language tasks, `--dry-run`, `--max-steps`, `--resume` / `--resume-session`, `--list-sessions`, `--no-cache`, and audio options.
- Output modes (`minimal`, `compact`, `enhanced`, `quiet`, `verbose`) adapt to terminal capabilities via `TerminalDetector`.
- Uses Tachikoma to call GPT-5.5, Claude Fable 5/Opus 4.8, or Gemini 3.1. Session metadata is stored via `AgentSessionInfo` for resume flows.

### 7.2 MCP (`heimdall mcp`)
- `serve` starts `HeimdallMCPServer` over stdio/HTTP/SSE.
- `heimdall mcp` defaults to `serve` so server startup does not require a subcommand.
- Native Heimdall tools are registered via `MCPToolRegistry`.

---

## 8. Primary Workflows

1. **Capture → Act loop**
   - `see` generates snapshot files + annotated PNG (optional) and prints the `snapshot_id`.
   - Interaction commands automatically pick up the freshest snapshot (unless `--snapshot` overrides) and autofocus the relevant window.
   - Logs + JSON output include timings, UI bounds, and hints for debugging (e.g., element not found suggestions).

2. **Configuration & Permissions**
   - `heimdall config` manages `~/.heimdall/config.json` (JSONC), credentials, and custom AI providers. Commands directly call `ConfigurationManager` so the CLI/app read identical settings at startup.
   - `heimdall permissions status|grant` uses `PermissionHelpers` to inspect/describe Screen Recording, Accessibility, Full Disk Access, etc. All automation commands should fail fast with actionable errors when permissions are missing.

3. **Automation Scripts & Agents**
   - `.heimdall.json` scripts (executed via `heimdall run`) call the same commands internally; results are aggregated into `ScriptExecutionResult` for CI-friendly logging.
   - `heimdall agent` builds on top of those tools: it plans via GPT‑5/Sonnet, emits progress (Visualizer + stderr), and stores session history so users can resume or inspect steps. Agents always call the public CLI tools, so debugging any failure is as simple as rerunning the emitted sequence manually.

4. **MCP Server**
   - Running `heimdall mcp` or `heimdall mcp serve` lets Codex, Claude Code, Cursor, or MCP Inspector consume Heimdall tools directly.

---

## 9. Future Work & Open Questions

- **Space/window telemetry:** continue refining `SpaceCommand` outputs so CLI/app/agent logs include explicit display + Space IDs for every focused window.
- **Right-button swipes:** `SwipeCommand` currently rejects `--right-button`; hooking that path up through `AutomationServiceBridge.swipe` is tracked separately.
- **Inspector unification:** Heimdall.app, CLI overlays, and `docs/research/interaction-debugging.md` fixtures should share a single component catalog so new detectors (e.g., hidden web fields) land once and benefit all surfaces.

For flag-level behavior, troubleshooting steps, and real-world examples, refer to the per-command docs in `docs/commands/`. This spec focuses on how the pieces fit together; the command docs capture day-to-day usage.
