# Desktop architecture and dependencies

## Configuration ownership

Omarchy's bootstrap resolves generated state, personal configuration and vendor modules in that order. [hyprland.lua](../hypr/.config/hypr/hyprland.lua) keeps the core Omarchy bindings while opting out of preinstalled app bindings and stock gestures. It loads monitor, input, binding, appearance and autostart placeholders, then vendor toggles, the Obsidian profiles and personal modules. Keep the placeholder files even when their only content is comments.

The compositor applies `cinematic` from [Liquid Glass](../hypr/.config/hypr/obsidian/liquid_glass.lua). It reads the current palette on configuration load. Gaps are 8/13, rounding is 13 and the blur uses two passes at size 7. The floating Kitty rule and the main Folio opacity rule are separate from the vendor chooser and preview rules. Passive legacy layer matchers remain for optional overlays.

The custom bar uses [shell.json](../omarchy/.config/omarchy/shell.json) and [shell.toml](../omarchy/.config/omarchy/shell.toml). User style overrides the rendered theme. The capsule flattens the three center sections for drawing and retains the tray section in the public layout. Its Solar indicator shows 1–5 plus occupied workspaces up to 10. Check placement and drag behavior when adding new center or tray items. The separate [fork notes](../omarchy/.config/omarchy/plugins/adibayu.bar/README.md) retain historical API context.

### Floating dock

[Liquid Dock](../omarchy/.config/omarchy/plugins/adibayu.glass-shelf/) is a local clone of `omarchy.dock`. The shell loads it as a service under `adibayu.glass-shelf`. The `first-app` setting keeps the dock visible on empty workspaces. On an occupied workspace, move the pointer to the screen edge to show it. The `glassy` background uses the shell palette. Hovering magnifies nearby icons while the click targets stay in place.

The dock uses native icons and the Omarchy pin list. The checkout leaves the default pins to Omarchy. Inspect the current settings with `omarchy-dock visibility`, `omarchy-dock background` and `omarchy-dock pinned`.

## Dependencies and origins

| Scope | Components |
| --- | --- |
| Required base | [Omarchy](https://github.com/omacom/omarchy) 4.6.1-1 with its packaged Quickshell, UWSM, Qt 6, portal backends and session services. [Hyprland](https://github.com/hyprwm/Hyprland) 0.57.2-12.1 with Lua support. |
| Deployment and scripts | GNU Stow 2.4.1, Git, Bash, coreutils, jq, hyprctl, Python 3.11+ with Linux pidfd support, Gum and Kitty for process confirmation |
| Terminal workflow | Fish, Kitty, Alacritty, Tmux, FiraCode Nerd Font, Fastfetch, FZF, Zoxide, ripgrep, fd, eza, Bat, Lazygit and wl-clipboard |
| Desktop applications | Folio 0.8.7-1, Omaview, MPV, GNOME Papers, Chromium, Firefox, Neovim, xdg-terminal-exec and GTK fallback |
| Appearance | Vimix-cursors, Yaru-wartybrown, QtEngine, Olympus, the six configured personal shell plugins, Sunset, Python and GSettings. The wallpaper hook uses socat with the owe daemon. |
| Development | Independent Neovim setup, Mise, Docker and project-specific runtimes. Account routing stays private. |
| Optional | Hyprglass, vim-tmux-navigator, Yazi, Waydroid, Rails and Foot. Matugen is only a manual CLI fallback. |
| Hardware | The source laptop uses hybrid graphics, iHD video acceleration, a 1.2 scale fallback, XWayland zero scaling and a 28-pixel cursor. Review these before linking on another machine. |

| External component | Recorded revision |
| --- | --- |
| [Olympus](https://github.com/Jxanpi/omarchy-olympus-theme) | `8872fc00a37d644f324f02d7c3a2950af8123ef6` |
| [Hyprglass](https://github.com/hyprnux/hyprglass) | `11c0dd6a3f8ce7ecfb22471a67931244b24ce367`, local 1.3.0 build |
| [vim-tmux-navigator](https://github.com/christoomey/vim-tmux-navigator) | `e41c431a0c7b7388ae7ba341f01a0d217eb3a432` |

These revisions identify the original inputs. The native plugin is not bundled. Its build may differ even when the source revision matches. [hyprglass.lua](../hypr/.config/hypr/hyprglass.lua) requires both Hyprland binaries and the plugin to match the reviewed hashes before autoloading. A local absolute `HYPRGLASS_PATH` can point to the matching artifact before session start. Use a simple path without spaces. A mismatch skips autoload. Never update pins solely to silence a mismatch.

## Palette pipeline

1. Olympus supplies the palette and `07-rubens-phaeton.webp`. Omarchy renders `~/.local/state/omarchy/current/theme/` and selects the current background.
2. Kitty imports generated colors, then personal cursor motion. Alacritty imports its own generated TOML. Both use FiraCode Nerd Font at size 9 and CSI-u mappings.
3. The tracked `55-fish-palette` hook writes `m1-prompt.colors`. Fish's native prompt uses this palette and Git status. Interactive sessions initialize Mise, Zoxide and FZF when present.
4. Sunset uses four Volumetric plates and one Crest template. Its ANSI output shares the standard Fastfetch plate. The five Fastfetch files and Tmux theme are intentionally tracked. Theme changes can change all six. When a file differs from the private manifest, review the edit before progressing.
5. Optional hooks refresh owe and align GTK and Qt icons for Olympus. Review their effects before enabling. Omarchy handles locking, idle timers and notifications. The personal clipboard plugin replaces the stock panel. The configured 150/300 second screensaver/lock timers are subject to session toggles and inhibitors.

## Application defaults

The terminal preference is Kitty, Alacritty, then Foot. The browser dispatcher skips its own desktop ID and resolves Chromium. Plain text uses the Omarchy editor dispatcher with Neovim selected. The file chooser prefers Folio and falls back to GTK. PNG, JPEG, GIF, WebP, BMP and TIFF use Omaview. Video uses MPV and PDF uses Papers.

## Historical material

[Hyprlang](../archive/hyprlang/) preserves the former .conf chain, including old idle and lock settings. The [migration notes](../hypr/.config/hypr/MIGRATION_PLAN_lua.md) describe the earlier staging period. Names ending in .bak can be symlinks to current data. The [Aether inventory](../archive/aether-links.tsv) records the 89 former shader link names and targets. Aether 5.1.0-1 on the source machine provides none of those assets. Only recreate a link if its target is restored and a specific consumer needs it. Waybar remains a separate reference package for the Quattro transition. Keep the legacy dock and Matugen scripts inactive.
