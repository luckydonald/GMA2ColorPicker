> ## Documentation Index
> Fetch the complete documentation index at: https://mintlify.com/HugoOtth/MA2plugins/llms.txt
> Use this file to discover all available pages before exploring further.

# MAtricks

> Using GrandMA2 MAtricks for timing patterns in MA2 Plugins

## Overview

MAtricks (MA Tricks) is GrandMA2's powerful selection and timing manipulation system. The MA2 Plugins use MAtricks commands to create sophisticated timing patterns for pulses, waves, and delay effects.

## MAtricks Commands

### MAtricksWings

Creates symmetrical patterns from the center or edges of a selection.

<ParamField path="wingValue" type="number" required>
  Wing mode: `0` = no wings, `2` = symmetrical wings
</ParamField>

```lua theme={null}
-- Select group and apply wings
cmd('Group '..grp)
cmd('MAtricksWings '..wing)
```

**Usage in PulseGenerator:**

```lua theme={null}
local function PG_create()
  cmd('BlindEdit On')

  cmd('Group '..PG_grp)
  cmd('MAtricksWings '..PG_wing)

  -- Rest of pulse creation
end
```

**Usage in PulseWaveGen:**

```lua theme={null}
-- Determine wing value based on direction
local function PWG_getWing(direction)
  if direction == "in" or direction == "out" then
    return 2  -- Use wings for center-based effects
  else
    return 0  -- No wings for left/right
  end
end

local wing = PWG_getWing("in")
cmd("Group " .. grp)
if wing > 0 then
  cmd("MAtricksWings " .. wing)
end
```

<Info>
  Wings value of 2 creates a symmetrical pattern where fixtures are selected from the center outward or edges inward, perfect for "in" and "out" directional effects.
</Info>

### MAtricksInterleave

Divides the selection into interleaved blocks for pulse effects.

<ParamField path="amount" type="number" required>
  Number of interleaved blocks to create
</ParamField>

```lua theme={null}
cmd('Group '..PG_grp)
cmd('MAtricksWings '..PG_wing)
cmd('MAtricksInterleave '..PG_amount)
```

**Complete Example from PulseGenerator:**

```lua theme={null}
-- Setup
PG_grp = 1      -- Group 1
PG_amount = 4   -- 4 interleaved blocks
PG_wing = 0     -- No wings

-- Apply MAtricks
cmd('Group '..PG_grp)
cmd('MAtricksWings '..PG_wing)
cmd('MAtricksInterleave '..PG_amount)

-- Store cue pairs
while PG_cue <= PG_amount * 2 do
  cmd('Next')  -- Select next interleave block
  cmd('At 100')
  cmd('Store Sequence '..PG_seq..' Cue '..PG_cue)

  cmd('At 0')
  cmd('Store Sequence '..PG_seq..' Cue '..(PG_cue + 1))

  PG_cue = PG_cue + 2
end
```

<Note>
  With `MAtricksInterleave 4`, the `Next` command cycles through 4 different fixture blocks. This creates 4 pulse pairs (8 cues total) for a 4-way interleaved effect.
</Note>

### ShuffleSelection

Randomizes the order of the currently selected fixtures.

```lua theme={null}
-- Random pulse order
cmd('Group '..PG_grp)
if(PG_rnd == 'true') then
  cmd('ShuffleSelection')
end
cmd('MAtricksInterleave '..PG_amount)
```

**Random Delay Pattern Example:**

```lua theme={null}
-- From Color Sweep Update plugin
gma.cmd('ClearAll')

for i, group in ipairs(rows) do
  gma.cmd('Group '..group)
end

gma.cmd('ShuffleSelection')  -- Randomize all fixtures

for i, time in ipairs(timeList) do
  gma.cmd('PresetType '..pTypes_str..' At Delay 0 Thru '..time)
  gma.cmd('Store Preset 0.'..presetCurrent..storeOptions)
  gma.cmd('Label Preset 0.'..presetCurrent..' "'..timeList[i]..'s RND"')
  presetCurrent = presetCurrent + 1
end
```

<Tip>
  Combine `ShuffleSelection` with delay spreads to create organic, random-feeling chase effects.
</Tip>

## Delay Patterns with MAtricks

### Linear Delay Spread

Create linear timing progressions across selections.

```lua theme={null}
-- Left to right delay
cmd('Group '..grp)
cmd('At 100')
cmd('Delay 0 Thru '..delayTime)
cmd('Store Sequence '..seq..' Cue '..cueNum)

-- Right to left delay
cmd('Group '..grp)
cmd('At 100')
cmd('Delay '..delayTime..' Thru 0')
cmd('Store Sequence '..seq..' Cue '..cueNum)
```

### Symmetrical Delay Spread

Create center-out or outside-in timing patterns.

```lua theme={null}
-- Center out (wings mode)
local halfTime = delayTime / 2
cmd('Group '..grp)
cmd('At 100')
cmd('Delay '..halfTime..' Thru 0 Thru '..halfTime)
cmd('Store Sequence '..seq..' Cue '..cueNum)

-- Outside in (wings mode)
cmd('Group '..grp)
cmd('At 100')
cmd('Delay 0 Thru '..halfTime..' Thru 0')
cmd('Store Sequence '..seq..' Cue '..cueNum)
```

**From Color Sweep Update:**

