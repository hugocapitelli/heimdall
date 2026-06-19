---
summary: 'Manage Heimdall configuration and AI providers via heimdall config'
read_when:
  - 'editing ~/.heimdall/config.json or credentials safely'
  - 'adding/testing custom AI providers and API keys'
---

# `heimdall config`

`heimdall config` owns everything under `~/.heimdall/`: the JSONC config file, the credential store, and the list of custom AI providers. Each subcommand runs on the main actor so it can call the same `ConfigurationManager` used by the CLI at startup, which means the output always reflects what the runtime will actually load.

## Subcommands
| Subcommand | Purpose | Key flags |
| --- | --- | --- |
| `init` | Create a default `config.json` (respects `--force`) and print provider readiness (env / credentials / OAuth) in human mode. | `--force` overwrites an existing file; `--timeout` (sec) to bound live checks (default 30). |
| `show` | Print either the raw file or the fully merged “effective” view (config + env + credentials); human `--effective` also live-validates providers. | `--effective` switches to the merged view; `--timeout` (sec) bounds validation; JSON mode emits a standard `{ success, data }` object with no appended text. |
| `edit` | Opens the config in `$EDITOR` (or the `--editor` you pass) and validates the result after you quit. | `--editor` overrides the detected editor. |
| `validate` | Parses the config without writing anything and surfaces syntax/errors. | None. |
| `add` | Store a provider credential and validate it immediately. | `add openai|anthropic|grok|gemini|openrouter <secret>`; `--timeout` (sec, default 30). |
| `status` | Display provider credential readiness. | `--timeout` (sec, default 30). |
| `login` | Run an OAuth flow (no API key stored) for supported providers. | `login openai` (ChatGPT/Codex), `login anthropic` (Claude Pro/Max). |
| `set-credential` | Legacy alias for `add <key> <value>`. | Positional `<key> <value>` pair. |
| `add-provider` | Append or replace a custom AI provider entry. | Positional `<provider-id>` plus `--type openai|anthropic`, `--name`, `--base-url`, `--api-key`, `--headers key:value,…`, `--description`, `--force`, `--dry-run`. |
| `list-providers` | Dump built-in + custom providers plus whether they’re enabled. | `--json` follows the same schema that the runtime loads. |
| `test-provider` | Fires a quick `/models` request (or Anthropic equivalent) against the provider definition to make sure credentials/base URL are valid. | Positional `<provider-id>`. |
| `remove-provider` | Delete a custom provider entry. | Positional `<provider-id>` plus optional `--force` and `--dry-run`. |
| `models-provider` | Check the provider endpoint and list configured models, or return discovered OpenAI-compatible models with `--discover`. | Positional `<provider-id>` plus optional `--discover` and `--save`. |

## Implementation notes
- The underlying auth/config plumbing lives in the shared Tachikoma library and the `tachikoma config` CLI; Heimdall sets `TachikomaConfiguration.profileDirectoryName = ".heimdall"` so both tools read/write the same `~/.heimdall/credentials` without copying environment variables.
- Configuration files are JSON-with-comments: the loader strips `//` / `/* */` comments and interpolates `${VAR}` placeholders before merging with credentials and environment variables (same logic the CLI uses on startup).
- `add`/`login`/`set-credential` write through `ConfigurationManager.shared`, so they use macOS file permissions + atomic temp-file renames; partial writes won’t corrupt the store even if the process crashes.
- Provider readiness in human `init`/`show --effective` output is live-validated with per-provider pings (OpenAI/Codex, Anthropic, Grok/xai, Gemini, OpenRouter). Timeouts default to 30s and are caller overridable. JSON mode skips appended readiness text so stdout remains parseable.
- Provider management commands share the same validation helpers: IDs must match `^[A-Za-z0-9-_]+$`, and provider types are limited to `.openai` or `.anthropic`. Headers passed via `--headers KEY:VALUE,…` are parsed into a `[String:String]` dictionary before being serialized back to disk.
- `test-provider` and every `models-provider` invocation contact the actual endpoint (respecting proxy, TLS, and custom headers). Without `--discover`, the model list still comes from configuration, but endpoint errors and timeouts are reported. With `--discover`, an OpenAI-compatible provider returns the remote model list.
- All subcommands are `RuntimeOptionsConfigurable`, so global `--json` or `--verbose` flags work uniformly (handy when you script config changes).

## Examples
```bash
# Create a clean config + show the merged view
heimdall config init --force
heimdall config show --effective

# Add and validate an OpenRouter key
heimdall config add openrouter sk-or-v1-...
heimdall agent --model openrouter/xiaomi/mimo-v2.5-pro "summarize this window"

# Add and validate keys (stores even if validation fails; warns on failure)
heimdall config add openai sk-live-...
heimdall config add anthropic sk-ant-...
heimdall config add grok xai-...
heimdall config add gemini ya29...
heimdall config add openrouter sk-or-v1-...

# OAuth logins (no API key stored)
heimdall config login openai
heimdall config login anthropic

# Manage a custom OpenAI-compatible endpoint
heimdall config add-provider local-ollama \
  --type openai \
  --name "Local Ollama" \
  --base-url "http://localhost:11434/v1" \
  --api-key "dummy-key"
heimdall config test-provider local-ollama
heimdall config models-provider local-ollama --discover --save
heimdall config remove-provider local-ollama --force
```

## Troubleshooting
- Verify Screen Recording + Accessibility permissions (`heimdall permissions status`).
- Confirm your target (app/window/selector) with `heimdall list`/`heimdall see` before rerunning.
- Re-run with `--json` or `--verbose` to surface detailed errors.
