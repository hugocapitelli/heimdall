---
summary: 'Install and maintain the thin Heimdall CLI agent skill.'
read_when:
  - 'setting up Heimdall with AI agents'
  - 'updating the heimdall-cli skill'
---

# Agent Skill for Heimdall

The `heimdall-cli` skill teaches agents when and how to call the installed Heimdall CLI for macOS automation. It intentionally stays thin: agents should use live CLI help and canonical docs instead of a copied command reference that can drift.

## Install

Copy the skill directory into your agent's skills folder:

```bash
# Claude Code
mkdir -p ~/.claude/skills
cp -r skills/heimdall-cli ~/.claude/skills/

# OpenClaw
mkdir -p ~/.openclaw/skills
cp -r skills/heimdall-cli ~/.openclaw/skills/
```

Restart the agent after installing or updating the skill.

## Prerequisites

Install Heimdall and grant macOS permissions:

```bash
brew install eximIA-Ventures/tap/heimdall
heimdall permissions status
heimdall permissions grant
```

Agents should also use `heimdall learn`, `heimdall tools`, and `heimdall <command> --help` for the current command surface.

## Canonical Docs

- Skill file: `skills/heimdall-cli/SKILL.md`
- Command index: `docs/commands/README.md`
- Command pages: `docs/commands/*.md`
- Permissions: `docs/permissions.md`
- Subprocess/OpenClaw integration: `docs/integrations/subprocess.md`

## Maintenance Rule

Do not add generated per-command reference files to the skill. Update Commander metadata, `heimdall learn`, or `docs/commands/*` instead.
