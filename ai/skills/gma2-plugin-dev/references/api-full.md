# GrandMA2 Lua API — Full Reference

## Module: gma

| Function | Signature | Description |
|---|---|---|
| sleep | `gma.sleep(seconds: number)` | Pause script execution |
| echo | `gma.echo(var)` | Print to System Monitor |
| feedback | `gma.feedback(var)` | Print to command-line feedback |
| cmd | `gma.cmd(command: string)` | Execute a console command |
| textinput | `gma.textinput(title, old_text?) → string\|nil` | Prompt user; nil if cancelled |
| gettime | `gma.gettime() → number` | Linux system timestamp |
| gethardwaretype | `gma.gethardwaretype() → "GMA2"\|"GMA3"` | Hardware type |
| build_date | `gma.build_date() → string` | Build date of GMA2 software |
| build_time | `gma.build_time() → string` | Build time of GMA2 software |
| git_version | `gma.git_version() → string` | Git branch ID of software |
| export | `gma.export(filename, data: table)` | Export table to file |
| export_csv | `gma.export_csv(filename, data: table)` | Export as CSV |
| export_json | `gma.export_json(filename, data: table)` | Export as JSON |
| import | `gma.import(filename) → table` | Import file as table |
| timer | `gma.timer(fn, dt, max_count?, cleanup?)` | Run fn every dt seconds (max_count times) |

---

## Module: gma.canbus
Low-level hardware simulation. **Warning: can have unpredictable effects on showfile.**

| Function | Signature | Description |
|---|---|---|
| hardkey | `gma.canbus.hardkey(code, pressed, hold) → bool` | Emulate hardkey press |
| encoder | `gma.canbus.encoder(encoder, steps, pressed) → bool` | Emulate encoder wheel |
| wheel | `gma.canbus.wheel(steps) → bool` | Emulate track wheel |
| ball | `gma.canbus.ball(x_axis, y_axis) → bool` | Emulate trackpad ball |

Key codes: 54 = Esc. See the Keycodes reference doc.

---

## Module: gma.gui

| Function | Signature | Description |
|---|---|---|
| confirm | `gma.gui.confirm(title, message) → bool\|nil` | Confirm dialog. **Removed in v3.1.25 — crashes that version.** |
| msgbox | `gma.gui.msgbox(title, message) → bool` | Message box; true=OK, false=Cancel |

---

## Module: gma.gui.progress

Progress bars cannot be closed by the user — `.stop()` is mandatory.

| Function | Signature | Description |
|---|---|---|
| start | `gma.gui.progress.start(title) → handle` | Create progress bar |
| stop | `gma.gui.progress.stop(handle)` | Close progress bar |
| settext | `gma.gui.progress.settext(handle, text)` | Update subtitle text |
| setrange | `gma.gui.progress.setrange(handle, from, to)` | Set min/max range |
| set | `gma.gui.progress.set(handle, value)` | Set current progress |

---

## Module: gma.network

| Function | Signature | Description |
|---|---|---|
| gethosttype | `gma.network.gethosttype() → string` | MA-Net device type |
| gethostsubtype | `gma.network.gethostsubtype() → string` | MA-Net device subtype |
| getprimaryip | `gma.network.getprimaryip() → string` | Primary MA-Net IP |
| getsecondaryip | `gma.network.getsecondaryip() → string` | Secondary/ArtNet IP |
| getstatus | `gma.network.getstatus() → string` | MA-Net session status |
| getsessionnumber | `gma.network.getsessionnumber() → number` | Session number (255 if none) |
| getsessionname | `gma.network.getsessionname() → string` | Session name |
| getslot | `gma.network.getslot() → number` | Device slot in MA network |
| gethostdata | `gma.network.gethostdata(ip, recycle?) → table` | Data about a network host |
| getmanetslot | `gma.network.getmanetslot(slot, recycle?) → table` | MA-Net slot data |
| getperformance | `gma.network.getperformance(slot, recycle?) → table` | Performance data for slot |

---

## Module: gma.show

| Function | Signature | Description |
|---|---|---|
| getdmx | `gma.show.getdmx(addr) → number` | DMX value at address |
| getdmx | `gma.show.getdmx(recycle, addr, amount?) → table` | DMX values for range |
| getvar | `gma.show.getvar(name) → mixed` | Read show variable |
| setvar | `gma.show.setvar(name, value)` | Write show variable |

### Known `gma.show.getvar()` variables

| Variable | Description |
|---|---|
| `PLUGINPATH` | Plugin directory path |
| `PATH` | Showfile run path |
| `VERSION` | GMA2 software version |
| `HOSTTYPE` / `HOSTSUBTYPE` | Device type |
| `HOSTIP` / `HOSTSTATUS` | Network info |
| `USER` / `USERPROFILE` / `USERRIGHTS` | User info |
| `HOSTNAME` | Console hostname |
| `TIME` / `DATE` | Current time/date |
| `SELECTEDEXEC` | Selected executor |
| `FADERPAGE` / `BUTTONPAGE` / `CHANNELPAGE` | Current pages |
| `SELECTEDFIXTURESCOUNT` | Number of selected fixtures |
| `OS` | Operating system |

---

## Module: gma.show.getobj

Show objects are referenced by handles (opaque numbers). First get a handle by name, then use it for further queries.

| Function | Signature | Description |
|---|---|---|
| handle | `gma.show.getobj.handle(name: string) → number` | Get handle by name |
| handle | `gma.show.getobj.handle(handle: number) → bool` | Check if handle exists |
| verify | `gma.show.getobj.verify(handle) → bool` | Check handle is valid |
| compare | `gma.show.getobj.compare(h1, h2) → bool` | Are two handles the same? |
| class | `gma.show.getobj.class(handle) → string` | Object class name |
| index | `gma.show.getobj.index(handle) → number` | Object index |
| number | `gma.show.getobj.number(handle) → number` | Command-line number |
| name | `gma.show.getobj.name(handle) → string` | Object name |
| label | `gma.show.getobj.label(handle) → string\|nil` | Object label (nil if none) |
| amount | `gma.show.getobj.amount(handle) → number` | Number of children |
| child | `gma.show.getobj.child(handle, index) → number` | Child handle (first child = 0) |
| parent | `gma.show.getobj.parent(child_handle) → number` | Parent handle |

---

## Module: gma.show.property

| Function | Signature | Description |
|---|---|---|
| amount | `gma.show.property.amount(handle) → number` | Number of properties on object |
| name | `gma.show.property.name(handle, index) → string` | Property name at index |
| get | `gma.show.property.get(handle, index) → string` | Property value by index |
| get | `gma.show.property.get(handle, property_name) → string` | Property value by name |
| set | `gma.show.property.set(handle, index, value) → bool` | Set property by index |
| set | `gma.show.property.set(handle, property_name, value) → bool` | Set property by name |

---

## Module: gma.user

| Function | Signature | Description |
|---|---|---|
| getvar | `gma.user.getvar(name) → mixed` | Read user variable |
| setvar | `gma.user.setvar(name, value)` | Write user variable |
| getcmddest | `gma.user.getcmddest() → number` | Current command destination |
| getselectedexec | `gma.user.getselectedexec() → number` | Selected executor number |

---

## Module: gma.timestamp
**Unstable / undocumented.** Only explore in onPC, never in a live showfile.

| Function | Description |
|---|---|
| `gma.timestamp.name(var)` | Returns "INITSEQU" (var=0), "CMDLINE0DO" (var=1), others return "None" or nil |
| `gma.timestamp.time(var)` | Time component; integers return "0.0", others nil |
| `gma.timestamp.amount()` | Count of timestamps |
