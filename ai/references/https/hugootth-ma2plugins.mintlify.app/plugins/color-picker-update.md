> ## Documentation Index
> Fetch the complete documentation index at: https://mintlify.com/HugoOtth/MA2plugins/llms.txt
> Use this file to discover all available pages before exploring further.

# Color Picker Update

> Automatically generates color picker presets, sequences, and executors for fixture groups

## Overview

The Color Picker Update plugin automatically creates a complete color picker system for your fixture groups. It generates color presets for each group, creates sequences with color cues, and assigns them to executors for easy access.

## Configuration Variables

<ParamField path="groups" type="table" default="[&#x22;A&#x22;, &#x22;B&#x22;, &#x22;C&#x22;, &#x22;D&#x22;, &#x22;E&#x22;, &#x22;F&#x22;, &#x22;G&#x22;]">
  Array of group labels used for naming presets and sequences
</ParamField>

<ParamField path="grpStart" type="number" default="1">
  Starting group number in the show file
</ParamField>

<ParamField path="presetStart" type="number" default="1">
  Starting preset number for color presets
</ParamField>

<ParamField path="presetWidth" type="number" default="16">
  Number of preset slots allocated per group
</ParamField>

<ParamField path="execPage" type="number" default="100">
  Executor page number for color picker executors
</ParamField>

<ParamField path="execStart" type="number" default="101">
  Starting executor number on the specified page
</ParamField>

<ParamField path="seqStart" type="number" default="300">
  Starting sequence number for color picker sequences
</ParamField>

<ParamField path="colNb" type="number" default="11">
  Number of colors to include in the color picker
</ParamField>

<ParamField path="colSwatchBook" type="table" default="[&#x22;White&#x22;, &#x22;Red&#x22;, &#x22;Orange&#x22;, &#x22;Yellow&#x22;, &#x22;Green&#x22;, &#x22;Cyan&#x22;, &#x22;Lavender&#x22;, &#x22;Blue&#x22;, &#x22;Violet&#x22;, &#x22;Magenta&#x22;, &#x22;Pink&#x22;]">
  Names of colors used for labeling presets and cues
</ParamField>

<ParamField path="colSwatchIndex" type="table" default="[1, 2, 3, 4, 6, 8, 9, 10, 11, 12, 13]">
  Gel swatch indices corresponding to each color in the color book
</ParamField>

## What Gets Created

### Presets

For each group, creates color presets using gel swatches:

* Preset range: `presetStart` + (group \* `presetWidth`) through +`colNb`
* Each preset is labeled as "\[Group] \[Color]" (e.g., "A White", "A Red")

### Sequences

Creates one sequence per group:

* Sequence range: `seqStart` through `seqStart` + number of groups
* Each sequence labeled with the group letter

### Cues

Creates cues within each sequence:

* One cue per color (11 cues by default)
* Each cue labeled as "\[Group] \[Color]"
* Cues reference the corresponding color presets

### Executors

Assigns sequences to executors:

* Executor range: `execPage`.`execStart` through `execPage`.(`execStart` + number of groups)

## Usage

<Steps>
  <Step title="Configure variables">
    Edit the configuration variables at the top of the plugin file to match your show setup:

    ```lua theme={null}
    local groups = {"A", "B", "C", "D", "E", "F", "G"}
    local grpStart = 1
    local presetStart = 1
    local seqStart = 300
    local execPage = 100
    local execStart = 101
    ```
  </Step>

  <Step title="Run the plugin">
    Execute the plugin by calling:

    ```
    Plugin "ColorPickerUpdate"
    ```
  </Step>

  <Step title="Automatic execution">
    The plugin will:

    * Enter blind edit mode
    * Delete existing presets and sequences
    * Create new color presets for all groups
    * Create sequences and cues
    * Assign sequences to executors
    * Exit blind edit mode
    * Run validation macros
  </Step>
</Steps>

## Function Reference

### Main Functions

#### `ColorPickerUpdate_Start()`

Main entry point for the plugin. Orchestrates the entire color picker update process.

```lua theme={null}
function ColorPickerUpdate_Start()
  -- Enters blind edit mode
  -- Deletes old presets and sequences
  -- Creates new presets, sequences, and cues
  -- Assigns sequences to executors
  -- Runs validation macros
end
```

### Helper Functions

#### `deletePresets()`

Deletes existing color presets for all configured groups.

#### `deleteSequence()`

Deletes existing color picker sequences.

#### `createPresets()`

Creates color presets for each group using gel swatches:

```lua theme={null}
-- Example: Creates preset 4.1 for Group 1, White color
cmd("Group 1 At Gel 1.1")
cmd("Store Preset 4.1")
cmd("Label Preset 4.1 \"A White\"")
```

#### `createSequences()`

Creates empty sequences for each group.

#### `createCues()`

Populates sequences with color cues, one cue per color per group.

#### `assignSequences()`

Assigns the created sequences to executors on the specified page.

## Post-Creation Validation

After creation, the plugin automatically runs validation macros:

```lua theme={null}
cmd("Go Macro 787; Go Macro 704; Go Macro 711")
cmd("Go Macro ALLWHITE")
cmd("Go Macro ALLRED")
cmd("Go Macro ALLYELLOW")
cmd("Go Macro ALLGREEN")
cmd("Go Macro ALLBLUE")
cmd("Go Macro ALLPINK")
cmd("Go Macro ALLRED")
```

<Note>
  The validation sequence cycles through different colors to verify that all presets and sequences are working correctly.
</Note>

## Example Output

With default configuration for 7 groups (A-G) and 11 colors:

**Presets created:**

* Group A: Presets 1-11 (White, Red, Orange, Yellow, Green, Cyan, Lavender, Blue, Violet, Magenta, Pink)
* Group B: Presets 17-27
* Group C: Presets 33-43
* And so on...

**Sequences created:**

* Sequence 300: Group A (11 color cues)
* Sequence 301: Group B (11 color cues)
* Sequence 302: Group C (11 color cues)
* And so on...

**Executors assigned:**

* Executor 100.101: Sequence 300 (Group A)
* Executor 100.102: Sequence 301 (Group B)
* Executor 100.103: Sequence 302 (Group C)
* And so on...

<Warning>
  This plugin will delete existing presets and sequences in the configured ranges. Make sure these ranges don't conflict with other show elements.
</Warning>

## Tips

<Tip>
  Adjust `presetWidth` if you need to add more colors in the future. Setting it to 16 (default) leaves room for 5 additional colors per group.
</Tip>

<Tip>
  The plugin uses Gel color swatches. Make sure your fixtures support the gel library, or modify `colSwatchIndex` to use different color sources.
</Tip>