```lua theme={null}
-- Horizontal patterns with optional wings multiplier
local chaserWings_mult = 1
if chaserWings then chaserWings_mult = 0.5 end

for loop = 1, 4 do
  for i = 1, #timeList do
    for group = 1, #rows do
      gma.cmd('Group '..rows[group])

      if loop == 1 then
        -- Left to right
        gma.cmd('PresetType '..pTypes_str..' At Delay 0 Thru '..timeList[i])
      elseif loop == 2 then
        -- Right to left
        gma.cmd('PresetType '..pTypes_str..' At Delay '..(timeList[i] * chaserWings_mult)..' Thru 0')
      elseif loop == 3 then
        -- Center out
        gma.cmd('PresetType '..pTypes_str..' At Delay '..(timeList[i] * chaserWings_mult)..' Thru 0 Thru '..(timeList[i] * chaserWings_mult))
      elseif loop == 4 then
        -- Outside in
        gma.cmd('PresetType '..pTypes_str..' At Delay 0 Thru '..(timeList[i] * chaserWings_mult)..' Thru 0')
      end
    end

    gma.cmd('Store Preset 0.'..presetCurrent..storeOptions)
    presetCurrent = presetCurrent + 1
  end
end
```

## Advanced Patterns

### Multi-Group Wave Effects

**PulseWaveGen Single Stack Mode:**

```lua theme={null}
local function PWG_createSingleStack()
  cmd("BlindEdit On")

  local wing = PWG_getWing(PWG_dir)
  local delayStr = PWG_getDelayString(PWG_dir, PWG_delay)

  PWG_clear()

  -- Build Full cue with all groups
  for i, grp in ipairs(PWG_groups) do
    cmd("Group " .. grp)
    if wing > 0 then
      cmd("MAtricksWings " .. wing)
    end
    cmd("PresetType \"DIMMER\"")
    cmd("At 100")
    PWG_sleep(0.05)
    cmd("Delay " .. delayStr)
    PWG_sleep(0.05)
  end

  cmd("Store Sequence " .. PWG_seq .. " Cue 1")

  -- Build Off cue with same pattern
  PWG_clear()

  for i, grp in ipairs(PWG_groups) do
    cmd("Group " .. grp)
    if wing > 0 then
      cmd("MAtricksWings " .. wing)
    end
    cmd("At 0")
    PWG_sleep(0.05)
    cmd("Delay " .. delayStr)
    PWG_sleep(0.05)
  end

  cmd("Store Sequence " .. PWG_seq .. " Cue 2")
end
```

<Warning>
  When combining multiple groups with delays in a single cue, apply the delay command after each group selection to ensure proper timing stacking.
</Warning>

### Vertical Delay Arrays

**From Color Sweep Update:**

```lua theme={null}
-- Calculate proportional delays for rows
local divisions = {}
if (#groups > 1) then
  local divCt = #groups - 1
  local interval = 1 / divCt
  local proportion = 0

  for grp = 1, #groups do
    divisions[grp] = proportion
    proportion = proportion + interval
  end
end

-- Apply delays to each row
for time = 1, #timeList do
  for grp = 1, #groups do
    cmd('Group '..rows[grp])

    local delayTime = timeList[time] * divisions[grp]
    cmd('PresetType 4 At Delay '..trunc(delayTime, 0.001))
  end

  cmd('Store Preset 0.'..presetCurrent..' /s /o')
  presetCurrent = presetCurrent + 1
end
```

## Best Practices

<Tip>
  **Order of Operations**: Always apply MAtricks commands in this order:

  1. Select group(s)
  2. Apply wings (if needed)
  3. Apply interleave/shuffle (if needed)
  4. Set values (At, Delay, etc.)
  5. Store
</Tip>

<Note>
  **PresetType Filtering**: When applying delays to specific preset types, specify the type before the At/Delay command:

  ```lua theme={null}
  cmd('PresetType "DIMMER"')
  cmd('At 100')
  cmd('Delay 0 Thru 0.5')
  ```
</Note>

<Warning>
  **Delay Precision**: Use the `trunc()` helper to avoid scientific notation in delay values:

  ```lua theme={null}
  -- Bad: 0.123456789 might display as 1.23e-1
  cmd('At Delay '..delayValue)

  -- Good: Truncate to 3 decimal places
  cmd('At Delay '..trunc(delayValue, 0.001))
  ```
</Warning>

## Common MAtricks Workflows

### Pulse Effect Workflow

<Steps>
  <Step title="Select and configure MAtricks">
    ```lua theme={null}
    cmd('Group '..grp)
    cmd('MAtricksWings '..wings)
    if random then cmd('ShuffleSelection') end
    cmd('MAtricksInterleave '..amount)
    ```
  </Step>

  <Step title="Create ON cue">
    ```lua theme={null}
    cmd('Next')  -- Select first interleave block
    cmd('At 100')
    cmd('Store Sequence '..seq..' Cue '..cueNum)
    ```
  </Step>

  <Step title="Create OFF cue with auto-release">
    ```lua theme={null}
    cmd('At 0')
    cmd('Store Sequence '..seq..' Cue '..(cueNum + 1))
    cmd('Assign Sequence '..seq..' Cue '..(cueNum + 1)..' /trig=time /trigtime=0.1 /mode=release')
    ```
  </Step>

  <Step title="Repeat for remaining interleave blocks">
    Loop through steps 2-3 for each interleave block.
  </Step>
</Steps>

### Wave Effect Workflow

<Steps>
  <Step title="Determine direction parameters">
    ```lua theme={null}
    local wing = PWG_getWing(direction)  -- 0 or 2
    local delayStr = PWG_getDelayString(direction, delayTime)
    ```
  </Step>

  <Step title="Apply to group">
    ```lua theme={null}
    cmd('Group '..grp)
    if wing > 0 then
      cmd('MAtricksWings '..wing)
    end
    ```
  </Step>

  <Step title="Apply values with delay">
    ```lua theme={null}
    cmd('At 100')
    cmd('Delay '..delayStr)
    cmd('Store Sequence '..seq..' Cue '..cueNum)
    ```
  </Step>
</Steps>
