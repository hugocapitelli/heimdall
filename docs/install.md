---
title: Install Heimdall
summary: 'Install Heimdall through Homebrew, npm/MCP, the Mac app, or a source checkout.'
description: Install the Heimdall CLI, MCP server, or Mac app. Homebrew, npm, and source paths.
read_when:
  - 'setting up Heimdall for the first time'
  - 'choosing between Homebrew, npm, Mac app, and source builds'
---

# Install

Heimdall ships in three flavors. They all use the same Swift core and the same toolset — pick whichever surface fits your workflow.

## Homebrew (recommended)

The CLI is signed, notarized, and lives in [steipete/homebrew-tap](https://github.com/steipete/homebrew-tap).

```bash
brew install hugocapitelli/tap/heimdall
heimdall --version
```

Update with `brew upgrade hugocapitelli/tap/heimdall`.

## npm (for MCP clients)

The npm package wraps the same CLI plus an MCP shim, so you can launch the server with `npx`:

```bash
npx -y @hugocapitelli/heimdall mcp
```

This is the form you point Codex, Claude Code, and Cursor at. See [MCP.md](MCP.md).

## Mac app

The full menu-bar app (visualizer, permission flows, status item) is on the [Releases](https://github.com/hugocapitelli/heimdall/releases/latest) page. The app and CLI are separate installs; use Homebrew or npm above when you also need the `heimdall` command on your `PATH`.

## Build from source

Requires macOS 15.0+ and a Swift 6.2+ toolchain. See [platform-support.md](platform-support.md)
for the support matrix across the CLI, app, Swift packages, and pnpm helper scripts.

```bash
git clone --recurse-submodules https://github.com/hugocapitelli/heimdall.git
cd Heimdall
pnpm install
pnpm run build:cli         # debug build
pnpm run build:swift:all   # universal release
```

The output binary lives under `Apps/CLI/.build/...`. See [building.md](building.md) for signing, notarization, and the `pnpm run poltergeist:haunt` rapid-rebuild loop.

## Verify

```bash
heimdall --version
heimdall permissions status
heimdall list apps
```

If any of those error out, jump to [permissions.md](permissions.md).
