---
summary: 'Insert millisecond delays via heimdall sleep'
read_when:
  - 'throttling CLI scripts between UI actions'
  - 'forcing agents to wait for animations without adding custom loops'
---

# `heimdall sleep`

`sleep` pauses the CLI for a fixed duration (milliseconds). It is the simplest way to add breathing room between scripted steps or to wait for macOS animations when you can’t rely on an element becoming available yet.

## Usage
| Argument | Description |
| --- | --- |
| `<duration>` | Positive integer in milliseconds. Global `--json` works as usual. |

## Implementation notes
- Durations ≤0 trigger a validation error before any waiting occurs.
- The command uses `Task.sleep` with millisecond → nanosecond conversion, so it respects cancellation if the surrounding script aborts.
- After waking it reports both the requested and actual duration (rounded) so you can spot scheduler hiccups when running under load.

## Examples
```bash
# Sleep 1.5 seconds
heimdall sleep 1500

# Guard a flaky UI transition inside a script
heimdall run flow.heimdall.json --no-fail-fast \
  && heimdall sleep 750 \
  && heimdall click "Open"
```

## Troubleshooting
- Verify Screen Recording + Accessibility permissions (`heimdall permissions status`).
- Confirm your target (app/window/selector) with `heimdall list`/`heimdall see` before rerunning.
- Re-run with `--json` or `--verbose` to surface detailed errors.
