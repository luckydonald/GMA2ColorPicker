# GrandMA2 Plugin — Advanced Patterns

## getGroup() — Reading Fixture Members from a Group

The GMA2 API has no direct call to list fixtures in a group. The workaround: export the group to XML, parse the file, then delete it.

```lua
function getGroup(grpNum)
  cmd('SelectDrive 1')
  local dir = gma.show.getvar('PATH')..'/importexport/'
  local fname = 'tempfile_getgroup.xml'
  local fpath = dir..fname

  cmd('Export Group '..grpNum..' "'..fname..'"')

  local lines = {}
  for line in io.lines(fpath) do lines[#lines+1] = line end
  os.remove(fpath)  -- always clean up

  local groupList = {}
  for _, line in ipairs(lines) do
    if line:find('Subfixture ') then
      local s, e = line:find('"%d+"')
      local id = line:sub(s+1, e-1)
      local fixture
      if line:find('fix_id') then
        fixture = 'Fixture '..id
      elseif line:find('cha_id') then
        fixture = 'Channel '..id
      end
      local s2, e2 = line:find('"%d+"', e+1)
      if s2 and line:find('sub_index') then
        fixture = fixture..'.'..line:sub(s2+1, e2-1)
      end
      groupList[#groupList+1] = fixture
    end
  end
  return groupList
end
```

---

## Programmatic Plugin Creation

A plugin can create other plugins at runtime (useful for installer plugins).

```lua
function createPlugin(num, name, script, executeOnLoad)
  cmd('SelectDrive 1')

  local dir = gma.show.getvar('PLUGINPATH')..'/'
  local tmpName = 'tempfile_createplugin'
  local xmlPath = dir..tmpName..'.xml'
  local luaPath = dir..tmpName..'.lua'
  local eol = executeOnLoad and 1 or 0

  local xml = [[<?xml version="1.0" encoding="utf-8"?>
<MA xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
    xmlns="http://schemas.malighting.de/grandma2/xml/MA"
    xsi:schemaLocation="http://schemas.malighting.de/grandma2/xml/MA
    http://schemas.malighting.de/grandma2/xml/3.2.2/MA.xsd"
    major_vers="3" minor_vers="2" stream_vers="2">
  <Info datetime="2016-09-26T20:40:54" showfile="dummyfile" />
  <Plugin index="1" execute_on_load="]]..eol..[["
          name="]]..name..[["
          luafile="]]..tmpName..[[.lua" />
</MA>]]

  local f = assert(io.open(xmlPath, 'w'))
  f:write(xml); f:close()

  f = assert(io.open(luaPath, 'w'))
  f:write(script); f:close()

  cmd('Import "'..tmpName..'.xml" Plugin '..tostring(num))

  os.remove(xmlPath)
  os.remove(luaPath)
end
```

---

## MAtricks Workflows

### Pulse Effect (Interleave)

Creates N interleaved blocks. Each "block" is every Nth fixture. Cycling through with `Next` gives the pulse pattern.

```lua
cmd('Group '..grp)
if random then cmd('ShuffleSelection') end
cmd('MAtricksWings '..wings)      -- 0=none, 2=symmetrical
cmd('MAtricksInterleave '..amount)

local cue = 1
while cue <= amount * 2 do
  cmd('Next')       -- advance to next block
  cmd('At 100')
  cmd('Store Sequence '..seq..' Cue '..cue)
  cmd('Label Sequence '..seq..' Cue '..cue..' "ON"')

  cmd('At 0')
  cmd('Store Sequence '..seq..' Cue '..(cue+1))
  cmd('Label Sequence '..seq..' Cue '..(cue+1)..' "OFF"')
  cmd('Assign Sequence '..seq..' Cue '..(cue+1)..
      ' /trig=time /trigtime='..trigTime..' /fade='..fade..' /mode=release')

  cue = cue + 2
end
```

### Wave Effect (Delay Spread)

Direction → delay string and wing value:

```lua
local function getDelayString(dir, val)
  if dir == 'left' or dir == 'out' then return val..' Thru 0'
  else return '0 Thru '..val end
end

local function getWing(dir)
  return (dir == 'in' or dir == 'out') and 2 or 0
end

-- Apply to a group:
local delayStr = getDelayString(direction, delayVal)
local wing = getWing(direction)

cmd('Group '..grp)
if wing > 0 then cmd('MAtricksWings '..wing) end
cmd('PresetType "DIMMER"')
cmd('At 100')
sleep(0.05)
cmd('Delay '..delayStr)
sleep(0.05)
cmd('Store Sequence '..seq..' Cue '..cueNum)
```

### Random Delay (Shuffle)

