---
summary: "AXorcist↔Heimdall boundary: keep AXorcist lean AX toolkit, push heuristics to Heimdall; current state + next actions."
read_when:
  - "planning refactors that touch AXorcist or Heimdall AX boundaries"
  - "deciding where AX and CG event helpers should live"
  - "adding or adjusting accessibility-related APIs"
---

# AXorcist Boundary & API Refactor (Nov 18, 2025)
_Status: Archived · Focus: keeping AXorcist lean and pushing heuristics to Heimdall._

## Current snapshot
- InputDriver now hosts all click/drag/scroll/hotkey paths for Heimdall UI services; Heimdall no longer posts CGEvents directly.
- SwiftLint rule in Heimdall warns on AXUIElement/CGEvent usage or ApplicationServices imports in UI services.
- WindowIdentityUtilities wraps `AXWindowResolver`; MouseLocationUtilities delegates to `AppLocator`.
- CaptureOutput tightened: bounded SCStream timeout + test hooks; CLI tests pass with automation skipped.
- Open warnings to chase: `CGWindowListCreateImage` deprecation in `PermissionCommand`, unused-result warnings in `VisualizerCommand` demo steps.

## Boundary decision
- **AXorcist:** generic AX glue—element wrappers, permission/assert helpers, window/app lookup, input synthesis, attribute casting, timeouts/retry helpers, and light logging hooks. No Heimdall-specific heuristics (menus/dialog scoring, snapshot caches).
- **Heimdall:** heuristics and UX: menu/dock/dialog specialization, scoring/ranking, overlays, agent/session state.
- Rule: if any macOS automation user would want it, keep it in AXorcist; if it embeds Heimdall behavior, keep it in Heimdall.

## API improvements to ship in AXorcist
- Provide `AXApp`/`AXWindowHandle` facades so callers never need `AXUIElementCreateApplication` or raw attributes.
- Expand `InputDriver` ergonomics without overhead: optional `moveIfNeeded(from:)`, `scroll(lines:at:)`, safe delay presets, and cursor caching helpers.
- Add `AXTimeoutPolicy` + `withAXTimeout` utilities (reuse Heimdall’s timeout logic) with near-zero overhead defaults.
- Return `AppLocator`/`WindowResolver` results as lightweight value types (pid, bundle id, title, frame, layer) to replace Heimdall’s CGWindowList parsing.
- Offer opt-in observability hooks (closures) for timing/events so Heimdall can forward to its logger without new dependencies.

## Duplication/cleanup backlog in Heimdall
- Replace direct `AXUIElementCreateApplication`/attribute calls in ApplicationService, UIAutomationService, DialogService, WindowManagementService, MenuService helpers, Scroll/Type/Click services (see current `rg AXUIElement` hits). Route through new AXorcist facades.
- Remove remaining CGEvent accessors (only InputDriver should synthesize events) and retire the `CGWindowListCreateImage` fallback in PermissionCommand to silence the deprecation.
- Delete the resurrected timeout helpers (`Element+Timeout.swift`) once AXorcist exposes shared timeout policy.
- Keep menu/dock/dialog heuristics in Heimdall but make them depend only on AXorcist primitives.

## Test plan
- **AXorcist:** add unit tests for AppLocator/window resolver, timeout helpers, and InputDriver move/pressHold error cases (mirroring Heimdall coverage).
- **Heimdall:** keep CLI + automation tests as integration guard; backfill contract tests around menu/dock/dialog heuristics once they are peeled off raw AX APIs.

## Immediate next steps (suggested order)
1) Gate CG fallback: on macOS 15+ run ScreenCaptureKit only (unless an explicit env enables CG); on 13/14 keep auto fallback. Mark CG helpers `@available(..., obsoleted: 15)` and add an env switch to dogfood SC-only. **(done: env/flag honored, CG helper annotated)**
2) Finish AX facade adoption: scrub remaining direct `AXUIElement` uses in Heimdall services; rely on `AXApp`/`AXWindowHandle`/Element helpers. **(in progress)**
3) Move timeout helpers into AXorcist (`withAXTimeout` via `AXTimeoutPolicy`) and delete Heimdall’s legacy timeout extension. **(done)**
4) Tests: add AXorcist unit tests for AppLocator, AXWindowResolver, timeout policy, and InputDriver edge cases; keep Heimdall integration tests as guardrails. **(todo)**
5) Observability: add lightweight timing/engine hook in AXorcist so Heimdall can log engine choice and duration without extra deps; then tighten lint (warning → error) once migration completes. **(done: fallback runner observer + logging)** — tighten lint after AX scrub.

Notes: keep AXorcist hot paths allocation-free; avoid adding async layers unless the underlying API blocks. Use `@testable import AXorcist` for the new unit tests and mirror any helper edits into `agent-scripts` if touched.
