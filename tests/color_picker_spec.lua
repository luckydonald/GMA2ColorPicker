local command_log = {}
local vars = {}
local labels = {
    Group = {
        [101] = "Front Wash",
        [102] = "Back Spots",
    },
    Color = {
        [1] = "Red",
        [2] = "Deep Blue",
    },
    Bitmap = {
        [30] = "black.png",
        [31] = "red_full.png",
        [32] = "red_frame.png",
        [33] = "red_half.png",
        [34] = "deep_blue_full.png",
        [35] = "deep_blue_frame.png",
        [36] = "deep_blue_half.png",
        [37] = "set_bg.png",
        [38] = "set_bg_inactive.png",
        [39] = "gui_save_inactive.png",
        [40] = "twilight.png",
    },
    Effect = {
        [1] = "Template Rainbow",
    },
}

_G.gma = {
    cmd = function(command)
        command_log[#command_log + 1] = command
    end,
    feedback = function(message)
        command_log[#command_log + 1] = "FEEDBACK " .. message
    end,
    show = {
        getobj = {
            handle = function(address)
                local kind, id = address:match("^(%S+)%s+(%d+)")
                id = tonumber(id)
                if labels[kind] and labels[kind][id] then
                    return { kind = kind, id = id }
                end
                return nil
            end,
            label = function(handle)
                if not handle then
                    return nil
                end
                return labels[handle.kind][handle.id]
            end,
        },
        getvar = function(key)
            return vars[key]
        end,
        setvar = function(key, value)
            vars[key] = value
        end,
    },
}

local picker = dofile("color-picker.lua")

local function assert_equal(actual, expected, message)
    if actual ~= expected then
        error((message or "assert_equal failed") .. ": expected " .. tostring(expected) .. ", got " .. tostring(actual), 2)
    end
end

local function assert_command(pattern, message)
    for _, command in ipairs(command_log) do
        if command:match(pattern) then
            return
        end
    end
    error(message or ("missing command matching " .. pattern), 2)
end

assert_equal(picker._test.normalize("Deep Blue.png"), "deep_blue")
assert_equal(picker._test.runtime_color_id(1, "fg"), 201)
assert_equal(picker._test.runtime_color_id(1, "bg"), 202)
assert_equal(picker._test.runtime_color_id(2, "fg"), 203)
assert_equal(picker._test.runtime_color_id(2, "bg"), 204)

local show = picker.setup_picker()
assert_equal(#show.fixtures, 2)
assert_equal(#show.colors, 2)
assert_equal(#show.ponies, 1)
assert_equal(vars.CP_BG_MODE, "0")
assert_equal(vars.CP_FG_1, "0")
assert_equal(vars.CP_BG_1, "0")
assert_command("Label Color 201 \"Front Wash FG Color\"")
assert_command("Copy Effect 1 At Effect 101 /o")

picker.go_picker("color", "red", "front_wash")
assert_equal(vars.CP_FG_1, "1")
assert_command("Copy Color 1 At Color 201 /o")

picker.go_picker("bg", "toggle", "All")
assert_equal(vars.CP_BG_MODE, "1")
picker.go_picker("farbe", "deep_blue", "All")
assert_equal(vars.CP_BG_1, "2")
assert_equal(vars.CP_BG_2, "2")
assert_command("Copy Color 2 At Color 202 /o")
assert_command("Copy Color 2 At Color 204 /o")

vars.CP_PONY_twilight = "1:2,2:1"
picker.go_picker("preset", "twilight", "All")
assert_equal(vars.CP_FG_1, "1")
assert_equal(vars.CP_BG_1, "2")
assert_equal(vars.CP_FG_2, "2")
assert_equal(vars.CP_BG_2, "1")

picker.go_picker("store", "current", "All")
assert_command("Store mode is not implemented in v1")

print("color_picker_spec.lua: ok")
