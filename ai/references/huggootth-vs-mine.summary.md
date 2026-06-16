# HugoOtth ColorPickerUpdate — Summary & Comparison

Source: `ai/references/https/github.com/HugoOtth/MA2plugins/blob/.../Color Picker Update/ColorPickerUpdate.lua`

---

## What it does

A one-shot **rebuild tool**. Run it once and it tears down and recreates a fixed set of presets, sequences, cues, and executor assignments. After that, operators trigger colors by pressing executor buttons on the MA2 console.

**Data model (all hard-coded):**
- 7 groups: letters A–G, sourced from MA2 `Group 1–7`
- 11 colors: fixed swatch names (`White`, `Red`, `Orange`, …) mapped to specific GMA2 Gel indices (e.g. `Gel 1.2` for Red)
- Preset pool: one preset per group×color combination, spaced 16 slots per group
- Sequences: one per group (starting at 300), one cue per color per sequence
- Executors: sequences assigned to page 100, faders 101–107

**Workflow:**
1. Enter BlindEdit
2. Delete old presets (by number range)
3. Delete old sequences (by number range)
4. Create presets: for each group, fire `Group N At Gel 1.X`, store to `Preset 4.Y`, label it
5. Create sequences and cues: for each group, recall each preset, store as a cue in that group's sequence
6. Assign sequences to executors
7. Exit BlindEdit
8. Run validation macros (ALLWHITE, ALLRED, etc.)

---

## Differences from this project's `color-picker.lua`

| Dimension | HugoOtth | This project |
|---|---|---|
| **UI paradigm** | Executor buttons on console | Visual grid in a Layout pool |
| **Color source** | Hard-coded Gel library indices | Scans the Color pool (1–99) by label at runtime |
| **Fixture source** | Hard-coded groups A–G (1–7) | Scans Group pool (101–199) by label at runtime |
| **Configurability** | Top-of-file magic numbers | `CONFIG` table with named fields |
| **State** | Stateless — rebuild everything each run | Per-fixture FG+BG state stored in show variables (`CP_*`) |
| **Color layers** | Single color per group | Separate FG and BG layers per fixture |
| **Visual feedback** | None | Bitmap images swap per-cell (frame/full/half) |
| **Effects** | Not supported | Copies effect templates and wires them to per-fixture runtime colors |
| **Runtime colors** | Not used | Copies source colors into dedicated runtime Color slots per fixture |
| **Entry points** | One function: rebuild everything | `setup_picker()` (build) + `go_picker(mode, color, fixture)` (runtime) |
| **BlindEdit** | Explicit `BlindEdit On/Off` wrapping the rebuild | Not used |
| **Error handling** | None | `pcall` around all `gma.*` calls |
| **Testability** | Not testable outside MA2 | Adapter injection + `ColorPicker._test` for unit testing |
| **Verbose logging** | None | Toggle via `set_verbose()`, prefixed `[ColorPicker:V]` output |
| **Pony presets** | Not supported | Named color-combination snapshots stored and recalled via variables |

### Core architectural difference

HugoOtth's approach is **data-at-rest**: it writes a fixed color matrix into MA2's pool objects (presets, sequences, cues) once, and those objects persist in the show file. Changing colors means re-running the plugin.

This project's approach is **data-in-motion**: source colors live in the Color pool; runtime slots are written dynamically on each `go_picker` call. The layout is rebuilt by `setup_picker`, but color selection is a live, interactive operation that updates per-fixture runtime colors and layout graphics cell-by-cell without touching the source color or preset pools.
