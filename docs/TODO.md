---
summary: Track backlog of Heimdall feature ideas and automations under consideration
read_when:
  - reviewing or grooming upcoming Heimdall features
  - adding new automation ideas or evaluating feasibility
---

# Heimdall TODO / Feature Ideas

## Media & System Control

### Media Keys Support
Add ability to send media key events for controlling playback:
```bash
heimdall media play      # Play/pause
heimdall media pause
heimdall media next      # Next track
heimdall media previous  # Previous track
```

Use case: Control Spotify/Music without needing AppleScript hacks.

### Volume Control
Direct system volume control:
```bash
heimdall volume 50           # Set to 50%
heimdall volume up           # Increase by 10%
heimdall volume down         # Decrease by 10%
heimdall volume mute         # Toggle mute
heimdall volume 80 --ramp 5s # Gradually ramp to 80% over 5 seconds
```

Use case: Wake-up alarms, accessibility, automation scripts.

### Text-to-Speech
Built-in speech synthesis:
```bash
heimdall say "Hello Peter"
heimdall say "Wake up!" --voice Samantha --rate 200
heimdall say "Alert" --volume 80
```

Use case: Alerts, accessibility, wake-up alarms without needing `say` command.

---

## Example: Full Wake-up Alarm (Future Vision)

Once these features exist, a complete alarm could be:
```bash
heimdall say "Wake up Peter! Time for your adventure!"
heimdall volume 20
heimdall click "Gareth Emery" --app Safari --double
heimdall media play
heimdall volume 70 --ramp 10s
```

No AppleScript, no shell hacks - just Heimdall. 🔥

---

## Other Ideas

### Battery Monitoring
```bash
heimdall system battery      # Show battery status
heimdall system battery --json
```

### Brightness Control
```bash
heimdall brightness 50
heimdall brightness up/down
```

---

*Added: 2025-11-27 by Clawd during late-night alarm-building session*
