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

    hg.config({
        default_theme = "dark",
        default_preset = "macglass",
        manage_window_blur = true,

        layers = { enabled = true },
    })

    -- preset = name:macglass, glass_opacity:0.78, blur_strength:1.3, blur_iterations:3
    -- preset = name:macglass:dark, refraction_strength:0.45, ... (:dark → nested table)
    hg.preset("macglass", {
        glass_opacity = 0.78,
        blur_strength = 1.3,
        blur_iterations = 3,
        dark = {
            refraction_strength = 0.45,
            chromatic_aberration = 0.28,
            fresnel_strength = 0.45,
            specular_strength = 0.6,
            edge_thickness = 0.06,
            brightness = 0.86,
            tint_color = 0x22334415,
        },
    })

    -- preset = name:waybar_glass, ... / name:waybar_glass:dark, ...
    hg.preset("waybar_glass", {
        glass_opacity = 0.88,
        blur_strength = 0.5,
        blur_iterations = 2,
        dark = {
            refraction_strength = 0.15,
            chromatic_aberration = 0.1,
            fresnel_strength = 0.15,
            specular_strength = 0.25,
            brightness = 0.98,
            tint_color = 0x22334408,
        },
    })

    hg.layer("omarchy-bar", { preset = "waybar_glass", mask_threshold = 0.005 })
    -- Keep the original allowlist. An empty one would enable glass on every layer.
    hg.layer("omarchy-bar", { exclude = true })
end
