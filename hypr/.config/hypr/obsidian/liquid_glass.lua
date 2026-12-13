-- obsidian/liquid_glass.lua — Obsidian Liquid Glass (Final Production Module)
-- Default permanen: profil "cinematic" (Slow Metallic Shimmer + Subtle Breathing Glow
-- + Luminous Focus Pulse), dengan alternatif "balanced" (event-driven, 0 idle redraw)
-- dan "lightweight" (reduced motion, 1 blur pass).
-- Dipanggil via `require("hypr.obsidian.liquid_glass")` agar `bootstrap.lua`
-- otomatis membersihkan cache Lua pada setiap `hyprctl reload`.
local M = {}

M.profiles = {
  -- DEFAULT: Pantulan cahaya bergerak pelan (shimmer) + breathing glow halus
  -- Optimasi Intel Iris Xe 165 Hz: blur passes = 2 (hemat 1 pass vs 3), motion_blur = false
  cinematic = {
    gaps_in = 8,
    gaps_out = 13,
    blur_passes = 2,
    blur_size = 7,
    glow_enabled = true,
    glow_range = 14,
    glow_color = { colors = { "rgba(92e6e060)", "rgba(24545c30)", "rgba(0c202614)" }, angle = 45 },
    glow_inactive = "rgba(0a181d10)",
    shadow_range = 36,
    shadow_color = { colors = { "rgba(072630d4)", "rgba(00000099)" }, angle = 45 },
    shadow_inactive = "rgba(0000004d)",
    active_border = {
      colors = {
        "rgba(f2fffef8)", -- glacier specular highlight
        "rgba(8ce0daf2)", -- luminous glacier teal
        "rgba(2c636bd4)", -- brushed dark teal-steel
        "rgba(0d1d22dd)", -- obsidian shadow core
        "rgba(7fc9c4e0)", -- counter metallic sheen
      },
      angle = 45,
    },
    inactive_border = "rgba(1c343cbb)",
    border_speed = 5.5,
    borderangle_speed = 92.0,
    borderangle_style = "loop",
    glow_speed = 6.0,
    glowangle_speed = 100.0,
    glowangle_style = "loop",
    shadowangle_speed = 12.0,
    shadowangle_style = "once",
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
    glow_color = { colors = { "rgba(8ce0da54)", "rgba(2b61682a)" }, angle = 45 },
    glow_inactive = "rgba(0a181d10)",
    shadow_range = 34,
    shadow_color = { colors = { "rgba(051c24cc)", "rgba(00000099)" }, angle = 45 },
    shadow_inactive = "rgba(0000004d)",
    active_border = {
      colors = {
        "rgba(ecfffdf5)",
        "rgba(7fc9c4ee)",
        "rgba(2a5860cc)",
        "rgba(0f1f24dd)",
        "rgba(6bb8b4dd)",
      },
      angle = 45,
    },
    inactive_border = "rgba(1d363ebb)",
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
    glow_color = "rgba(7fc9c440)",
    glow_inactive = "rgba(00000000)",
    shadow_range = 22,
    shadow_color = "rgba(020b0ebb)",
    shadow_inactive = "rgba(00000044)",
    active_border = {
      colors = {
        "rgba(e4fcf9ee)",
        "rgba(7fc9c4dd)",
        "rgba(1d3c42cc)",
      },
      angle = 45,
    },
    inactive_border = "rgba(1c333abb)",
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
        text_color = "rgb(e0efec)",
        text_color_inactive = "rgba(a9c0bf90)",
        col = {
          active = "rgba(0b1a1fcc)",
          inactive = "rgba(060f1288)",
        },
        gradients = true,
        gradient_rounding = 10,
        gradient_round_only_edges = false,
      },
    },

    decoration = {
      rounding = 10,
      rounding_power = 3.5,
      active_opacity = 0.95,
      inactive_opacity = 0.85,
      fullscreen_opacity = 1.0,
      dim_inactive = true,
      dim_strength = 0.05,

      blur = {
        enabled = true,
        size = p.blur_size,
        passes = p.blur_passes,
        contrast = 1.12,
        brightness = 0.85,
        vibrancy = 0.20,
        vibrancy_darkness = 0.12,
        noise = 0.028,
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
        offset = "0 7",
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
      special_scale_factor = 0.95,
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
      swallow_regex = "(foot|kitty|allacritty|Alacritty)",
      allow_session_lock_restore = true,
      session_lock_xray = true,
      initial_workspace_tracking = false,
      focus_on_activate = true,
      background_color = "rgba(060f12ff)",
    },

    cursor = {
      no_warps = false,
      hide_on_key_press = true,
      hide_on_touch = true,
    },

    animations = { enabled = true },
  })

  -- Curves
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
    hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.5, bezier = "obsIn", style = "popin 90%" })
    hl.animation({ leaf = "windowsOut", enabled = true, speed = 3.4, bezier = "obsMain", style = "popin 92%" })
    hl.animation({ leaf = "windowsMove", enabled = true, speed = 4.0, bezier = "obsMain", style = "slide" })
    hl.animation({ leaf = "border", enabled = true, speed = p.border_speed, bezier = "pulseSettle" })
    hl.animation({
      leaf = "borderangle",
      enabled = p.borderangle_style ~= nil,
      speed = p.borderangle_speed,
      bezier = p.borderangle_style == "loop" and "linear" or "pulseSettle",
      style = p.borderangle_style,
    })
    hl.animation({ leaf = "fade", enabled = true, speed = 3.0, bezier = "obsMain" })
    hl.animation({ leaf = "fadeIn", enabled = true, speed = 2.5, bezier = "obsMain" })
    hl.animation({ leaf = "fadeOut", enabled = true, speed = 2.5, bezier = "obsMain" })
    hl.animation({ leaf = "fadeSwitch", enabled = true, speed = 3.2, bezier = "obsMain" })
    hl.animation({ leaf = "fadeGlow", enabled = p.glow_enabled, speed = p.glow_speed, bezier = "pulseSettle" })
    hl.animation({
      leaf = "glowangle",
      enabled = p.glow_enabled and p.glowangle_style ~= nil,
      speed = p.glowangle_speed,
      bezier = p.glowangle_style == "loop" and "linear" or "pulseSettle",
      style = p.glowangle_style,
    })
    hl.animation({ leaf = "fadeShadow", enabled = true, speed = 5.5, bezier = "obsMain" })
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
    hl.animation({ leaf = "workspaces", enabled = true, speed = 4.5, bezier = "obsMain", style = "slide" })
    hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3.5, bezier = "obsMain", style = "slidevert" })
  end

  -- Layer blur rules
  hl.layer_rule({ name = "obsidian-blur-rofi", match = { namespace = "rofi" }, blur = true, ignore_alpha = 0.2 })
  hl.layer_rule({ name = "obsidian-blur-walker", match = { namespace = "walker" }, blur = true, ignore_alpha = 0.2 })
  hl.layer_rule({ name = "obsidian-blur-notifications", match = { namespace = "notifications" }, blur = true, ignore_alpha = 0.2 })
  hl.layer_rule({ name = "obsidian-blur-screenshot", match = { namespace = "screenshot" }, blur = true })
  hl.layer_rule({ name = "obsidian-blur-swayosd", match = { namespace = "swayosd" }, blur = true, ignore_alpha = 0.2 })

  -- Gum terminal confirm palette
  hl.env("GUM_CONFIRM_PROMPT_FOREGROUND", "6")
  hl.env("GUM_CONFIRM_SELECTED_FOREGROUND", "0")
  hl.env("GUM_CONFIRM_SELECTED_BACKGROUND", "2")
  hl.env("GUM_CONFIRM_UNSELECTED_FOREGROUND", "0")
  hl.env("GUM_CONFIRM_UNSELECTED_BACKGROUND", "8")

  return active_name
end

return M
