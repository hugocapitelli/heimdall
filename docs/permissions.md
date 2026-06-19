---
summary: 'Grant required macOS permissions and understand performance trade-offs for Heimdall.'
read_when:
  - 'Heimdall cannot capture screens or focus windows'
  - 'tuning capture performance or troubleshooting permission dialogs'
---

# Permissions & Performance

## Requirements

- **macOS 15.0+ (Sequoia)** – core automation APIs depend on Sequoia.
- **Screen Recording (required)** – enables CGWindow capture and multi-app automation.
- **Accessibility (recommended)** – improves window focus, menu interaction, dialog control, and action-based element/query clicks.
- **Event Synthesizing (optional)** – enables background keyboard input, coordinate clicks, and synthetic click fallback without activating the target app.

For build and runtime version details, see [platform-support.md](platform-support.md).

## Granting Permissions

1. **Screen Recording**
   - System Settings → Privacy & Security → Screen & System Audio Recording.
   - Run `heimdall permissions request-screen-recording` to trigger the prompt when macOS allows one.
   - Enable Terminal, your editor, or whatever shell runs `heimdall`.
   - If you installed with Homebrew, make sure the enabled entry points at the current Heimdall binary; upgrades can move it to a new Cellar version path.
   - Benefit: fast CGWindow enumeration and background captures.

2. **Accessibility**
   - System Settings → Privacy & Security → Accessibility.
   - Enable the same terminals/IDEs so Heimdall can send clicks/keystrokes reliably.

3. **Event Synthesizing**
   - Run `heimdall permissions request-event-synthesizing`.
   - By default this requests access for the selected Heimdall Bridge host, which is the process that sends background input. Add `--no-remote` to request access for the local CLI process instead.
   - If needed, enable Heimdall in System Settings → Privacy & Security → Accessibility.
   - Benefit: process-targeted typing, hotkeys, key presses, paste, coordinate clicks, and click fallback without focus stealing.
   - If you prefer focused/global input, pass `--foreground` to the interaction command; foreground mode still benefits from Accessibility for focusing windows.

4. **Check Permissions**
   ```bash
   heimdall permissions status    # Check current permission status
   heimdall permissions status --all-sources
   heimdall permissions grant     # Show grant instructions
   ```

## Bridge and subprocess runners

`heimdall permissions status` prints a `Source:` line. If it says `Heimdall Bridge`, capture and automation
permissions are being checked through an explicit socket, the selected reusable daemon, or a healthy Heimdall.app
fallback. Grant Screen Recording and Accessibility to that host process,
or bypass Bridge for local capture only when the caller is known to run in the active Aqua GUI session:

```bash
heimdall see --mode screen --screen-index 0 --no-remote --capture-engine cg --json
```

This is useful for app-launched subprocess runners where the parent process has TCC grants but the selected host
does not. For SSH, LaunchAgent, Codex, and other background launchd sessions, prefer the Bridge path even when
TCC appears granted; CoreGraphics can otherwise report success while returning only the desktop wallpaper or a
redacted image. Passing `--capture-engine` is a local-debug override and disables Bridge selection for that
command.

Use `heimdall permissions status --all-sources` to compare the selected Bridge host and local CLI process side by side.

## Performance Tips

- **Hybrid enumeration** – with Screen Recording enabled, Heimdall prefers the CGWindowList APIs and falls back to AX only when necessary.
- **Built-in timeouts** – window/menu operations have ~2 s default timeouts to avoid hangs; adjust via CLI options if needed.
- **Parallel processing** – when both permissions are enabled, window queries and captures stream concurrently.

If automation feels sluggish, confirm permissions, then re-run with `--verbose` to inspect timings.
