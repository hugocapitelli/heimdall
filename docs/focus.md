---
summary: 'Review Window Focus and Space Management guidance'
read_when:
  - 'planning work related to window focus and space management'
  - 'debugging or extending features described here'
---

# Window Focus and Space Management

Heimdall provides intelligent window focusing that works seamlessly across macOS Spaces (virtual desktops), ensuring your automation commands always target the correct window.

## Table of Contents

- [Overview](#overview)
- [How It Works](#how-it-works)
- [Automatic Focus Management](#automatic-focus-management)
- [Focus Options](#focus-options)
- [Window Focus Command](#window-focus-command)
- [Space Management](#space-management)
- [Best Practices](#best-practices)
- [Troubleshooting](#troubleshooting)
- [Technical Details](#technical-details)

## Overview

Starting with v3, Heimdall includes comprehensive window focus management that:

- **Tracks window identity** across interactions using stable window IDs
- **Detects window location** across different Spaces
- **Switches Spaces automatically** when needed
- **Ensures window focus** before any interaction
- **Handles edge cases** like minimized windows, closed windows, and multi-display setups

This eliminates the need for manual window management in your automation scripts.

## How It Works

### Window Identity Tracking

Heimdall uses multiple methods to track windows:

1. **CGWindowID** - A stable identifier that persists for the window's lifetime
2. **AXIdentifier** - Optional developer-provided stable ID (rarely available)
3. **Window Title** - Human-readable but can change
4. **Window Index** - Position-based, least stable

When you use the `see` command, Heimdall stores the window's CGWindowID in the snapshot, allowing subsequent commands to reliably target the same window even if its title changes or it moves between Spaces.

### Focus Flow

When you execute a foreground interaction command (`type`, `click --foreground`, etc.), Heimdall:

1. **Retrieves window info** from the current snapshot
2. **Checks if window still exists** (handles closed windows gracefully)
3. **Detects which Space** contains the window
4. **Switches to that Space** if different from current
5. **Brings app to front** and focuses the specific window
6. **Verifies focus succeeded** before proceeding
7. **Executes your command** on the correctly focused window

## Automatic Focus Management

Foreground interaction commands automatically handle focus:

```bash
# These commands all include automatic focus management:
heimdall click "Submit" --foreground
heimdall type "Hello world"
heimdall scroll --direction down
heimdall menu click --app Safari --item "New Tab"
heimdall hotkey --keys "cmd,s"
heimdall drag --from B1 --to T2
```

### Default Behavior

By default, Heimdall will:
- ✅ Focus the target window before interaction
- ✅ Switch Spaces if the window is on a different desktop
- ✅ Wait up to 5 seconds for focus to complete
- ✅ Retry up to 3 times if focus fails
- ✅ Verify focus before proceeding

## Focus Options

Interaction commands that use foreground delivery support these focus-related options. `click`, `type`, `hotkey`, `press`, and `paste` default to background delivery when Heimdall can resolve a target process; pass `--foreground` when you want focus behavior.

### `--no-auto-focus`
Disables automatic focus management (not recommended).

```bash
heimdall click "Submit" --foreground --no-auto-focus
```

Use cases:
- When you've already manually focused the window
- For coordinate-based clicks that don't need window focus
- Testing or debugging focus issues

### `--focus-background`
Uses command-supported background delivery instead of activating the target app. For input commands that can resolve a target process, this is now the default; the flag is a legacy alias where still exposed.

```bash
heimdall hotkey "cmd,l" --app Safari
heimdall click --coords 420,180 --app Safari
heimdall type "hello" --app TextEdit
```

Use cases:
- Sending app shortcuts without stealing focus
- Clicking app-local coordinates without activating the target app
- Typing or pasting into a targeted app without activating it
- Keeping a long-running foreground workflow uninterrupted

Currently, `click`, `type`, `hotkey`, `press`, and `paste` use background delivery by default when `--app`, `--pid`, `--window-id`, or snapshot process metadata identifies a live process. Use `--foreground` for focused foreground input.

Background delivery is a delivery mode, not a focus mode. It cannot be combined with foreground focus timeout, retry, or Space-switching flags. Element/query clicks first try Accessibility actions. Keyboard input, coordinate clicks, and synthetic click fallback require Event Synthesizing; `heimdall permissions request-event-synthesizing` requests it for the selected bridge host by default, or for the local CLI with `--no-remote`. macOS does not acknowledge whether a target accepted a process-targeted synthetic event; Heimdall reports only that it sent the event to a live process after permission preflight.

### `--focus-timeout-seconds <seconds>`
Sets how long to wait for focus operations (default: 5.0).

```bash
heimdall type "Long text..." --focus-timeout-seconds 10
```

Use cases:
- Slow-loading applications
- Heavy system load
- Network-based apps that may be sluggish

### `--focus-retry-count <number>`
Sets how many times to retry focus operations (default: 3).

```bash
heimdall click "Save" --foreground --focus-retry-count 5
```

Use cases:
- Unreliable applications
- System under heavy load
- Critical operations that must succeed

### `--space-switch`
Forces Space switching even if window appears to be on current Space.

```bash
heimdall click "Login" --foreground --space-switch
```

Use cases:
- When macOS Space detection is unreliable
- Ensuring you're on the correct Space
- Debugging Space-related issues

### `--bring-to-current-space`
Moves the window to your current Space instead of switching to it.

```bash
heimdall type "Hello" --bring-to-current-space
```

Use cases:
- Keeping your current workspace
- Consolidating windows from multiple Spaces
- Avoiding Space switch animations

## Window Focus Command

For explicit window management, use the `window focus` command:

```bash
# Basic usage - focus window and switch Space if needed
heimdall window focus --app Safari

# Focus specific window by title
heimdall window focus --app Chrome --window-title "Gmail"

# Control Space behavior
heimdall window focus --app Terminal --space-switch never
heimdall window focus --app "VS Code" --space-switch always

# Move window to current Space
heimdall window focus --app TextEdit --move-here

# Skip focus verification for speed
heimdall window focus --app Finder --no-verify
```

### Options

- `--app <name>` - Application name, bundle ID, or PID
- `--window-title <title>` - Specific window title (partial match)
- `--window-index <number>` - Window index (0-based)
- `--space-switch [auto|always|never]` - Space switching behavior
- `--move-here` - Move window to current Space
- `--no-verify` - Skip focus verification

## Space Management

Heimdall provides comprehensive Space (virtual desktop) management:

### List Spaces

```bash
# List all user Spaces
heimdall space list

# Include system and fullscreen Spaces
heimdall space list --all

# JSON output
heimdall space list --json
```

### Current Space Info

```bash
# Show current Space details
heimdall space current
```

### Switch Spaces

```bash
# Switch to Space 2 (1-based numbering)
heimdall space switch --to 2

# Switch without waiting for animation
heimdall space switch --to 3 --no-wait
```

### Move Windows Between Spaces

```bash
# Move Safari to Space 3
heimdall space move-window --app Safari --to 3

# Move specific window
heimdall space move-window --app Chrome --window-title "Gmail" --to 2
```

### Find Windows

```bash
# Find which Space contains a window
heimdall space where-is --app "Visual Studio Code"

# Find specific window
heimdall space where-is --app Chrome --window-title "GitHub"
```

## Best Practices

### 1. Use Sessions

Always start with `see` to establish a snapshot:

```bash
# Good: Establishes snapshot with window tracking
heimdall see --app Safari
heimdall click "Login" --foreground
heimdall type "username"

# Less reliable: No window tracking
heimdall click "Login" --coords 100,200 --foreground
```

### 2. Let Heimdall Handle Focus

Don't manually manage windows:

```bash
# Don't do this:
heimdall window focus --app Safari
heimdall click "Submit"

# Do this instead (automatic focus):
heimdall click "Submit" --foreground
```

### 3. Handle Space Switches Gracefully

Be aware that Space switching takes time:

```bash
# For critical operations, increase timeout
heimdall click "Save" --foreground --focus-timeout-seconds 10

# Or move windows to avoid switching
heimdall type "Important data" --bring-to-current-space
```

### 4. Test Cross-Space Workflows

Test your automation across different Space configurations:

```bash
# Test with window on different Space
heimdall space move-window --app YourApp --to 2
heimdall see --app YourApp  # Should auto-switch
heimdall click "Test Button" --foreground
```

## Troubleshooting

### "Window in different Space" Error

This occurs when Space switching is disabled:

```bash
# Solution 1: Allow Space switching (default)
heimdall click "Button" --foreground  # Will auto-switch

# Solution 2: Move window to current Space
heimdall click "Button" --foreground --bring-to-current-space

# Solution 3: Manually switch first
heimdall space switch --to 2
heimdall click "Button" --foreground
```

### "Window not found" Error

The window may have been closed or minimized:

```bash
# Check if window still exists
heimdall list windows --app YourApp

# For minimized windows, restore first
heimdall window restore --app YourApp
heimdall click "Button" --foreground
```

### "Focus timeout" Error

The window is taking too long to focus:

```bash
# Increase timeout
heimdall click "Button" --foreground --focus-timeout-seconds 10

# Or increase retry count
heimdall click "Button" --foreground --focus-retry-count 5
```

### Focus Not Working

If automatic focus isn't working:

```bash
# Debug with explicit focus
heimdall window focus --app YourApp --verbose

# Check permissions
heimdall list permissions

# Try without focus (for testing)
heimdall click "Button" --foreground --no-auto-focus
```

## Implementation notes (internal)
- Window identity prefers `CGWindowID`, with `AXIdentifier`/title/index as fallbacks; sessions persist the ID for follow-up commands.
- Space management uses CGS APIs (`CGSCopySpaces`, `CGSManagedDisplaySetCurrentSpace`, add/remove windows to spaces) via `SpaceUtilities`.
- Focus pipeline: resolve window → ensure it exists → detect space → switch or move → bring app frontmost → focus window → verify → run command. Flags map to helpers (`--space-switch`, `--move-here`, retries/timeouts).
- Tests live in CLI/Core; keep them in sync when changing SpaceUtilities or focus options.

## Technical Details

### Implementation

Focus management is implemented using:

- **CGWindowID** - Core Graphics window identifiers
- **CGSSpace APIs** - Private APIs for Space management
- **AXUIElement** - Accessibility APIs for window focus
- **NSWorkspace** - AppKit APIs for application activation

### Performance

- Focus operations typically complete in 50-200ms
- Space switching adds 200-500ms (animation time)
- Window ID lookup is O(1) when available
- Fallback to title search is O(n) where n = number of windows

### Limitations

1. **Multiple Displays** - Currently optimized for single display setups
2. **Full Screen Apps** - May have limited Space mobility
3. **Stage Manager** - Experimental support, may have edge cases
4. **Minimized Windows** - Cannot be focused directly (must restore first)

### Snapshot Storage

Window information stored in snapshots:

```json
{
  "windowID": 12345,
  "windowAXIdentifier": null,
  "bundleIdentifier": "com.apple.Safari",
  "applicationName": "Safari",
  "windowTitle": "Apple",
  "lastFocusTime": "2025-01-28T10:30:00Z"
}
```

This allows commands to quickly locate and focus the correct window without searching.

## See Also

- [Automation guide](automation.md)
- [Space Command Reference](commands/space.md)
- [Window Command Reference](commands/window.md)
- [Permissions](permissions.md)
