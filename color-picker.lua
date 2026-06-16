-- grandMA2 color picker plugin.
--
-- Public MA2 entry points:
--   setup_picker()
--   go_picker(mode, color_or_preset, fixture)

local ColorPicker = {}

local CONFIG = {
    layout_id = 1,
    layout_name = "Cooler Picker",
    group_start = 101,
    group_end = 199,
    color_start = 1,
    color_end = 99,
    bitmap_start = 30,
    bitmap_end = 74,
    runtime_color_start = 201,
    effect_template_start = 1,
    effect_template_end = 99,
    effect_runtime_start = 101,
    cell_w = 2,
    cell_h = 1,
    label_w = 2,
    bg_w = 2,
    utility_w = 2,
}

local STATE_PREFIX = "CP_"
local BG_MODE_KEY = STATE_PREFIX .. "BG_MODE"

local function has_gma()
    return type(gma) == "table"
end

local function quote(value)
    value = tostring(value or "")
    value = value:gsub("\\", "\\\\"):gsub('"', '\\"')
    return '"' .. value .. '"'
end

local function trim(value)
    value = tostring(value or "")
    return (value:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function normalize(value)
    value = trim(value):lower()
    value = value:gsub("%.png$", "")
    value = value:gsub("[^%w]+", "_")
    value = value:gsub("^_+", ""):gsub("_+$", "")
    return value
end

local function is_empty_label(label)
    label = trim(label)
    return label == "" or label == "---" or label == "<empty>"
end

local function make_key(kind, index)
    return STATE_PREFIX .. kind .. "_" .. tostring(index)
end

local function split_csv(value)
    local result = {}
    value = tostring(value or "")
    if value == "" then
        return result
    end
    for part in value:gmatch("([^,]+)") do
        result[#result + 1] = trim(part)
    end
    return result
end

local verbose_enabled = false

local function feedback(message)
    if has_gma() and type(gma.feedback) == "function" then
        gma.feedback("[ColorPicker] " .. tostring(message))
        return
    end
    print("[ColorPicker] " .. tostring(message))
end

local function verbose(message)
    if not verbose_enabled then
        return
    end
    if has_gma() and type(gma.feedback) == "function" then
        gma.feedback("[ColorPicker:V] " .. tostring(message))
        return
    end
    print("[ColorPicker:V] " .. tostring(message))
end

local function cmd(command)
    if has_gma() and type(gma.cmd) == "function" then
        gma.cmd(command)
        return
    end
    feedback("CMD " .. command)
end

local function get_object_handle(object_type, object_id)
    if not has_gma() then
        return nil
    end
    if not gma.show or not gma.show.getobj or type(gma.show.getobj.handle) ~= "function" then
        return nil
    end
    local ok, handle = pcall(gma.show.getobj.handle, object_type .. " " .. tostring(object_id))
    if ok then
        verbose("handle(" .. object_type .. " " .. tostring(object_id) .. ") = " .. tostring(handle))
        return handle
    end
    verbose("handle(" .. object_type .. " " .. tostring(object_id) .. ") failed")
    return nil
end

local function get_object_label(object_type, object_id)
    if ColorPicker.adapter and ColorPicker.adapter.get_label then
        return ColorPicker.adapter.get_label(object_type, object_id)
    end
    local handle = get_object_handle(object_type, object_id)
    if not handle then
        return nil
    end
    if gma.show.getobj and type(gma.show.getobj.label) == "function" then
        local ok, label = pcall(gma.show.getobj.label, handle)
        if ok and not is_empty_label(label) then
            return label
        end
    end
    if gma.show.property and type(gma.show.property.get) == "function" then
        local ok, label = pcall(gma.show.property.get, handle, "Name")
        if ok and not is_empty_label(label) then
            return label
        end
    end
    return nil
end

local function get_var(key)
    if ColorPicker.adapter and ColorPicker.adapter.get_var then
        local v = ColorPicker.adapter.get_var(key)
        verbose("get_var(" .. key .. ") = " .. tostring(v))
        return v
    end
    if has_gma() and gma.show and type(gma.show.getvar) == "function" then
        local ok, value = pcall(gma.show.getvar, key)
        if ok then
            verbose("get_var(" .. key .. ") = " .. tostring(value))
            return value
        end
    end
    verbose("get_var(" .. key .. ") = nil")
    return nil
end

local function set_var(key, value)
    value = tostring(value or "")
    verbose("set_var(" .. key .. ") = " .. value)
    if ColorPicker.adapter and ColorPicker.adapter.set_var then
        ColorPicker.adapter.set_var(key, value)
        return
    end
    if has_gma() and gma.show and type(gma.show.setvar) == "function" then
        local ok = pcall(gma.show.setvar, key, value)
        if ok then
            return
        end
    end
    cmd("SetVar $" .. key .. "=" .. quote(value))
end

local function scan_pool(object_type, first_id, last_id)
    verbose("scan_pool(" .. object_type .. ", " .. first_id .. "-" .. last_id .. ")")
    local objects = {}
    for object_id = first_id, last_id do
        local label = get_object_label(object_type, object_id)
        if not is_empty_label(label) then
            local key = normalize(label)
            objects[#objects + 1] = {
                id = object_id,
                index = #objects + 1,
                label = label,
                key = key,
            }
            verbose("  found " .. object_type .. " " .. object_id .. " -> " .. label .. " (key=" .. key .. ")")
        end
    end
    verbose("scan_pool(" .. object_type .. "): " .. #objects .. " found")
    return objects
end

local function scan_bitmaps()
    verbose("scan_bitmaps(" .. CONFIG.bitmap_start .. "-" .. CONFIG.bitmap_end .. ")")
    local bitmaps = {}
    local ponies = {}
    for object_id = CONFIG.bitmap_start, CONFIG.bitmap_end do
        local label = get_object_label("Bitmap", object_id)
        if not is_empty_label(label) and label:lower():match("%.png$") then
            local key = normalize(label)
            bitmaps[key] = {
                id = object_id,
                label = label,
                key = key,
            }
            verbose("  bitmap " .. object_id .. " -> " .. label .. " (key=" .. key .. ")")
        end
    end

    local reserved = {
        black = true,
        set_bg = true,
        set_bg_inactive = true,
        gui_save = true,
        gui_save_inactive = true,
    }
    for key, bitmap in pairs(bitmaps) do
        if not reserved[key]
            and not key:match("_full$")
            and not key:match("_frame$")
            and not key:match("_half$") then
            ponies[#ponies + 1] = bitmap
            verbose("  pony: " .. key .. " (bitmap " .. bitmap.id .. ")")
        end
    end
    table.sort(ponies, function(left, right)
        return left.id < right.id
    end)
    verbose("scan_bitmaps: " .. #ponies .. " ponies, " .. (function()
        local n = 0; for _ in pairs(bitmaps) do n = n + 1 end; return n
    end)() .. " total bitmaps")
    return bitmaps, ponies
end

local function find_by_key_or_index(objects, value)
    local raw = trim(value)
    local as_number = tonumber(raw)
    if as_number and objects[as_number] then
        verbose("find(" .. raw .. ") -> index match: " .. objects[as_number].label)
        return objects[as_number]
    end
    local key = normalize(raw)
    for _, object in ipairs(objects) do
        if object.key == key or tostring(object.id) == raw then
            verbose("find(" .. raw .. ") -> key/id match: " .. object.label)
            return object
        end
    end
    verbose("find(" .. raw .. ") -> not found")
    return nil
end

local function runtime_color_id(fixture_index, layer)
    local offset = (fixture_index - 1) * 2
    if layer == "bg" then
        offset = offset + 1
    end
    return CONFIG.runtime_color_start + offset
end

local function get_selected_index(fixture_index, layer)
    local value = tonumber(get_var(make_key(layer:upper(), fixture_index)) or "0")
    return value or 0
end

local function set_selected_index(fixture_index, layer, color_index)
    set_var(make_key(layer:upper(), fixture_index), tostring(color_index or 0))
end

local function get_bg_mode()
    return tostring(get_var(BG_MODE_KEY) or "0") == "1"
end

local function set_bg_mode(active)
    set_var(BG_MODE_KEY, active and "1" or "0")
end

local function image_id(bitmaps, key, fallback_key)
    local bitmap = bitmaps[key] or bitmaps[fallback_key or "black"]
    if bitmap then
        return bitmap.id
    end
    return nil
end

local function assign_image(layout_item, bitmap_id)
    if not bitmap_id then
        return
    end
    cmd("Assign Bitmap " .. bitmap_id .. " At Layout " .. CONFIG.layout_id .. "." .. layout_item)
end

local function layout_item_for_fg(fixture_index, color_index)
    return 1000 + (fixture_index * 100) + color_index
end

local function layout_item_for_bg(fixture_index)
    return 2000 + fixture_index
end

local function layout_item_for_bg_toggle()
    return 3001
end

local function layout_item_for_save()
    return 3002
end

local function copy_color(source_color_id, destination_color_id)
    cmd("Copy Color " .. source_color_id .. " At Color " .. destination_color_id .. " /o")
end

local function label_object(object_type, object_id, label)
    cmd("Label " .. object_type .. " " .. object_id .. " " .. quote(label))
end

local function place_layout_object(object_type, object_id, layout_item, x, y, w, h, command, label)
    cmd("Assign " .. object_type .. " " .. object_id .. " At Layout " .. CONFIG.layout_id .. "." .. layout_item)
    cmd("Assign Layout " .. CONFIG.layout_id .. "." .. layout_item
        .. " /x=" .. x .. " /y=" .. y .. " /w=" .. w .. " /h=" .. h)
    if label then
        cmd("Label Layout " .. CONFIG.layout_id .. "." .. layout_item .. " " .. quote(label))
    end
    if command then
        cmd("Assign Layout " .. CONFIG.layout_id .. "." .. layout_item .. " /cmd=" .. quote(command))
    end
end

local function update_cell_graphics(fixture, old_index, new_index, layer, colors, bitmaps)
    if layer == "fg" then
        if old_index and old_index > 0 and colors[old_index] then
            assign_image(layout_item_for_fg(fixture.index, old_index), image_id(bitmaps, colors[old_index].key .. "_frame", "black"))
        end
        if new_index and new_index > 0 and colors[new_index] then
            assign_image(layout_item_for_fg(fixture.index, new_index), image_id(bitmaps, colors[new_index].key .. "_full", "black"))
        end
        return
    end

    if new_index and new_index > 0 and colors[new_index] then
        assign_image(layout_item_for_bg(fixture.index), image_id(bitmaps, colors[new_index].key .. "_half", "black"))
    else
        assign_image(layout_item_for_bg(fixture.index), image_id(bitmaps, "black", "black"))
    end
end

local function scan_show()
    local fixtures = scan_pool("Group", CONFIG.group_start, CONFIG.group_end)
    local colors = scan_pool("Color", CONFIG.color_start, CONFIG.color_end)
    local bitmaps, ponies = scan_bitmaps()
    return {
        fixtures = fixtures,
        colors = colors,
        bitmaps = bitmaps,
        ponies = ponies,
    }
end

local function ensure_state(show)
    if get_var(BG_MODE_KEY) == nil then
        set_bg_mode(false)
    end
    for _, fixture in ipairs(show.fixtures) do
        if get_var(make_key("FG", fixture.index)) == nil then
            set_selected_index(fixture.index, "fg", 0)
        end
        if get_var(make_key("BG", fixture.index)) == nil then
            set_selected_index(fixture.index, "bg", 0)
        end
    end
end

local function prepare_runtime_colors(show)
    verbose("prepare_runtime_colors: " .. #show.fixtures .. " fixtures")
    for _, fixture in ipairs(show.fixtures) do
        local fg_id = runtime_color_id(fixture.index, "fg")
        local bg_id = runtime_color_id(fixture.index, "bg")
        verbose("  fixture " .. fixture.label .. " -> fg Color " .. fg_id .. ", bg Color " .. bg_id)
        label_object("Color", fg_id, fixture.label .. " FG Color")
        label_object("Color", bg_id, fixture.label .. " BG Color")

        local fg_index = get_selected_index(fixture.index, "fg")
        local bg_index = get_selected_index(fixture.index, "bg")
        verbose("  fg_index=" .. fg_index .. ", bg_index=" .. bg_index)
        if fg_index > 0 and show.colors[fg_index] then
            verbose("  copy FG: Color " .. show.colors[fg_index].id .. " -> " .. fg_id)
            copy_color(show.colors[fg_index].id, fg_id)
        end
        if bg_index > 0 and show.colors[bg_index] then
            verbose("  copy BG: Color " .. show.colors[bg_index].id .. " -> " .. bg_id)
            copy_color(show.colors[bg_index].id, bg_id)
        end
    end
end

local function prepare_effects(show)
    local templates = scan_pool("Effect", CONFIG.effect_template_start, CONFIG.effect_template_end)
    if #templates == 0 then
        feedback("No template effects found in 001-099; skipped effect preparation")
        return
    end
    verbose("prepare_effects: " .. #templates .. " templates, " .. #show.fixtures .. " fixtures")
    for _, fixture in ipairs(show.fixtures) do
        for _, template in ipairs(templates) do
            local runtime_id = CONFIG.effect_runtime_start + ((fixture.index - 1) * #templates) + template.index - 1
            local fg_id = runtime_color_id(fixture.index, "fg")
            local bg_id = runtime_color_id(fixture.index, "bg")
            local effect_name = template.label:gsub("^Template%s+", "")
            verbose("  effect: " .. fixture.label .. " x " .. template.label .. " -> Effect " .. runtime_id)
            cmd("Copy Effect " .. template.id .. " At Effect " .. runtime_id .. " /o")
            label_object("Effect", runtime_id, fixture.label .. " " .. effect_name .. " Color Effect")
            cmd("Assign Group " .. fixture.id .. " At Effect " .. runtime_id)
            cmd("Assign Color " .. fg_id .. " At Effect " .. runtime_id .. " /low")
            cmd("Assign Color " .. bg_id .. " At Effect " .. runtime_id .. " /high")
        end
    end
end

local function create_layout_label(layout_item, x, y, w, h, label)
    cmd("Store Layout " .. CONFIG.layout_id .. "." .. layout_item)
    cmd("Assign Layout " .. CONFIG.layout_id .. "." .. layout_item
        .. " /x=" .. x .. " /y=" .. y .. " /w=" .. w .. " /h=" .. h
        .. " /border=red /color=white")
    cmd("Label Layout " .. CONFIG.layout_id .. "." .. layout_item .. " " .. quote(label))
end

local function build_layout(show)
    verbose("build_layout: " .. #show.fixtures .. " fixtures, " .. #show.colors .. " colors, " .. #show.ponies .. " ponies")
    cmd("Store Layout " .. CONFIG.layout_id .. " /nc")
    label_object("Layout", CONFIG.layout_id, CONFIG.layout_name)
    cmd("Delete Layout " .. CONFIG.layout_id .. ".* /nc")

    create_layout_label(1, 0, 0, CONFIG.label_w, 1, "All")
    verbose("build_layout: placing header row (" .. #show.colors .. " colors)")
    for color_index, color in ipairs(show.colors) do
        local item = 10 + color_index
        local x = CONFIG.label_w + ((color_index - 1) * CONFIG.cell_w)
        verbose("  header color " .. color_index .. ": " .. color.label .. " -> item " .. item .. " x=" .. x)
        place_layout_object(
            "Color",
            color.id,
            item,
            x,
            0,
            CONFIG.cell_w,
            CONFIG.cell_h,
            'go_picker("color",' .. quote(color.key) .. ',"All")',
            color.label
        )
        assign_image(item, image_id(show.bitmaps, color.key .. "_frame", "black"))
    end

    for fixture_index, fixture in ipairs(show.fixtures) do
        local y = fixture_index
        verbose("build_layout: fixture row " .. fixture_index .. " '" .. fixture.label .. "' y=" .. y)
        create_layout_label(100 + fixture_index, 0, y, CONFIG.label_w, 1, fixture.label)
        for color_index, color in ipairs(show.colors) do
            local item = layout_item_for_fg(fixture.index, color_index)
            local x = CONFIG.label_w + ((color_index - 1) * CONFIG.cell_w)
            place_layout_object(
                "Color",
                color.id,
                item,
                x,
                y,
                CONFIG.cell_w,
                CONFIG.cell_h,
                'go_picker("color",' .. quote(color.key) .. "," .. quote(fixture.key) .. ")",
                color.label
            )
            local selected = get_selected_index(fixture.index, "fg") == color_index
            assign_image(item, image_id(show.bitmaps, color.key .. (selected and "_full" or "_frame"), "black"))
        end

        local bg_x = CONFIG.label_w + (#show.colors * CONFIG.cell_w)
        local bg_item = layout_item_for_bg(fixture.index)
        place_layout_object(
            "Color",
            runtime_color_id(fixture.index, "bg"),
            bg_item,
            bg_x,
            y,
            CONFIG.bg_w,
            CONFIG.cell_h,
            'go_picker("bg","toggle",' .. quote(fixture.key) .. ")",
            fixture.label .. " BG"
        )
        local bg_index = get_selected_index(fixture.index, "bg")
        if bg_index > 0 and show.colors[bg_index] then
            assign_image(bg_item, image_id(show.bitmaps, show.colors[bg_index].key .. "_half", "black"))
        else
            assign_image(bg_item, image_id(show.bitmaps, "black", "black"))
        end
    end

    local utility_x = CONFIG.label_w + (#show.colors * CONFIG.cell_w) + CONFIG.bg_w
    place_layout_object(
        "Layout",
        CONFIG.layout_id,
        layout_item_for_bg_toggle(),
        utility_x,
        1,
        CONFIG.utility_w,
        2,
        'go_picker("bg","toggle","All")',
        "Set BG"
    )
    assign_image(layout_item_for_bg_toggle(), image_id(show.bitmaps, get_bg_mode() and "set_bg" or "set_bg_inactive", "black"))

    place_layout_object(
        "Layout",
        CONFIG.layout_id,
        layout_item_for_save(),
        utility_x,
        3,
        CONFIG.utility_w,
        2,
        'go_picker("store","current","All")',
        "Save"
    )
    assign_image(layout_item_for_save(), image_id(show.bitmaps, "gui_save_inactive", "black"))

    if #show.ponies > 0 then
        local pony_y = #show.fixtures + 2
        create_layout_label(4000, 0, pony_y, CONFIG.label_w, 1, "Ponies")
        for index, pony in ipairs(show.ponies) do
            local item = 4000 + index
            local x = CONFIG.label_w + ((index - 1) * CONFIG.cell_w)
            place_layout_object(
                "Bitmap",
                pony.id,
                item,
                x,
                pony_y,
                CONFIG.cell_w,
                CONFIG.cell_h,
                'go_picker("preset",' .. quote(pony.key) .. ',"All")',
                pony.label
            )
            assign_image(item, pony.id)
        end
    end
end

local function apply_color_to_fixture(show, fixture, color, layer)
    local old_index = get_selected_index(fixture.index, layer)
    verbose("apply_color: " .. fixture.label .. " " .. layer:upper() .. " [" .. old_index .. "] -> " .. color.label .. " [" .. color.index .. "] (Color " .. color.id .. " -> runtime " .. runtime_color_id(fixture.index, layer) .. ")")
    set_selected_index(fixture.index, layer, color.index)
    copy_color(color.id, runtime_color_id(fixture.index, layer))
    update_cell_graphics(fixture, old_index, color.index, layer, show.colors, show.bitmaps)
end

local function apply_preset(show, preset_key)
    local var_key = STATE_PREFIX .. "PONY_" .. normalize(preset_key)
    verbose("apply_preset: key=" .. preset_key .. " var=" .. var_key)
    local payload = get_var(var_key)
    if not payload or payload == "" then
        feedback("Pony preset '" .. tostring(preset_key) .. "' has no stored picker state")
        return
    end
    verbose("apply_preset: payload=" .. payload)
    local pairs = split_csv(payload)
    for fixture_index, pair in ipairs(pairs) do
        local fixture = show.fixtures[fixture_index]
        local fg, bg = pair:match("^(%d+):(%d+)$")
        if fixture and fg and bg then
            fg = tonumber(fg) or 0
            bg = tonumber(bg) or 0
            if fg > 0 and show.colors[fg] then
                apply_color_to_fixture(show, fixture, show.colors[fg], "fg")
            end
            if bg > 0 and show.colors[bg] then
                apply_color_to_fixture(show, fixture, show.colors[bg], "bg")
            end
        end
    end
end

function ColorPicker.setup_picker()
    feedback("setup_picker start (verbose=" .. tostring(verbose_enabled) .. ")")
    local show = scan_show()
    ColorPicker.show = show
    if #show.fixtures == 0 then
        feedback("No fixture groups found in Group 101-199")
    end
    if #show.colors == 0 then
        feedback("No source colors found in Color 001-099")
    end
    ensure_state(show)
    prepare_runtime_colors(show)
    prepare_effects(show)
    build_layout(show)
    feedback("Setup complete: " .. #show.fixtures .. " fixture rows, " .. #show.colors .. " colors, " .. #show.ponies .. " ponies")
    return show
end

function ColorPicker.go_picker(mode, color_or_preset, fixture_name)
    verbose("go_picker: mode=" .. tostring(mode) .. " color_or_preset=" .. tostring(color_or_preset) .. " fixture=" .. tostring(fixture_name))
    mode = normalize(mode)
    if mode == "farbe" then
        verbose("go_picker: normalized 'farbe' -> 'color'")
        mode = "color"
    end

    local show = scan_show()
    ColorPicker.show = show
    ensure_state(show)

    if mode == "bg" or mode == "background" or mode == "toggle_bg" then
        local active = not get_bg_mode()
        verbose("go_picker: bg toggle -> " .. tostring(active))
        set_bg_mode(active)
        assign_image(layout_item_for_bg_toggle(), image_id(show.bitmaps, active and "set_bg" or "set_bg_inactive", "black"))
        feedback("Background color mode " .. (active and "enabled" or "disabled"))
        return
    end

    if mode == "store" then
        feedback("Store mode is not implemented in v1; current picker state was not saved")
        return
    end

    if mode == "preset" then
        verbose("go_picker: preset mode, key=" .. tostring(color_or_preset))
        apply_preset(show, color_or_preset)
        return
    end

    if mode ~= "color" then
        feedback("Unsupported mode: " .. tostring(mode))
        return
    end

    local color = find_by_key_or_index(show.colors, color_or_preset)
    if not color then
        feedback("Unknown color: " .. tostring(color_or_preset))
        return
    end

    local layer = get_bg_mode() and "bg" or "fg"
    verbose("go_picker: color=" .. color.label .. " layer=" .. layer .. " fixture=" .. tostring(fixture_name))
    if normalize(fixture_name) == "all" then
        verbose("go_picker: applying to all " .. #show.fixtures .. " fixtures")
        for _, fixture in ipairs(show.fixtures) do
            apply_color_to_fixture(show, fixture, color, layer)
        end
        feedback("Applied " .. color.label .. " to all fixtures as " .. layer:upper())
        return
    end

    local fixture = find_by_key_or_index(show.fixtures, fixture_name)
    if not fixture then
        feedback("Unknown fixture: " .. tostring(fixture_name))
        return
    end
    apply_color_to_fixture(show, fixture, color, layer)
    feedback("Applied " .. color.label .. " to " .. fixture.label .. " as " .. layer:upper())
end

function ColorPicker.set_verbose(enabled)
    verbose_enabled = enabled ~= false
    feedback("Verbose logging " .. (verbose_enabled and "enabled" or "disabled"))
end

ColorPicker._test = {
    normalize = normalize,
    runtime_color_id = runtime_color_id,
    make_key = make_key,
    scan_show = scan_show,
    get_bg_mode = get_bg_mode,
}

_G.__color_picker = ColorPicker
_G.setup_picker = function()
    return ColorPicker.setup_picker()
end
_G.go_picker = function(mode, color_or_preset, fixture)
    return ColorPicker.go_picker(mode, color_or_preset, fixture)
end
_G.set_verbose = function(enabled)
    return ColorPicker.set_verbose(enabled)
end

return ColorPicker
