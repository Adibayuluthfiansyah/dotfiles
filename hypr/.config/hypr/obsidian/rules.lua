-- obsidian/rules.lua — Per-app glass, opacity, rounding & workspace rules
-- Mempertahankan seluruh aturan aplikasi eksisting (WhatsApp, Instagram, MEGA,
-- dialog, special workspaces) sekaligus membedakan glass opacity per kategori app.
local M = {}

function M.apply(opts)
  opts = opts or {}
  local float_round = opts.float_rounding or 10

  -- Glass differentiation: active tajam, inactive sedikit lebih transparan
  hl.window_rule({
    name = "obsidian-terminals",
    match = { class = "^(kitty|Alacritty|foot)$" },
    opacity = "0.95 0.86",
  })

  hl.window_rule({
    name = "obsidian-files",
    match = { class = "^(thunar|org.gnome.Nautilus)$" },
    opacity = "0.95 0.88",
  })

  -- Browser tetap nyaris solid agar teks web & video tidak pudar
  hl.window_rule({
    name = "obsidian-browsers",
    match = { class = "^(chromium|firefox|zen|google-chrome)$" },
    opacity = "0.99 0.94",
  })

  -- Floating utility Kitty
  hl.window_rule({ name = "kitty-float-float", match = { class = "^(kitty-float)$" }, float = true })
  hl.window_rule({ name = "kitty-float-size", match = { class = "^(kitty-float)$" }, size = "1100 700" })
  hl.window_rule({ name = "kitty-float-center", match = { class = "^(kitty-float)$" }, center = true })

  -- Webapps & utilities
  hl.window_rule({
    name = "whatsapp-size",
    match = { class = "^(chrome-web.whatsapp.com__-Default|blueberry.py)$" },
    size = "1100 700",
  })
  hl.window_rule({
    name = "webapp-float",
    match = { class = "^(chrome-web.whatsapp.com__-Default|chrome-music.youtube.com__-Default)$" },
    float = true,
  })
  hl.window_rule({
    name = "music-size",
    match = { class = "^(chrome-music.youtube.com__-Default)$" },
    size = "1100 700",
  })
  hl.window_rule({
    name = "insta-float",
    match = { class = "^(chrome-instagram\\.com__-Default|blueberry.py)$" },
    float = true,
  })
  hl.window_rule({
    name = "insta-size",
    match = { class = "^(chrome-instagram\\.com__-Default)$" },
    size = "400 800",
  })
  hl.window_rule({
    name = "insta-center",
    match = { class = "^(chrome-instagram\\.com__-Default)$" },
    center = true,
  })

  -- Dialog & utility windows
  hl.window_rule({
    name = "dialog-float",
    match = { title = "^(Open File|Save File|Preferences|Settings)$" },
    float = true,
  })
  hl.window_rule({
    name = "dialog-center",
    match = { title = "^(Open File|Save File|Preferences|Settings)$" },
    center = true,
  })
  hl.window_rule({
    name = "dialog-size",
    match = { title = "^(Open File|Save File|Preferences|Settings)$" },
    size = "600 500",
  })
  hl.window_rule({
    name = "dialog-opacity",
    match = { title = "^(Open File|Save File|Preferences|Settings)$" },
    opacity = "0.96 0.92",
  })

  -- MEGAsync
  hl.window_rule({ name = "mega-float", match = { class = "^(MEGAsync|MEGA)$" }, float = true })
  hl.window_rule({ name = "mega-center", match = { class = "^(MEGAsync|MEGA)$" }, center = true })
  hl.window_rule({ name = "mega-suppress", match = { class = "^(MEGAsync|MEGA)$" }, suppress_event = "maximize" })
  hl.window_rule({ name = "mega-title-float", match = { title = "^(MEGA.*|Login|Dialog)$" }, float = true })

  -- Special workspaces
  hl.window_rule({
    name = "special-instagram",
    match = { class = "chrome-instagram.com__-Default" },
    workspace = "special:instagram",
  })
  hl.window_rule({
    name = "special-whatsapp",
    match = { class = "^(chrome-web.whatsapp.com__-Default)$" },
    workspace = "special:whatsapp silent",
  })
  hl.window_rule({
    name = "special-waydroid",
    match = { class = "Waydroid" },
    workspace = "special:waydroid silent",
  })

  -- Consistent squircle rounding on floating windows
  hl.window_rule({
    name = "obsidian-float-rounding",
    match = { float = true },
    rounding = float_round,
  })
end

return M
