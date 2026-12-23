-- Run from the repository root with Lua. No compositor or external commands.
local base = "hypr/.config/hypr/"
local map, submap, events = {}, "", {}
local window = { floating = false, active = true }
local function key(s)
    local mods, final = {}, ""
    for k in s:upper():gmatch("[^ +]+") do
        if k == "SUPER" or k == "SHIFT" or k == "CTRL" or k == "ALT" then
            table.insert(mods, k)
        else
            final = k
        end
    end
    table.sort(mods)
    return submap .. ":" .. table.concat(mods, "/") .. ":" .. final
end
-- These two chords each need two dispatchers in a specific order.
local forward, backward = key("ALT TAB"), key("ALT SHIFT TAB")
local second = {}
local factory = { __index = function(_, k)
    return function(args) return { k, args } end
end }
hl = {
    dsp = setmetatable({
        window = setmetatable({}, factory), group = setmetatable({}, factory),
        workspace = setmetatable({}, factory)
    }, factory),
    get_active_window = function() return window end,
    dispatch = function(op)
        table.insert(events, op)
        if op[1] == "float" then window.floating = not window.floating end
    end,
    bind = function(chord, action)
        local code = key(chord)
        if map[code] then
            assert((code == forward or code == backward) and not second[code], chord)
            second[code] = action
        else
            map[code] = action
        end
    end,
    unbind = function(chord) map[key(chord)], second[key(chord)] = nil, nil end,
    define_submap = function(name, fn) submap = name; fn(); submap = "" end
}
o = { bind = function(chord, _, action) hl.bind(chord, action) end }
for n = 10, 19 do
    for _, mods in ipairs({"SUPER", "SUPER SHIFT", "SUPER CTRL", "SUPER SHIFT ALT", "SUPER ALT"}) do
        if not (mods == "SUPER CTRL" and n == 19) and not (mods == "SUPER ALT" and n > 14) then
            hl.bind(mods .. " code:" .. n, "vendor")
        end
    end
end
for _, file in ipairs({"adibayu_tiling", "adibayu_bindings", "adibayu_media_key", "bindings/utilities"}) do
    dofile(base .. file .. ".lua")
end
local count, kept = 0, 0
for _, v in pairs(map) do
    if v == "vendor" then kept = kept + 1 else count = count + 1 end
end
assert(count == 111 and kept == 15)
assert(type(map[forward]) == "function" and second[forward][1] == "bring_to_top")
assert(map[backward][1] == "alter_zorder" and map[backward][2].mode == "bottom")
assert(type(second[backward]) == "function")
for n = 10, 19 do
    for _, mods in ipairs({"SUPER", "SUPER SHIFT", "SUPER CTRL"}) do
        assert(not map[key(mods .. " code:" .. n)])
        assert(map[key(mods .. " " .. (n - 9) % 10)])
    end
end
for _, chord in ipairs({"CTRL O", "CTRL ALT Left", "CTRL ALT Right", "CTRL SHIFT ALT Left", "CTRL SHIFT ALT Right"}) do
    assert(not map[key(chord)])
end
assert(map[key("SUPER ALT V")].panel == "omarchy.clipboard")
assert(map[key("SUPER E")][2] == "uwsm app -- folio.desktop")
assert(map[key("SUPER ALT B")][2] == "firefox --private-window")
local toggle = map[key("SUPER T")]
toggle()
assert(#events == 3 and events[2][2].x == 1280 and events[2][2].y == 720 and events[3][1] == "center")
toggle()
assert(#events == 4 and not window.floating)
window = nil
toggle()
assert(#events == 4)
submap = "winedit"
local right = map[key("RIGHT")][2]
assert(right.x == 10 and right.y == 0)
print("PASS: 111 personal shortcuts including both ordered Tab pairs, 29 reclaimed, 15 numeric vendor binds kept")
