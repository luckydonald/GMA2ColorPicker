Implement a color picker for MA2, which copies the named colors in slot 001-199 to the "in use" color slots 201+ primary and secondary colors for each fixture group.

The color picker will be called by a view with commands like `EXEC LUA go_picker("farbe", "rot", 2)`,
with the params:
param | color |
`mode` | `"color"|"preset"|"store"` |
`color` | `"red"|"green"…` - as set by the colors |
`fixture` | name of the fixture, as set by the groups. |

It should store which is the active color (by index) per fixture, possibly in a 1-indexed list.
Not assigned fixture slots (and hence 'illegal') can be kept null/0
With that array we can swap the graphics of color-per-fixture back to 'not selected', and store the new selection, and update those graphics to 'selected' for the given color.
Note that `All` is a reversed keyword.

We need a setup tool as well for it.
It will create the color picker as view:

1. Take groups `101` - `199` to fetch fixture/slot names. These will be the main rows in the color picker.
2. Take colors `001` - `099` to fetch colors names. These will be the main columns in the color picker.
3. Take bitmaps/images `030` - `074` and store them in a map to look them up by name later. It consists of:
   - `black.png` - good for any kind of "nothing".
   - `${color_name}_{full,frame,half}.png` - corresponding to the snake_case color name of step **2.**, `full` when active, `frame` if not active. `half` will be used later.
   - `set_bg{_inactive,}.png` - the button for toggling setting foreground or background color with the next click.
   - `gui_save{_inactive,}.png` - the button for storing a preset.
   - `${anything}.png` - the ponies (presets)
   - items not ending with `.png` - they can be ignored.
4. Write to layout view with the name `Cooler Picker`:
   1. The first row will be the `All` row, which sets all fixtures. They are 2 layout view columns wide, 1 high.
   2. The last row(s) will be presets, called "Ponies". The label may span multiple columns if it's too many presets and they have to overflow.
   3. The first column displays the labels of that row (All/fixtures/Ponies). It shall have white font and a red border.
   4. Then there's the actual (foreground) color columns itself. It one of the `${color_name}_{full,frame}.png` in exactly the given color.
   5. After the last column of (foreground) colors, comes the background colors displays. They toggle the background selection mode on or off. They just display the current background color, using `${color_name}_half.png`. It does not have anything in **All**, as that would usually not be the same anyways.
   6. After that half/background colors come utility buttons. They would align with the first non-all row, going downwards, and taking 2x2 layout view columns each.
      1. Another (bigger) toggle for setting the background, same function on click as **8.**.
         - it is `set_bg_inactive.png` or `set_bg.png` depending on state.
         - if the state is active, the next click on a color, including in the **All** column, will set the background color.
5. Prepare the color pool:
   1. Copy the initial colors twice per fixture, starting at `101`.
      1. FG
      2. BG
   2. Label shall be `${fixture} {FG,BG} Color`
   3. Those are the colors to be referenced in effects, queues, etc.
6. Prepare the effects pool:
   1. Copy the color effect presets from `001 thru 099`, starting at `101`.
   2. Once per fixture type
   3. The template effects are named `Template ${some_name}`
   4. Label shall be `${fixture} ${effect} Color Effect`
   5. For each effect then replace min & max value with the `${fixture} {FG,BG} Color` from before, going from FG to BG.
   6. Also replace the selected global (unset) fixtures groups to the defined fixtures from **1.**.


There obviously needs to be the script for handling those clicks on the layout view.
