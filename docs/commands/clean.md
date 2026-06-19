---
summary: 'Prune snapshot caches via heimdall clean'
read_when:
  - 'saving disk space or nuking stale snapshot artifacts'
  - 'debugging interactions that still reference an old snapshot ID'
---

# `heimdall clean`

`clean` removes entries from `~/.heimdall/snapshots/` by age, by ID, or wholesale. Because every `see`/`click` pipeline streams screenshots and UI maps into that cache, it can grow quickly; this command is the supported way to prune it without deleting unrelated files.

## Modes
| Flag | Effect |
| --- | --- |
| `--all-snapshots` | Delete every cached snapshot directory. |
| `--older-than <hours>` | Delete snapshots older than the given hour threshold (defaults to 24 if omitted). |
| `--snapshot <id>` | Remove a single snapshot by folder name (the `snapshotId` from `see`). |
| `--dry-run` | Print what would be removed without touching disk. |

Only one of the three selection flags may be supplied at a time; the command validates this before doing any IO.

## Implementation notes
- Cleanup work is delegated to `services.files` (`cleanAllSnapshots`, `cleanOldSnapshots`, `cleanSpecificSnapshot`), so it benefits from the same file-locking + sandbox awareness as the rest of Heimdall.
- Text output summarizes number of snapshots removed and bytes freed (using `ByteCountFormatter`), while JSON output wraps the raw `CleanResult` with an `executionTime` so you can log metrics.
- When `--snapshot <id>` misses, the underlying `FileServiceError.snapshotNotFound` is surfaced with actionable messaging instead of silently succeeding.

## Examples
```bash
# Preview what would be deleted without actually removing files
heimdall clean --older-than 12 --dry-run

# Remove the snapshot returned from the last `see` run
SNAPSHOT=$(heimdall see --json | jq -r '.data.snapshot_id')
heimdall clean --snapshot "$SNAPSHOT"
```

## Troubleshooting
- Verify Screen Recording + Accessibility permissions (`heimdall permissions status`).
- Confirm your target (app/window/selector) with `heimdall list`/`heimdall see` before rerunning.
- Re-run with `--json` or `--verbose` to surface detailed errors.
