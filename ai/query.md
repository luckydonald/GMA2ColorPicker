# AI query log file

#### General AI development guidelines:
- Create `ai/PROGRESS.md`, and keep it updated when you complete steps.
- You may refer to `ai/refrences` for code examples of other plugins or extra documentation provided for this task.
- When writing code, follow these guidelines:
  - Always prefer the early-return pattern to reduce nesting of `if`s, etc.
  - Similarly, prefer `if …` -> `continue`/`return`/`break` early in loops over large nested blocks.
- _If_ the project requires a frontend, use Vue, TS, and SCSS for that.
  - Prefer using `<script setup lang="ts">` style single file components.
  - Use proper TypeScript type hinting.
- _If_ the project requires a backend, use modern Python `3.14+` for that.
  - Do proper type hinting with full type annotations.
  - For type-hinting, prefer the native types (e.g. `dict[str, int]` over the older `typing.*` aliases like `Dict[AnyStr, int]`)
  - Prefer async programming where possible.
  - For web stuff: `FastApi`
  - For postgres: typed `sqlalchemy`
    - For migrations: `alembic`
- Write tests for both frontend and backend parts.
- Remember to update the `/CHANGELOG.md` and `/README.md` if existent (including other pre-existing documentation).
- If you want to write Markdown summaries of the task you just did (only if specifically asked for by the user!) write those to `ai/summaries/` folder, and never into the root folder.
  - However, usually you don't need to write Markdown summaries.
- Please prefer to use the read file tool over weird constructs with `cat` etc. Terminal should not be needed for searches most of the time, either.

----

#### Previous user prompts:


› @ai/initial.md

> Which pool-slot interpretation should the plan lock in?
> - Brief as ranges (Recommended)
> - Runtime at 101
> - Custom mapping
> 
> What should the callable Lua API expose to MA2 view buttons?
> - Global functions (Recommended)
> - Single dispatcher
> - Plugin entry only
> 
> How persistent should active FG/BG selections and background-mode state be?
> - Session plus layout (Recommended)
> - Persist in show vars
> - Derived only
> → {"answers":{"state_persistence":{"answers":["Persist in show vars"]},"pool_slot_policy":{"answers":["Brief as ranges (Recommended)"]},"picker_api_shape":{"answers":["Global functions (Recommended)"]}}}
> ```json
> {
>   "questions": [
>     {
>       "header": "Slots",
>       "id": "pool_slot_policy",
>       "question": "Which pool-slot interpretation should the plan lock in?",
>       "options": [
>         {
>           "label": "Brief as ranges (Recommended)",
>           "description": "Use groups 101-199, template colors 001-099, runtime fixture FG/BG colors from 201 upward to avoid conflict."
>         },
>         {
>           "label": "Runtime at 101",
>           "description": "Use runtime colors starting at 101 exactly as step 5 says, even though that overlaps group numbering conceptually."
>         },
>         {
>           "label": "Custom mapping",
>           "description": "You will provide exact group, template color, bitmap, runtime color, and effect slot ranges."
>         }
>       ]
>     },
>     {
>       "header": "API Shape",
>       "id": "picker_api_shape",
>       "question": "What should the callable Lua API expose to MA2 view buttons?",
>       "options": [
>         {
>           "label": "Global functions (Recommended)",
>           "description": "Expose setup_picker() and go_picker(mode, color_or_preset, fixture) as globals callable by EXEC LUA."
>         },
>         {
>           "label": "Single dispatcher",
>           "description": "Expose one global color_picker(action, ...) function for setup and all clicks."
>         },
>         {
>           "label": "Plugin entry only",
>           "description": "Only use the MA2 plugin entry function and generate commands that call it with arguments."
>         }
>       ]
>     },
>     {
>       "header": "State",
>       "id": "state_persistence",
>       "question": "How persistent should active FG/BG selections and background-mode state be?",
>       "options": [
>         {
>           "label": "Session plus layout (Recommended)",
>           "description": "Keep in Lua memory during the show session and reconstruct fixture/color maps from pools when setup is rerun."
>         },
>         {
>           "label": "Persist in show vars",
>           "description": "Store active indices in MA2 variables so selections survive plugin reloads more directly."
>         },
>         {
>           "label": "Derived only",
>           "description": "Do not store state; infer current selections by scanning runtime color pool labels or layout images each click."
>         }
>       ]
>     }
>   ]
> }
> ```
> 

