# MORN1NGST4R · Obsidian Blade

A personal Arch Linux desktop built on Omarchy, Hyprland Lua and Quickshell.

![Obsidian Blade desktop with a floating glass bar](assets/demo/desktop.png)

[Restore guide](docs/restore.md) · [Keyboard shortcuts](docs/keys.md) · [Appearance and dependencies](docs/desktop.md)

## Desktop preview

| Floating bar and Solar workspace indicator | Fish, Kitty and Tmux |
| --- | --- |
| ![Bar transitions](assets/demo/bar.gif) | ![Terminal with adaptive Fastfetch](assets/demo/terminal.png) |

<details>
<summary>Developer toolkit preview</summary>

![File picker, previews and Lazygit](assets/demo/toolkit.gif)

</details>

These captures predate the December 2026 Omarchy upgrade. Widget placement and details may differ from the current checkout.

## About

I use ten global workspaces and named scratchpads. The Solar indicator follows the active workspace along the floating bar. The dock shows native icons and hover labels. On occupied workspaces, move the pointer to the bottom edge to reveal it.

A quick Alt + Tab switches windows immediately. Hold Alt after pressing Tab to see the switcher. This layout swaps Alt and Super, so use the physical Windows key for Alt.

Fastfetch uses the Editorial System typography layout alongside the Volumetric Orbit planet, showing live Terminal, Shell, Memory, Root, CPU, and dual-GPU telemetry. Sunset generates the terminal colors from the Omarchy palette. The desktop keeps Omarchy’s native lock screen and screensaver artwork. The optional Orbit screensaver plugin is disabled independently of Fastfetch.

## Tested environment

| Component | Local baseline |
| --- | --- |
| Desktop | Omarchy 4.6.1-1 · Hyprland 0.57.2-12.1 · Omarchy Shell |
| Display | 1920×1080 at 165 Hz · scale 1.2 · hybrid graphics |
| Theme | Olympus · cinematic · optional Hyprglass 1.3.0 |
| Terminal | Kitty 0.51.1 · Alacritty 0.17.0 · Fish 4.9.3 · Tmux 3.8 · Fastfetch 2.72.0 |
| Editor | [Neovim Event Horizon V4](https://github.com/Adibayuluthfiansyah/nvim-config), maintained independently |

This is a record of the source machine. Deployment and recovery were simulated in temporary homes. A fresh installation and interactive validation on different hardware remain separate tests.

## Repository layout

| Path | Ownership |
| --- | --- |
| `hypr/` | Lua entry point, Obsidian modules, input, window rules and helpers |
| `omarchy/` | Shell plugins and layout, Kitty template and Fish palette hook |
| `fish/` · `kitty/` · `tmux/` | Native prompt, cursor motion, keymaps and session picker |
| `fastfetch/` · `tmux/.config/tmux/conf/theme.conf` | Six tracked outputs managed by Sunset |
| `bat/` · `lazygit/` | CLI preferences |
| `templates/` | Reviewable local settings for Kitty, Alacritty, XDG and theme hooks |
| `tools/sunset/` | Generator and artwork templates, with a private manifest created at restore time |
| `tests/` | Offline workspace and binding checks |
| `archive/` · `waybar/` | Historical Hyprlang configuration, Aether link inventory and retired Waybar package |

## Installation

Read the [restore guide](docs/restore.md) before linking anything. Back up both your existing files and the targets of any symlinks. From the checkout, preview only the packages you intend to use.

```bash
stow --no-folding --simulate --verbose --target="$HOME" hypr fish tmux fastfetch kitty bat lazygit
stow --simulate --verbose --target="$HOME" omarchy
```

Follow the [Omarchy linking steps](docs/restore.md#link-the-omarchy-shell) to keep each plugin directory intact. The supplied [shell configuration](omarchy/.config/omarchy/shell.json) uses eight [personal plugins](omarchy/.config/omarchy/plugins/).

| Surface | Plugin |
| --- | --- |
| Floating Tahoe glass bar and 3D Solar Lens | `adibayu.bar`, `adibayu.workspaces` |
| Quick controls | `adibayu.controls` |
| Dock and app grid | `adibayu.glass-shelf` |
| Window switcher | `adibayu.switcher` |
| Clipboard history | `adibayu.clipboard` |
| Liquid Glass notifications | `adibayu.notifications` |
| Liquid Glass volume, brightness & mic OSD | `adibayu.osd` |

Keep the stock dock, clipboard, notifications, and OSD plugins disabled while their personal replacements are enabled.

Resolve every conflict first. Linking a package changes live desktop configuration. Treat `templates/`, `tools/`, `archive/` and `waybar/` separately. The native plugin, Olympus, Neovim and personal account settings live outside this repository.

## Everyday controls

The table uses logical modifier names. Physical Alt sends Super, and the Windows key sends Alt.

| Shortcut | Action |
| --- | --- |
| Super + Return / Super + Shift + Return | Kitty / Alacritty in the current directory |
| Super + E / N / B | Folio / Neovim / Chromium through the browser dispatcher |
| Super + W / Z | Network / Bluetooth |
| Super + X | Edit the active window with the arrow keys |
| Alt + Tab / Alt + Shift + Tab | Next / previous window |
| Super + Alt + V | Clipboard history |
| Super + 1…0 | Focus global workspace 1–10 |
| Super + Ctrl + 1…0 | Move the regular workspace's windows to 1–10 |
| Ctrl + Space, then s | Tmux session and project picker |

The [full key map](docs/keys.md) includes all personal bindings, scratchpads, gestures and inherited media controls. See the [desktop guide](docs/desktop.md) for the theme pipeline, hardware settings and application defaults.

## Checks

Run the read-only health check or individual offline tests from the repository root.

```bash
./tests/health-check.sh
lua tests/bindings.lua
lua tests/obsidian.lua
python3 -B tests/move-workspace.py
```

The binding test checks 111 personal shortcuts, including the action order for both Alt + Tab combinations. `tests/obsidian.lua` verifies monitor/env hygiene, dynamic theme resolution across all three profiles (`cinematic`, `balanced`, `lightweight`), browser opacity rules, layer blur rules, and missing/malformed/light palette fallbacks. The workspace test uses a mock Hyprland socket client. See the [shell checks](docs/restore.md#check-the-shell-plugins) for live verification.

## Maintenance and privacy

Review the working tree before and after upgrades or theme changes. Stow links allow personal tools and Omarchy migrations to update tracked files directly. Keep authentication, clipboard history, shell state, private wrappers and generated account dispatchers outside Git. Review screenshots and commit history before sharing a fork.

## Credits and license

Built on [GNU Stow](https://www.gnu.org/software/stow/), [Omarchy](https://omarchy.org/), [Hyprland](https://hypr.land/), [Quickshell](https://quickshell.outfoxxed.me/), [Fish](https://fishshell.com/), [Tmux](https://github.com/tmux/tmux), [Fastfetch](https://github.com/fastfetch-cli/fastfetch), [Kitty](https://sw.kovidgoyal.net/kitty/), and [vim-tmux-navigator](https://github.com/christoomey/vim-tmux-navigator).

The bar, workspace widget, dock and clipboard manager include code derived from [Omarchy](https://github.com/omacom/omarchy/tree/v4.6.1/shell/plugins). See the [upstream MIT notice](docs/licenses/omarchy.txt). [Olympus](https://github.com/Jxanpi/omarchy-olympus-theme) and [Hyprglass](https://github.com/hyprnux/hyprglass) are separate projects. This repository declares no separate license. Check upstream terms before redistributing code, fonts, artwork or recordings.
