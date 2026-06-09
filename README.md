# GMA2 Color Picker

GrandMA2 Lua plugin for generating a show-file color picker layout.

The plugin scans fixture groups, source colors, and bitmap assets from the show, builds the `Cooler Picker` layout, and exposes click handlers for foreground/background color selection.

## Public Lua API

Load `color-picker.lua` as a GrandMA2 Lua plugin. It registers these globals:

```lua
setup_picker()
go_picker(mode, color_or_preset, fixture)
```

Expected layout button calls look like:

```lua
EXEC LUA go_picker("color", "red", "front_wash")
EXEC LUA go_picker("farbe", "rot", 2)
EXEC LUA go_picker("color", "deep_blue", "All")
EXEC LUA go_picker("bg", "toggle", "All")
EXEC LUA go_picker("preset", "twilight", "All")
```

`farbe` is accepted as an alias for `color`. `All` is treated as an internal picker target and is not used as a generated MA object keyword.

## Setup Inputs

`setup_picker()` scans:

- `Group 101-199` for fixture rows.
- `Color 001-099` for source color columns.
- `Bitmap 030-074` for picker graphics.
- `Effect 001-099` for template effects.

Bitmap labels should include:

- `black.png`
- `<color>_full.png`
- `<color>_frame.png`
- `<color>_half.png`
- `set_bg.png`
- `set_bg_inactive.png`
- `gui_save_inactive.png`
- Pony preset images such as `twilight.png`

Color and bitmap names are normalized to lowercase snake case, so `Deep Blue` matches `deep_blue_full.png`.

## Runtime Pools

Runtime fixture colors start at `Color 201`.

- Fixture row 1 uses `Color 201` for FG and `Color 202` for BG.
- Fixture row 2 uses `Color 203` for FG and `Color 204` for BG.
- Labels are written as `<fixture> FG Color` and `<fixture> BG Color`.

Template effects are copied from `Effect 001-099` to `Effect 101+` once per fixture row and labeled as `<fixture> <effect> Color Effect`. The effect color/group assignment commands are best-effort GrandMA2 commands and are logged through normal command execution for console diagnosis.

## State

The picker persists state in MA2 show variables:

- `CP_BG_MODE`
- `CP_FG_<fixture_index>`
- `CP_BG_<fixture_index>`
- `CP_PONY_<pony_key>`

Pony payloads use `fg:bg` pairs separated by commas, for example:

```text
1:2,2:1,0:0
```

This applies fixture 1 as FG color index 1/BG color index 2, fixture 2 as FG index 2/BG index 1, and leaves fixture 3 unassigned.

## Current v1 Limits

- `go_picker("store", ...)` intentionally does not write pony presets yet. It emits a clear feedback message.
- Missing bitmap assets fall back to `black.png` when available.
- Layout and effect property commands may need adjustment for a specific GrandMA2 software/show version; the core scanning, state, and slot allocation logic is isolated and tested.

## Local Tests

The repository includes a LuaJIT test harness with a fake `gma` table:

```bash
luajit tests/color_picker_spec.lua
```