> What should the Ponies preset buttons do in v1?
> - Apply stored pairs (Recommended)
> - Apply looks only
> - Display only
> 
> When go_picker("store", ...) is invoked, what should it store?
> - Current picker state (Recommended)
> - MA2 programmer
> - Defer v1 store
> 
> How far should setup automate effect preparation in the first implementation?
> - Copy and label only
> - Best-effort commands (Recommended)
> - Defer effects
> → {"answers":{"pony_preset_behavior":{"answers":["Apply stored pairs (Recommended)"]},"effect_setup_depth":{"answers":["Best-effort commands (Recommended)"]},"store_mode_behavior":{"answers":["Defer v1 store"]}}}
> ```json
> {
>   "questions": [
>     {
>       "header": "Ponies",
>       "id": "pony_preset_behavior",
>       "question": "What should the Ponies preset buttons do in v1?",
>       "options": [
>         {
>           "label": "Apply stored pairs (Recommended)",
>           "description": "Each pony stores/applies the full per-fixture FG/BG color selection state."
>         },
>         {
>           "label": "Apply looks only",
>           "description": "Each pony triggers existing MA2 preset/effect content without changing tracked picker state."
>         },
>         {
>           "label": "Display only",
>           "description": "Build the pony rows visually now, but leave preset click/store behavior stubbed."
>         }
>       ]
>     },
>     {
>       "header": "Store",
>       "id": "store_mode_behavior",
>       "question": "When go_picker(\"store\", ...) is invoked, what should it store?",
>       "options": [
>         {
>           "label": "Current picker state (Recommended)",
>           "description": "Save all fixture FG/BG selections into a named pony preset slot for later recall."
>         },
>         {
>           "label": "MA2 programmer",
>           "description": "Store the current programmer/output look into a pony preset, separate from picker state."
>         },
>         {
>           "label": "Defer v1 store",
>           "description": "Create the save button UI but make store mode log a clear not-implemented message."
>         }
>       ]
>     },
>     {
>       "header": "Effects",
>       "id": "effect_setup_depth",
>       "question": "How far should setup automate effect preparation in the first implementation?",
>       "options": [
>         {
>           "label": "Copy and label only",
>           "description": "Copy template effects per fixture and label them; log instructions for manual min/max and group assignment."
>         },
>         {
>           "label": "Best-effort commands (Recommended)",
>           "description": "Copy/label effects and issue documented MA2 command strings to set forms/groups/colors where MA2 supports it."
>         },
>         {
>           "label": "Defer effects",
>           "description": "Implement picker layout and runtime colors first; leave effects setup out of v1."
>         }
>       ]
>     }
>   ]
> }
> ```
> 

› Fix the `gma2` mcp

› Try if you can use `gma2` MCP to check the show file

› Try if you can use `gma2` MCP to check the show file

› try the ma2 mcp

› check the other list tools too

› implement the plan

❯ Add verbose logging to @color-picker.lua

❯ Add the required xml file.

❯ Summarize @ai/references/https/github.com/HugoOtth/MA2plugins/blob/3430091d6726dcb00915cdb6179c60eae7e9a120/Color%20Picker%20Update/ColorPickerUpdate.lua to `ai/references/https/github.com/HugoOtth/MA2plugins/summary.md` and also show how it's different to my approach.

❯ actually, write the summary to `ai/references/huggootth-vs-mine.summary.md`

