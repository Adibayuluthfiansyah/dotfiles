-- Exact build pin. A missing file or changed ABI skips autoload.
local function loadPinnedGlass()
    if os.getenv("HYPRGLASS_SKIP_VERSION_CHECK") then return end
    local stat = assert(io.open("/proc/self/stat", "r"))
    local pid = stat:read("*n")
    stat:close()
    local plugin = os.getenv("HYPRGLASS_PATH") or
        (os.getenv("HOME") .. "/.local/state/morn1ngst4r/glass-06-7byNqFmO/hyprglass.so")
    if not plugin:match("^/[%w_./%-]+$") then return end
    local check = assert(io.popen("/usr/bin/sha256sum /proc/" .. pid .. "/exe /usr/bin/Hyprland " .. plugin .. " 2>/dev/null && echo PASS"))
    local running, installed, binary = check:read("*l", "*l", "*l")
    local ok = check:read("*l") == "PASS"
    check:close()
    local pin = "f6acb61b76ed051f023435a11a304596669b5baa7f2e0894d50f4b8c7ae14749"
    if ok and running and installed and binary and running:sub(1,64) == pin
        and installed:sub(1,64) == pin and binary:sub(1,64) == "c66c61e4b45225e1585b71ca1aa2db8bcd0199db22120d75c5e4fdae6153f826" then
        hl.plugin.load(plugin)
    end
end
pcall(loadPinnedGlass)
if hl.plugin.hyprglass then
    local hg = hl.plugin.hyprglass

    local function readGlassTheme()
        local palette = {}
        local f = io.open((os.getenv("HOME") or "") .. "/.local/state/omarchy/current/theme/colors.toml", "r")
        if f then
            for line in f:lines() do
                local key, val = line:match([=[^%s*([%w_]+)%s*=%s*["']#?([%w]+)["']]=])
                if key then palette[key] = val end
            end
            f:close()
        end
        local bg = palette.background or palette.color0 or "161616"
        if not bg:match("^%x%x%x%x%x%x$") then bg = "161616" end
        local rgb = tonumber(bg, 16)
        local mode = (palette.mode == "light" or palette.theme_type == "light") and "light" or "dark"
        return {
            mode = mode,
            window_tint = rgb * 256 + 0x14,
            bar_tint = rgb * 256 + 0x08,
        }
    end

    local glass = readGlassTheme()

    hg.config({
        default_theme = glass.mode,
        default_preset = "macglass",
        manage_window_blur = true,

        layers = { enabled = true },
    })

    local mac_variant = {
        refraction_strength = 0.42,
        chromatic_aberration = 0.14,
        fresnel_strength = 0.52,
        specular_strength = 0.68,
        edge_thickness = 0.072,
        brightness = glass.mode == "light" and 1.02 or 0.88,
        tint_color = glass.window_tint,
    }
    hg.preset("macglass", {
        glass_opacity = 0.82,
        blur_strength = 1.25,
        blur_iterations = 3,
        dark = mac_variant,
        light = mac_variant,
    })

    local bar_variant = {
        refraction_strength = 0.15,
        chromatic_aberration = 0.1,
        fresnel_strength = 0.15,
        specular_strength = 0.25,
        brightness = 0.98,
        tint_color = glass.bar_tint,
    }
    hg.preset("waybar_glass", {
        glass_opacity = 0.88,
        blur_strength = 0.5,
        blur_iterations = 2,
        dark = bar_variant,
        light = bar_variant,
    })

    hg.layer("omarchy-bar", { preset = "waybar_glass", mask_threshold = 0.005 })
    -- Keep the original allowlist. An empty one would enable glass on every layer.
    hg.layer("omarchy-bar", { exclude = true })
end