```lua
cmd('ClearAll')
for _, grp in ipairs(groups) do cmd('Group '..grp) end
cmd('ShuffleSelection')

for _, t in ipairs(timeList) do
  cmd('PresetType 4 At Delay 0 Thru '..t)
  cmd('Store Preset 0.'..presetNum..' /s /o /so=Prog /use=Active /v=false /vt=true /ef=false')
  cmd('Label Preset 0.'..presetNum..' "'..t..'s RND"')
  presetNum = presetNum + 1
end
```

### Vertical Delay Array (Multiple Rows, Proportional)

```lua
-- Build proportional delay fractions for each row
local divisions = {}
if #rows > 1 then
  local interval = 1 / (#rows - 1)
  local prop = 0
  for i = 1, #rows do
    divisions[i] = prop
    prop = prop + interval
  end
else
  divisions[1] = 1
end

-- 4 directions: left, right, center-out, outside-in
local dirCmds = {
  function(t) return 'Delay 0 Thru '..t end,
  function(t) return 'Delay '..t..' Thru 0' end,
  function(t) return 'Delay '..(t*0.5)..' Thru 0 Thru '..(t*0.5) end,
  function(t) return 'Delay 0 Thru '..(t*0.5)..' Thru 0' end,
}
local dirNames = {'>>','<<','V. Out','V. In'}

for loop = 1, 4 do
  for _, t in ipairs(timeList) do
    for i, grp in ipairs(rows) do
      cmd('Group '..grp)
      local dt = trunc(t * divisions[i], 0.001)
      cmd('PresetType 4 At '..dirCmds[loop](t))
    end
    cmd('Store Preset 0.'..presetNum..' /s /o ...')
    cmd('Label Preset 0.'..presetNum..' "'..t..'s '..dirNames[loop]..'"')
    presetNum = presetNum + 1
  end
end
```

---

## trunc() — Prevent Scientific Notation in Delay Values

Delay values computed from division can become floats like `0.033333...` which Lua may serialize as `3.33e-2`, breaking the command.

```lua
function trunc(num, mod)
  return num - (num % mod)
end

-- Usage: always truncate before inserting into delay commands
cmd('At Delay '..trunc(delayValue, 0.001))
```

---

## Store Options Reference

```lua
local opts = ' /s /o /so=Prog /use=Active /v=false /vt=true /ef=false'
--   /s          selective (only changed attributes)
--   /o          overwrite existing
--   /so=Prog    store from programmer
--   /use=Active use active values
--   /v=false    suppress verbose output
--   /vt=true    per-preset-type values
--   /ef=false   exclude effects
```

---

## Executor Configuration Reference

```lua
cmd('Assign Sequence '..seq..' At Executor '..page..'.'..exec)
cmd('Assign Sequence '..seq..' /track=off')   -- cues independent
cmd('Assign Sequence '..seq..' /track=on')    -- cues track through
cmd('Assign Exec '..page..'.'..exec..' /restart=next /priority=htp /offtime=0.2')
cmd('Appearance Sequence '..seq..' /b=100 /r=50')  -- bg hue / text hue
```

Appearance hue values: `/b=0`=red, `/b=50`=orange, `/b=100`=blue, `/b=200`=green, `/b=300`=purple.

---

## User Input — Collecting Multiple Values

```lua
-- Collect a list until user submits empty input
local items = {}
while true do
  local val = gma.textinput('Item '..(#items+1)..' (empty to finish)', '')
  if val == nil or val == '' then break end
  items[#items+1] = val
end
if #items == 0 then gma.feedback('Nothing entered.'); return false end

-- Collect a number with default
local n = tonumber(gma.textinput('How many?', '4'))
if not n or n < 1 then n = 1 end

-- Boolean-as-string pattern
local rnd = gma.textinput('Random? (true/false)', 'false')
if rnd == 'true' then cmd('ShuffleSelection') end
```

---

## Progress Bar for Long Operations

Only show the bar when the work is substantial (more than ~5 items).

```lua
local handle = nil
if total > 5 then
  handle = gma.gui.progress.start('Building sequences')
  gma.gui.progress.setrange(handle, 1, total)
end

for i = 1, total do
  if handle then
    gma.gui.progress.set(handle, i)
    gma.gui.progress.settext(handle, 'Cue pair '..i..' of '..total)
  end
  -- do work
end

if handle then
  gma.gui.progress.stop(handle)
  handle = nil
end
```

Include progress cleanup in the plugin's cleanup function in case the plugin is force-stopped:

```lua
local function cleanup()
  if handle then gma.gui.progress.stop(handle); handle = nil end
end
return PluginName_Start, cleanup
```

---

## Version Detection

```lua
local ver = gma.show.getvar('VERSION')  -- e.g. "3.9.60"
if ver and ver:find('^3%.1%.2') then
  -- avoid gma.gui.confirm() on 3.1.25+
end
```
