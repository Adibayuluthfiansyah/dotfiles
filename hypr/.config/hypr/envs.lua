-- envs.lua — personal & hardware overrides layered over /usr/share/omarchy/default/hypr/envs.lua
-- NOTE: env changes require a Hyprland RESTART (not just reload).

-- Cursor (stock Omarchy sets 24)
hl.env("XCURSOR_SIZE", "28")
hl.env("HYPRCURSOR_SIZE", "28")
hl.env("XCURSOR_THEME", "Vimix-cursors")

-- Hybrid Intel+NVIDIA: force Intel VA-API for video decode (overrides default/hypr/nvidia.lua)
hl.env("LIBVA_DRIVER_NAME", "iHD")

-- SDL Wayland backend (not set by stock envs.lua)
hl.env("SDL_VIDEODRIVER", "wayland")
