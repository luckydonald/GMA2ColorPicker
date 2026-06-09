# GrandMA2 Color Picker Plan

## Summary
Build `color-picker.lua` as a self-contained GrandMA2 Lua plugin with two public globals: `setup_picker()` to generate/update the show assets, and `go_picker(mode, color_or_preset, fixture)` for layout button clicks. Runtime fixture colors will use color pool slots `201+`, with two slots per fixture: foreground then background. Active selections will persist in MA2 show variables.

## Key Changes
- Implement a small MA2 adapter around `gma.cmd`, `gma.feedback`, object lookup/labels, and show variables, so core picker logic is testable outside MA2.
- Scan source pools during setup:
  - Groups `101-199` become fixture rows.
  - Colors `001-099` become selectable color columns.
  - Bitmaps `030-074` are indexed by normalized `.png` names.
- Normalize names to lowercase snake case; support canonical modes `"color"`, `"preset"`, `"store"` plus the example alias `"farbe"` for color mode.
- Generate the `Cooler Picker` layout:
  - First row is internal `All`, avoiding direct use of the reserved keyword in generated identifiers.
  - Fixture rows show FG color cells, BG half-color cells, and utility buttons.
  - Color buttons call `EXEC LUA go_picker("color", "<color>", "<fixture>")`.
  - BG toggle controls whether the next color click sets FG or BG.
- Prepare runtime color slots:
  - Fixture 1 uses `Color 201` FG and `Color 202` BG, fixture 2 uses `203/204`, and so on.
  - On setup, recreate labels as `<fixture> FG Color` and `<fixture> BG Color`.
  - If persisted state exists, copy the selected template colors into those runtime slots; otherwise leave selection index `0` and use `black.png`/inactive graphics.
- Implement click handling:
  - Per-fixture color click updates FG or BG depending on persisted BG mode.
  - `All` applies the clicked color to every discovered fixture for the active FG/BG mode.
  - Layout graphics are updated by switching old selected cells back to frame/half/inactive images and new cells to full/half/active images.
- Implement Ponies v1:
  - Pony buttons apply stored full per-fixture FG/BG selection pairs from show variables.
  - `store` mode is intentionally deferred: the generated save UI logs a clear “store not implemented in v1” feedback message.
- Effects setup:
  - Copy template effects `001-099` per fixture and label them `<fixture> <effect> Color Effect`.
  - Issue best-effort documented MA2 command strings for group assignment and FG/BG color references.
  - Log each effect command path clearly so unsupported MA2 syntax is diagnosable on-console.

## Public Interface
- `setup_picker()`
  - Idempotently scans pools, creates/updates runtime colors, effects, layout elements, commands, images, and state defaults.
- `go_picker(mode, color_or_preset, fixture)`
  - `mode`: `"color"`, `"farbe"`, `"preset"`, or `"store"`.
  - `color_or_preset`: normalized color key or pony key.
  - `fixture`: fixture row name, fixture index, or `"All"`.
- Show variables:
  - Store active FG/BG indices per fixture.
  - Store global BG-selection mode.
  - Store pony preset payloads as serialized selection pairs.

## Test Plan
- Add lightweight LuaJIT tests or a local Lua harness with a fake `gma` adapter.
- Cover name normalization, pool scanning, slot allocation from `201+`, state serialization, `All` behavior, FG/BG toggle behavior, missing bitmap fallback, and generated command strings.
- Run local LuaJIT syntax/tests where possible.
- Manual MA2 acceptance:
  - Run `setup_picker()`.
  - Verify layout `Cooler Picker` exists and rows/columns match pools.
  - Click one fixture color, then `All`, then BG toggle plus color.
  - Verify runtime color pool slots and layout graphics update correctly.
  - Verify deferred store mode logs the expected message.

## Assumptions
- Runtime colors start at `201` to avoid conflict with template colors `001-099`.
- Empty/unlabeled group and color slots are ignored.
- Missing bitmap assets fall back to `black.png` and emit feedback rather than failing setup.
- Effect property editing is best-effort because exact MA2 effect-edit command compatibility may vary by show/software version.
