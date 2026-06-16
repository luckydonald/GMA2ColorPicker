---
name: "gma2-plugin-dev"
description: "GrandMA2 LUA plugin development reference. Use this skill whenever the user is writing, editing, debugging, or installing a GrandMA2 LUA plugin — including creating .lua files, XML descriptor files, using the gma.* Lua API, working with sequences/cues/presets/executors, or asking anything about MAtricks, Blind Edit mode, or console commands from Lua. Invoke for any task involving plugin files for the GrandMA2 lighting console, even if the user just says \"write me a plugin that does X\" or \"why isn't my plugin working.\""
---

# GrandMA2 LUA Plugin Development

Plugins let you automate GrandMA2 console operations from Lua code. Each plugin is two paired files: a `.lua` script and an `.xml` descriptor.

## File Structure

### XML Descriptor (required)
```xml
<?xml version="1.0" encoding="utf-8"?>
<MA xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
    xmlns="http://schemas.malighting.de/grandma2/xml/MA"
    xsi:schemaLocation="http://schemas.malighting.de/grandma2/xml/MA
    http://schemas.malighting.de/grandma2/xml/3.0.187/MA.xsd"
    major_vers="3" minor_vers="0" stream_vers="187">
  <Info datetime="2024-10-16T12:00:00" showfile="lua" />
  <Plugin index="1" execute_on_load="0" luafile="MyPlugin.lua" name="My Plugin"/>
</MA>
```

Key attributes: `index` (unique slot 1–1000), `execute_on_load` (0=manual, 1=auto on load — avoid unless intentional), `luafile` (exact filename match), `name` (display name in pool).

### Lua File Structure (canonical template)
```lua
-- MADE BY [NAME] - [YEAR]
-- [Plugin Name] Plugin
gma.feedback("[Plugin Name] Plugin Loaded")

-- Config variables
local seqStart = 300
local execPage  = 100

-- Shortcuts (alias at top for readability & performance)
local cmd       = gma.cmd
local fb        = gma.feedback
local text      = gma.textinput
local getHandle = gma.show.getobj.handle

local function sleep(s) gma.sleep(s) end
local function clear()  cmd('ClearAll')  end

-- Setup: collect & validate user input; return false to abort
local function setup()
  -- gma.textinput returns nil if user cancels
  local grp = tonumber(text('Group number?', '1'))
  if not grp then fb('Cancelled.'); return false end
  return true
end

-- Main work, always inside BlindEdit
local function create()
  cmd('BlindEdit On')
  -- ... build sequences, presets, cues ...
  cmd('BlindEdit Off')
end

local function resetValues()
  seqStart = 300  -- restore defaults for next run
end

local function cleanup()
  -- called when plugin is unloaded; stop any progress bars here
end

local function PluginName_Start()
  if not setup() then clear(); resetValues(); return end
  fb('[Plugin Name] started')
  create()
  clear()
  resetValues()
  fb('[Plugin Name] done')
end

return PluginName_Start, cleanup
```

---

## Core API Quick Reference

### Execution & Output
| Function | Description |
|---|---|
| `gma.cmd(str)` | Send any console command |
| `gma.feedback(str)` | Print to command-line feedback area |
| `gma.echo(str)` | Print to System Monitor |
| `gma.sleep(seconds)` | Pause script (supports decimals: `0.05`) |
| `gma.textinput(title, default)` | Dialog input; returns string or nil if cancelled |

### Show Data
| Function | Description |
|---|---|
| `gma.show.getvar('PLUGINPATH')` | Path to plugin directory |
| `gma.show.getvar('PATH')` | Showfile path |
| `gma.show.getvar('VERSION')` | GMA2 software version |
| `gma.show.getobj.handle(name)` | Get handle for a show object |
| `gma.show.getobj.class(handle)` | Get class of object |
| `gma.show.getobj.name(handle)` | Get name of object |
| `gma.show.getobj.amount(handle)` | Get child count |
| `gma.show.getobj.child(handle, idx)` | Get child handle (first child = 0) |
| `gma.show.getvar(name)` / `gma.show.setvar(name, val)` | Show variables |
| `gma.user.getvar(name)` / `gma.user.setvar(name, val)` | User variables |

### Progress Bars
```lua
local h = gma.gui.progress.start("Working...")
gma.gui.progress.setrange(h, 1, total)
gma.gui.progress.settext(h, "Step "..i)
gma.gui.progress.set(h, i)
gma.gui.progress.stop(h); h = nil
```
Progress bars have no close button — always call `.stop()`, including in cleanup.

---

## Key Console Commands (via gma.cmd)

### Presets
```lua
cmd("Group 1 At Gel 1.2")               -- select color from gel library
cmd("Store Preset 4.1")                  -- store color preset (type 4)
cmd("Label Preset 4.1 \"A Red\"")
cmd("Delete Preset 1 Thru 11 /nc")      -- /nc = no confirm
-- Selective store with options:
cmd('Store Preset 0.'..n..' /s /o /so=Prog /use=Active /v=false /vt=true /ef=false')
```

