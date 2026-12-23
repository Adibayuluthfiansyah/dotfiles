-- Regression tests for Obsidian compositor modules, monitors, envs, rules, and hyprglass.
local base = "hypr/.config/hypr/"

local function new_mock()
    local state = { envs = {}, configs = {}, window_rules = {}, layer_rules = {}, monitors = {}, presets = {} }
    hl = {
        env = function(k, v) state.envs[k] = v end,
        config = function(t) table.insert(state.configs, t) end,
        monitor = function(t) table.insert(state.monitors, t) end,
        curve = function() end,
        animation = function() end,
        on = function() end,
        timer = function() return {} end,
        window_rule = function(r) state.window_rules[r.name] = r end,
        layer_rule = function(r) state.layer_rules[r.name] = r end,
        plugin = {
            load = function() end,
            hyprglass = {
                config = function(c) state.hg_config = c end,
                preset = function(name, p) state.presets[name] = p end,
                layer = function() end,
            },
        },
    }
    return state
end

-- 1. monitors.lua must not override GDK_SCALE with invalid "auto"
do
    local s = new_mock()
    dofile(base .. "monitors.lua")
    assert(s.envs["GDK_SCALE"] == nil, "monitors.lua must not set GDK_SCALE=auto")
    assert(#s.monitors == 1 and s.monitors[1].scale == "1.2")
end

-- 2. envs.lua must omit deprecated WLR_NO_HARDWARE_CURSORS and keep hardware/cursor overrides
do
    local s = new_mock()
    dofile(base .. "envs.lua")
    assert(s.envs["WLR_NO_HARDWARE_CURSORS"] == nil, "deprecated WLR_NO_HARDWARE_CURSORS present")
    assert(s.envs["XCURSOR_SIZE"] == "28")
    assert(s.envs["LIBVA_DRIVER_NAME"] == "iHD")
    assert(s.envs["SDL_VIDEODRIVER"] == "wayland")
end

-- 3. rules.lua must match brave-browser and omit dead blueberry.py
do
    local s = new_mock()
    dofile(base .. "obsidian/rules.lua").apply({ float_rounding = 13 })
    local browsers = s.window_rules["obsidian-browsers"].match.class
    assert(browsers:find("brave%-browser", 1), "obsidian-browsers must match brave-browser")
    for name, rule in pairs(s.window_rules) do
        local cls = rule.match and rule.match.class or ""
        assert(not cls:find("blueberry", 1, true), "dead blueberry.py still in rule: " .. name)
    end
end

-- 4. liquid_glass.lua must fix swallow_regex, drop legacy layer rules, and follow active theme across all profiles
do
    local lg = dofile(base .. "obsidian/liquid_glass.lua")
    for _, profile in ipairs({ "cinematic", "balanced", "lightweight" }) do
        local s = new_mock()
        assert(lg.apply(profile) == profile)
        local cfg = s.configs[1]
        assert(cfg.misc.swallow_regex == "(foot|kitty|alacritty|Alacritty)", "swallow_regex typo")
        assert(cfg.misc.background_color ~= "rgba(060f12ff)", "hardcoded background_color leaked")
        assert(cfg.group.groupbar.col.active ~= "rgba(0b1a1fcc)", "hardcoded groupbar active leaked")
        assert(s.layer_rules["obsidian-blur-omarchy-bar"] ~= nil)
        assert(s.layer_rules["obsidian-blur-omarchy-notifications"] ~= nil, "missing notifications layer blur")
        assert(s.layer_rules["obsidian-blur-omarchy-osd"] ~= nil, "missing osd layer blur")
        assert(s.layer_rules["obsidian-blur-rofi"] == nil, "legacy rofi layer rule still present")
        assert(s.layer_rules["obsidian-blur-walker"] == nil, "legacy walker layer rule still present")
    end
end

-- 5. hyprglass.lua must derive tint dynamically (not hardcoded 0x22334415)
do
    local s = new_mock()
    dofile(base .. "hyprglass.lua")
    assert(s.presets["macglass"].dark.tint_color ~= 0x22334415, "hardcoded hyprglass tint leaked")
    assert(s.presets["waybar_glass"].dark.tint_color ~= 0x22334408, "hardcoded waybar_glass tint leaked")
end

-- 6. Isolated fallback fixtures: missing palette, malformed palette, and light palette
do
    local real_open = io.open
    local function fake_file(content)
        if content == nil then return nil end
        local idx = 0
        local lines = {}
        for line in (content .. "\n"):gmatch("(.-)\n") do table.insert(lines, line) end
        return {
            lines = function()
                return function()
                    idx = idx + 1
                    return lines[idx]
                end
            end,
            close = function() end,
        }
    end

    local fixtures = {
        { name = "missing", content = nil, expect_bg = "rgba(161616ff)", expect_mode = "dark" },
        { name = "malformed", content = "not valid toml\nbackground = #ZZZZZZ\naccent = ???", expect_bg = "rgba(161616ff)", expect_mode = "dark" },
        { name = "light", content = 'mode = "light"\nbackground = "#fffcf0"\nforeground = "#100f0f"\naccent = "#205ea6"', expect_bg = "rgba(fffcf0ff)", expect_mode = "light" },
    }

    for _, fx in ipairs(fixtures) do
        io.open = function(path, mode)
            if path:find("colors.toml", 1, true) then return fake_file(fx.content) end
            return real_open(path, mode)
        end
        local s = new_mock()
        local lg = dofile(base .. "obsidian/liquid_glass.lua")
        assert(lg.apply("cinematic") == "cinematic", "fixture failed: " .. fx.name)
        assert(s.configs[1].misc.background_color == fx.expect_bg, "bg mismatch on " .. fx.name)
        dofile(base .. "hyprglass.lua")
        assert(s.hg_config.default_theme == fx.expect_mode, "hyprglass mode mismatch on " .. fx.name)
    end
    io.open = real_open
end

print("PASS: obsidian stability, hardening, theme-consistency, and fallback fixture checks")
