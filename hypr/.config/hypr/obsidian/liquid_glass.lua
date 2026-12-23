-- Obsidian Liquid Glass. The cinematic profile follows Omarchy.
local M = {}

-- Read the active Omarchy palette once per config reload. No shell command or palette polling.
local function frame()
  local palette = {}
  local f = io.open(os.getenv("HOME") .. "/.local/state/omarchy/current/theme/colors.toml", "r")
  if f then
    for line in f:lines() do
      local key, hex = line:match([=[^%s*([%w_]+)%s*=%s*["']#?(%x%x%x%x%x%x)["']]=])
      if key then palette[key] = hex end
    end
    f:close()
  end

  local function rgb(hex)
    return { tonumber(hex:sub(1,2),16), tonumber(hex:sub(3,4),16), tonumber(hex:sub(5,6),16) }
  end
  local function mix(a, b, t)
    local out = {}
    for i = 1, 3 do out[i] = math.floor(a[i] + (b[i] - a[i]) * t + .5) end
    return out
  end
  local function rgba(c, opacity)
    return ("rgba(%02x%02x%02x%02x)"):format(c[1], c[2], c[3], opacity)
  end
  local function linear(v)
    return v <= 10 and v / 3294.6 or ((v / 255 + .055) / 1.055) ^ 2.4
  end
  local function luma(c)
    return .2126 * linear(c[1]) + .7152 * linear(c[2]) + .0722 * linear(c[3])
  end

  local bg = rgb(palette.background or palette.color0 or "161616")
  local fg = rgb(palette.foreground or palette.color7 or "dddddd")
  local accent = rgb(palette.accent or palette.color6 or palette.foreground or "ababab")
  local ground = luma(bg) + .05
  local light = ground > math.sqrt(.0525)
  local black, white = rgb("000000"), rgb("ffffff")
  local pole = light and black or white
  -- Keep the body of the active edge visible on low-contrast themes.
  for step = 0, 20 do
    local c = mix(accent, pole, step / 20)
    local ratio = (luma(c) + .05) / ground
    if math.max(ratio, 1 / ratio) >= 4 then accent = c; break end
  end
  local glint = mix(accent, white, light and .065 or .26)
  local chroma = mix(accent, fg, light and .12 or .18)
  local edge = mix(bg, accent, light and .64 or .52)
  local shade = mix(black, accent, .11)
  local group_active = mix(bg, accent, light and .16 or .14)
  local group_inactive = mix(bg, light and white or black, .22)
  local group_text_inactive = mix(bg, fg, .62)
  return {
    light = light,
    bg_solid = rgba(bg, 255),
    active = { colors = {
      rgba(accent, 224), rgba(glint, 255), rgba(chroma, 232),
      rgba(edge, 186), rgba(edge, 198), rgba(accent, 226),
    }, angle = 45 },
    active_simple = { colors = {
      rgba(glint, 238), rgba(accent, 221), rgba(edge, 204),
    }, angle = 45 },
    inactive = rgba(mix(bg, fg, light and .34 or .28), 136),
    glow = rgba(accent, light and 24 or 40),
    glow_balanced = { colors = { rgba(accent, light and 32 or 54), rgba(edge, light and 16 or 28) }, angle = 45 },
    glow_inactive_soft = rgba(bg, 16),
    shadow = rgba(shade, light and 78 or 138),
    shadow_balanced = { colors = { rgba(shade, light and 96 or 176), rgba(black, light and 64 or 136) }, angle = 45 },
    ambient = rgba(black, light and 35 or 66),
    group_active = rgba(group_active, 212),
    group_inactive = rgba(group_inactive, 145),
    group_text = ("rgb(%02x%02x%02x)"):format(fg[1], fg[2], fg[3]),
    group_text_inactive = rgba(group_text_inactive, 170),
  }
end

local rim = frame()

M.profiles = {
  cinematic = {
    gaps_in = 8,
    gaps_out = 13,
    blur_passes = 2,
    blur_size = 7,
    glow_enabled = true,
    glow_range = 8,
    glow_color = rim.glow,
    glow_inactive = "rgba(00000000)",
    shadow_range = 25,
    shadow_color = rim.shadow,
    shadow_inactive = rim.ambient,
    active_border = rim.active,
    inactive_border = rim.inactive,
    rounding = 13,
    rounding_power = 3.0,
    shadow_offset = "0 6",
    border_speed = 2.6,
    borderangle_speed = 16.0,
    borderangle_style = "once",
    borderangle_curve = "rimSweep",
    glow_speed = 2.4,
    shadow_speed = 2.8,
    focus_curve = "crispOut",
    motion_blur = false,
    reduced_motion = false,
  },

  -- ALTERNATIVE: Event-driven focus pulse + 1x sheen sweep (0 continuous idle redraw)
  balanced = {
    gaps_in = 8,
    gaps_out = 13,
    blur_passes = 2,
    blur_size = 7,
    glow_enabled = true,
    glow_range = 12,
    glow_color = rim.glow_balanced,
    glow_inactive = rim.glow_inactive_soft,
    shadow_range = 34,
    shadow_color = rim.shadow_balanced,
    shadow_inactive = rim.ambient,
    active_border = rim.active,
    inactive_border = rim.inactive,
    rounding = 13,
    rounding_power = 3.0,
    border_speed = 5.0,
    borderangle_speed = 9.0,
    borderangle_style = "once",
    glow_speed = 5.5,
    glowangle_speed = 10.0,
    glowangle_style = "once",
    shadowangle_speed = 10.0,
    shadowangle_style = "once",
    motion_blur = false,
    reduced_motion = false,
  },

  -- ALTERNATIVE: Hemat baterai (1 blur pass, crisp focus settle, tanpa angle/loop)
  lightweight = {
    gaps_in = 7,
    gaps_out = 12,
    blur_passes = 1,
    blur_size = 6,
    glow_enabled = true,
    glow_range = 8,
    glow_color = rim.glow,
    glow_inactive = "rgba(00000000)",
    shadow_range = 22,
    shadow_color = rim.shadow,
    shadow_inactive = rim.ambient,
    active_border = rim.active_simple,
    inactive_border = rim.inactive,
    rounding = 13,
    rounding_power = 3.0,
    border_speed = 3.8,
    borderangle_speed = 0,
    borderangle_style = nil,
    glow_speed = 3.8,
    glowangle_speed = 0,
    glowangle_style = nil,
    shadowangle_speed = 0,
    shadowangle_style = nil,
    motion_blur = false,
    reduced_motion = true,
  },
}

function M.apply(profile_name)
  local active_name = profile_name or "cinematic"
  local p = M.profiles[active_name] or M.profiles.cinematic

  hl.config({
    general = {
      gaps_in = p.gaps_in,
      gaps_out = p.gaps_out,
      border_size = 2,
      resize_on_border = true,
      extend_border_grab_area = 15,
      allow_tearing = false,
      layout = "dwindle",
      col = {
        active_border = p.active_border,
        inactive_border = p.inactive_border,
      },
    },

    group = {
      col = {
        border_active = p.active_border,
        border_inactive = p.inactive_border,
      },
      groupbar = {
        font_size = 10,
        font_family = "Inter",
        font_weight_active = "bold",
        font_weight_inactive = "normal",
        indicator_height = 0,
        indicator_gap = 5,
        height = 20,
        gaps_in = 6,
        gaps_out = 0,
        text_color = rim.group_text,
        text_color_inactive = rim.group_text_inactive,
        col = {
          active = rim.group_active,
          inactive = rim.group_inactive,
        },
        gradients = true,
        gradient_rounding = 10,
        gradient_round_only_edges = false,
      },
    },

    decoration = {
      rounding = p.rounding or 10,
      rounding_power = p.rounding_power or 3.5,
      active_opacity = 0.95,
      inactive_opacity = 0.85,
      fullscreen_opacity = 1.0,
      dim_inactive = true,
      dim_strength = 0.05,

      blur = {
        enabled = true,
        size = p.blur_size,
        passes = p.blur_passes,
        contrast = 1.14,
        brightness = 0.87,
        vibrancy = 0.24,
        vibrancy_darkness = 0.12,
        noise = 0.022,
        xray = false,
        ignore_opacity = true,
        new_optimizations = true,
        popups = true,
      },

      glow = {
        enabled = p.glow_enabled,
        range = p.glow_range,
        render_power = 3,
        color = p.glow_color,
        color_inactive = p.glow_inactive,
      },

      shadow = {
        enabled = true,
        range = p.shadow_range,
        render_power = 3,
        sharp = false,
        offset = p.shadow_offset or "0 7",
        scale = 1.0,
        color = p.shadow_color,
        color_inactive = p.shadow_inactive,
      },

      motion_blur = {
        enabled = p.motion_blur,
        samples = p.motion_blur and 4 or 1,
      },
    },

    dwindle = {
      preserve_split = true,
      force_split = 2,
      smart_split = false,
      smart_resizing = true,
    },

    master = {
      new_status = "master",
      new_on_top = true,
      mfact = 0.55,
    },

    misc = {
      disable_hyprland_logo = true,
      disable_splash_rendering = true,
      vrr = 1,
      mouse_move_enables_dpms = true,
      key_press_enables_dpms = true,
      animate_manual_resizes = not p.reduced_motion,
      animate_mouse_windowdragging = not p.reduced_motion,
      enable_swallow = true,
      swallow_regex = "(foot|kitty|alacritty|Alacritty)",
      allow_session_lock_restore = true,
      session_lock_xray = true,
      initial_workspace_tracking = false,
      focus_on_activate = true,
      background_color = rim.bg_solid,
    },

    cursor = {
      no_warps = false,
      hide_on_key_press = true,
      hide_on_touch = true,
    },

    animations = { enabled = true },
  })

  -- Curves
  -- One pass with a gentle start and finish, no easing overshoot.
  hl.curve("rimSweep", { type = "bezier", points = { { 0.36, 0.05 }, { 0.63, 0.97 } } })
  hl.curve("shoreSlide", { type = "bezier", points = { { 0.28, 0.35 }, { 0.59, 1.0 } } })
  hl.curve("obsMain",     { type = "bezier", points = { { 0.18, 1.0 },  { 0.32, 1.0 } } })
  hl.curve("obsIn",       { type = "bezier", points = { { 0.22, 1.04 }, { 0.36, 1.0 } } })
  hl.curve("pulseSettle", { type = "bezier", points = { { 0.18, 1.14 }, { 0.36, 1.0 } } })
  hl.curve("crispOut",    { type = "bezier", points = { { 0.16, 1.0 },  { 0.30, 1.0 } } })
  hl.curve("linear",      { type = "bezier", points = { { 0.0,  0.0 },  { 1.0,  1.0 } } })

  if p.reduced_motion then
    hl.animation({ leaf = "global", enabled = true, speed = 2.0, bezier = "crispOut" })
    hl.animation({ leaf = "windows", enabled = true, speed = 1.8, bezier = "crispOut", style = "popin 96%" })
    hl.animation({ leaf = "windowsIn", enabled = true, speed = 1.8, bezier = "crispOut", style = "popin 96%" })
    hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.5, bezier = "crispOut", style = "popin 96%" })
    hl.animation({ leaf = "windowsMove", enabled = false })
    hl.animation({ leaf = "border", enabled = true, speed = p.border_speed, bezier = "crispOut" })
    hl.animation({ leaf = "borderangle", enabled = false })
    hl.animation({ leaf = "fade", enabled = true, speed = 2.0, bezier = "crispOut" })
    hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.8, bezier = "crispOut" })
    hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.8, bezier = "crispOut" })
    hl.animation({ leaf = "fadeSwitch", enabled = true, speed = 2.0, bezier = "crispOut" })
    hl.animation({ leaf = "fadeGlow", enabled = p.glow_enabled, speed = p.glow_speed, bezier = "crispOut" })
    hl.animation({ leaf = "glowangle", enabled = false })
    hl.animation({ leaf = "fadeShadow", enabled = true, speed = 3.5, bezier = "crispOut" })
    hl.animation({ leaf = "shadowangle", enabled = false })
    hl.animation({ leaf = "layers", enabled = true, speed = 2.0, bezier = "crispOut" })
    hl.animation({ leaf = "layersIn", enabled = true, speed = 2.0, bezier = "crispOut", style = "fade" })
    hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "crispOut", style = "fade" })
    hl.animation({ leaf = "workspaces", enabled = true, speed = 2.0, bezier = "crispOut", style = "fade" })
    hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 2.0, bezier = "crispOut", style = "fade" })
  else
    hl.animation({ leaf = "global", enabled = true, speed = 4.0, bezier = "obsMain" })
    hl.animation({ leaf = "windows", enabled = true, speed = 4.0, bezier = "obsMain", style = "slide" })
    hl.animation({ leaf = "windowsIn", enabled = true, speed = 3.1, bezier = "obsIn", style = "popin 95%" })
    hl.animation({ leaf = "windowsOut", enabled = true, speed = 2.3, bezier = "obsMain", style = "popin 97%" })
    hl.animation({ leaf = "windowsMove", enabled = true, speed = 4.0, bezier = "obsMain", style = "slide" })
    hl.animation({ leaf = "border", enabled = true, speed = p.border_speed, bezier = p.focus_curve or "pulseSettle" })
    hl.animation({
      leaf = "borderangle",
      enabled = p.borderangle_style ~= nil,
      speed = p.borderangle_speed,
      bezier = p.borderangle_curve or (p.borderangle_style == "loop" and "linear" or "pulseSettle"),
      style = p.borderangle_style,
    })
    hl.animation({ leaf = "fade", enabled = true, speed = 3.0, bezier = "obsMain" })
    hl.animation({ leaf = "fadeIn", enabled = true, speed = 2.5, bezier = "obsMain" })
    hl.animation({ leaf = "fadeOut", enabled = true, speed = 2.5, bezier = "obsMain" })
    hl.animation({ leaf = "fadeSwitch", enabled = true, speed = 3.2, bezier = "obsMain" })
    hl.animation({ leaf = "fadeGlow", enabled = p.glow_enabled, speed = p.glow_speed, bezier = p.focus_curve or "pulseSettle" })
    hl.animation({
      leaf = "glowangle",
      enabled = p.glow_enabled and p.glowangle_style ~= nil,
      speed = p.glowangle_speed,
      bezier = p.glowangle_style == "loop" and "linear" or "pulseSettle",
      style = p.glowangle_style,
    })
    hl.animation({ leaf = "fadeShadow", enabled = true, speed = p.shadow_speed or 5.5, bezier = "obsMain" })
    hl.animation({
      leaf = "shadowangle",
      enabled = p.shadowangle_style ~= nil,
      speed = p.shadowangle_speed,
      bezier = "obsMain",
      style = p.shadowangle_style,
    })
    hl.animation({ leaf = "layers", enabled = true, speed = 3.2, bezier = "obsMain" })
    hl.animation({ leaf = "layersIn", enabled = true, speed = 3.2, bezier = "obsMain", style = "fade" })
    hl.animation({ leaf = "layersOut", enabled = true, speed = 2.0, bezier = "crispOut", style = "fade" })
    hl.animation({ leaf = "workspaces", enabled = true, speed = 3.2, bezier = "shoreSlide", style = "slide" })
    hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3.5, bezier = "obsMain", style = "slidevert" })
  end

  -- Move the glint across the existing gradient, then park it between passes.
  if active_name == "cinematic" then
    local base = p.active_border
    local function lightAt(i)
      local colors = {table.unpack(base.colors)}
      colors[2], colors[i] = colors[1], colors[2]
      return {colors = colors, angle = base.angle}
    end
    local steps = {lightAt(3), lightAt(4), lightAt(5), base}
    local timer
    local sweeping = false
    local function sweep()
      if sweeping then return end
      local w = hl.get_active_window()
      local monitor = hl.get_active_monitor()
      if not w or w.fullscreen ~= 0 or not monitor or not monitor.dpms_status then return end

      sweeping = true
      local shifted = false
      for i, gradient in ipairs(steps) do
        hl.timer(function()
          if i == #steps then
            sweeping = false
            if not shifted then return end
          else
            local cur = hl.get_active_window()
            if not cur or cur.fullscreen ~= 0 then return end
            shifted = true
          end
          hl.config({general = {col = {active_border = gradient}}})
        end, {timeout = 420 * i, type = "oneshot"})
      end
    end

    hl.on("window.active", function()
      -- One clock for all windows. Focus changes cannot restart the sweep.
      if timer then return end
      timer = hl.timer(sweep, {timeout = 15000, type = "repeat"})
      sweep()
    end)
  end

  -- Layer blur rules (active Omarchy 4.6 & Tahoe glass overlay surfaces)
  hl.layer_rule({ name = "obsidian-blur-omarchy-bar", match = { namespace = "omarchy-bar" }, blur = true, ignore_alpha = 0.20, blur_popups = true })
  hl.layer_rule({ name = "obsidian-blur-omarchy-notifications", match = { namespace = "omarchy-notifications" }, blur = true, ignore_alpha = 0.18 })
  hl.layer_rule({ name = "obsidian-blur-omarchy-osd", match = { namespace = "omarchy-osd" }, blur = true, ignore_alpha = 0.18 })
  hl.layer_rule({ name = "obsidian-blur-adibayu-switcher", match = { namespace = "adibayu-switcher" }, blur = true, ignore_alpha = 0.15 })
  hl.layer_rule({ name = "obsidian-blur-omarchy-clipboard", match = { namespace = "omarchy-clipboard" }, blur = true, ignore_alpha = 0.15 })
  hl.layer_rule({ name = "obsidian-blur-screenshot", match = { namespace = "screenshot" }, blur = true })

  -- Gum terminal confirm palette
  hl.env("GUM_CONFIRM_PROMPT_FOREGROUND", "6")
  hl.env("GUM_CONFIRM_SELECTED_FOREGROUND", "0")
  hl.env("GUM_CONFIRM_SELECTED_BACKGROUND", "2")
  hl.env("GUM_CONFIRM_UNSELECTED_FOREGROUND", "0")
  hl.env("GUM_CONFIRM_UNSELECTED_BACKGROUND", "8")

  return active_name
end

return M