Preset types: `0`=All, `1`=Dimmer, `2`=Position, `3`=Gobo, `4`=Color, `5`=Beam, `6`=Focus, `7`=Control, `8`=Shapers, `9`=Video

### Sequences & Cues
```lua
cmd("Store Sequence 300 /o")             -- /o = overwrite
cmd("Label Sequence 300 \"MySeq\"")
cmd("Delete Sequence 300 Thru 306 /nc")
cmd("Store Cue 1 Sequence 300")
cmd("Label Sequence 300 Cue 1 \"Red\"")
-- Cue trigger (auto-fire after delay):
cmd("Assign Sequence 300 Cue 2 /trig=time /trigtime=0.1 /fade=0.05 /mode=release")
```

### Executors
```lua
cmd("Assign Sequence 300 At Executor 100.101")
cmd("Assign Sequence 300 /track=off")   -- each cue self-contained
cmd("Assign Exec 100.101 /restart=next /priority=htp /offtime=0.2")
cmd("Appearance Sequence 300 /b=100 /r=50")  -- blue bg, red text
```

### MAtricks (timing/selection patterns)
```lua
cmd("Group 1")
cmd("MAtricksWings 2")       -- symmetrical (center-out/in); 0 = off
cmd("MAtricksInterleave 4")  -- split into N interleaved blocks
cmd("Next")                  -- advance to next interleave block
cmd("ShuffleSelection")      -- randomize fixture order
-- Delay spread:
cmd("Delay 0 Thru 0.5")      -- left-to-right
cmd("Delay 0.5 Thru 0")      -- right-to-left
cmd("Delay 0.5 Thru 0 Thru 0.5")  -- center-out (wings)
```

### Other Useful Commands
```lua
cmd("BlindEdit On")
cmd("BlindEdit Off")
cmd("ClearAll")
cmd("SelectDrive 1")          -- internal drive (needed before file ops)
cmd("PresetType \"DIMMER\"")  -- restrict programmer to one type
cmd("Go Macro MYNAME")
```

---

## Critical Patterns

### Blind Edit — non-negotiable for creation work
Any operation that creates/modifies sequences, cues, or presets **must** be wrapped in BlindEdit so live output is unaffected. If the plugin crashes mid-run, the operator must manually run `BlindEdit Off`.

### Clear the programmer after every store
Values left in the programmer bleed into subsequent stores and produce incorrect results. Call `cmd('ClearAll')` after each group of store operations.

### Reset state between runs
Lua variables declared outside functions persist for the session lifetime. Reset them at the end of every run so the second invocation starts clean.

### Sleep for command processing
The console's command parser can be overwhelmed. Add `sleep(0.05)` after complex commands (delays, MAtricks setup) but not after simple label/delete commands.

### File operations
```lua
cmd('SelectDrive 1')  -- always set drive first
local dir = gma.show.getvar('PATH')..'/importexport/'
-- write, read, then ALWAYS delete temp files
os.remove(dir..'tempfile.xml')
```

### User input handling
`gma.textinput` returns `nil` when the user cancels. Always guard:
```lua
local val = tonumber(text('Enter number', '1'))
if not val then fb('Cancelled'); return false end
```

---

## Installation

Two files must exist together in the plugin directory:

| Platform | Path |
|---|---|
| Console | `/grandMA2/gma2_V_X.X.X/plugins/` |
| Windows onPC | `C:\ProgramData\MA Lighting Technologies\grandma\gma2_V_X.X.X\plugins\` |
| Mac onPC | `~/MALightingTechnology/gma2/gma2_V_X.X.X/plugins/` |

System variable `PLUGINPATH` always gives the correct path from within Lua.

**Import command** (run on console command line):
```
Import "MyPlugin.xml" At Plugin 1
```

**Verify**: Open Plugin Pool (`[View]` → `[Plugins]`). Plugin should appear with its XML `name`.

**Re-import after editing** the `.lua` file: run the same import command again to reload.

**Delete**: `Delete Plugin 1` (does not remove presets/sequences the plugin created).

**In-console editor**: Press `[Edit]` + tap empty pool slot → tap _Import_ to load XML → optionally edit Lua inline → _Save_.

---

## Common Pitfalls

- `luafile` attribute in XML must **exactly** match the `.lua` filename (case-sensitive)
- `execute_on_load="1"` runs immediately on showfile load — can modify show data before the operator expects it
- `gma.gui.confirm()` crashes console on v3.1.25+ (removed in that version)
- Delay values with many decimals may become scientific notation — truncate: `num - (num % 0.001)`
- Not calling `BlindEdit Off` after a crash leaves the console in blind mode

---

## Detailed References

For complete API docs and advanced patterns, read:
- `references/api-full.md` — all gma.* module functions with parameters and return types
- `references/patterns-advanced.md` — MAtricks workflows, getGroup(), programmatic plugin creation, complex delay arrays
