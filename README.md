# MORN1NGST4R

> *My dotfiles. They work on my machine. Good luck on yours.*

![MORN1NGST4R desktop with floating Liquid Glass bar, Hyprland, and terminal stack](assets/demo/desktop.png)

Arch Linux desktop configuration layered on [Omarchy](https://omarchy.org/), [Hyprland](https://hypr.land/), and [Quickshell](https://quickshell.outfoxxed.me/), deployed selectively with [GNU Stow](https://www.gnu.org/software/stow/). Everything adapts to the active Omarchy theme automatically (dark or light) without hardcoding a single palette.

---

### Floating Liquid Glass Bar & Solar Workspaces

![Floating Liquid Glass bar gliding across workspaces](assets/demo/bar.gif)

### Terminal Stack

![Fastfetch ASCII relief, adaptive Fish prompt, Kitty, and Tmux](assets/demo/terminal.png)

### Developer Toolkit

![Developer toolkit: eza tree, fzf with bat preview, and floating Lazygit popup](assets/demo/toolkit.gif)

---

## What Omarchy Owns vs. What This Repo Adds

**Omarchy** handles the base desktop: Hyprland bootstrap and default bindings, the `omarchy-shell` host, theme switching (`omarchy theme set`), launcher, notifications, OSD, lock screen, and standard bar widgets (`clock`, `indicators`, `media`, `weather`, `tray`, `agents`, `bluetooth`, `network`, `audio`, `monitor`, `power`).

**MORN1NGST4R** layers custom visual and terminal pieces on top without touching `/usr/share/omarchy/`:

- **Floating Liquid Glass Bar (`omarchy/`):** A detached rounded capsule bar with native Hyprland backdrop blur, Fresnel rim lighting, subtle top-crown specular highlights, etched group dividers, a custom `MORN1NGST4R` brand mark, and a pure-Bash network speed probe.
- **Solar Workspace Indicator (`adibayu.workspaces`):** An engraved horizon and dry-brush cliffs set inside a recessed glass well. A ringed metallic orb glides between workspaces on an interruptible curve with depth-staggered water reflections.
- **Adaptive Multi-Theme Pipeline (`omarchy/`, `hypr/`):** Bar glass tint, Hyprland window borders, Kitty cursor trails, and Fish prompt/syntax colors all recalculate from the active Omarchy theme on reload or theme switch.
- **Hyprland (`hypr/`):** Modular Lua configuration with three visual profiles (`cinematic` by default, plus `balanced` and `lightweight`) requiring zero third-party Hyprland plugins.
- **Fastfetch (`fastfetch/`):** Pure-ASCII relief artwork paired with live system telemetry. Fish automatically selects from five responsive layouts (`wide`, `standard`, `narrow`, `ansi`, `minimal`) based on terminal width and environment.
- **Fish (`fish/`):** Native Git-aware prompt with live theme-palette syncing, compact single-line fallback for narrow panes, transient history prompts (`❯ `), and `mise` / `zoxide` / `fzf` integration.
- **Kitty (`kitty/`):** Portable `motion.conf` defining smooth cursor blink and trail physics (`Fluid 02` default), with an on-demand `kitty-motion [fluid|subtle|blade|off]` launcher.
- **Tmux (`tmux/`):** Top-centered status bar with no TPM, direct `vim-tmux-navigator` integration, native Wayland/OSC 52 clipboard, an FZF/Zoxide session switcher (`Prefix + s`), and a floating Lazygit popup (`Prefix + g`).
- **CLI Toolkit (`bat/`, `lazygit/`, `fish/`):** `fzf` backed by `fd` and guarded `bat` previews, `eza` directory trees, `fsearch` (`rg` → `fzf` → Neovim), colored `MANPAGER`, and low-overhead `lazygit`.

<details>
<summary><strong>Under the hood: implementation &amp; performance details</strong></summary>

- **Zero idle animation loops:** Quickshell `Canvas` plates (`IndexStrip.qml`) repaint only on resize or palette change; workspace travel (`195ms` `BezierSpline`) moves cached textures declaratively with `QtQuick.Effects.MultiEffect` shadows and no per-frame JavaScript.
- **Bar geometry & compositing:** `Bar.qml` floats `8px` from the top edge and `40px` from the sides (`42px` capsule, `radius: 21`, `exclusiveZone: 50`) paired with Hyprland's `omarchy-bar` blur layer rule (`ignore_alpha = 0.20`).
- **Hyprland Lua hygiene:** Modules live under the `hypr.` namespace (`hypr.obsidian.liquid_glass`, `hypr.obsidian.rules`) so `hyprctl reload` clears Lua's cache cleanly. The default `cinematic` profile uses event-driven `borderangle_style = "once"`, `blur passes = 2`, `gaps 8/13`, and `rounding 13`. `hyprglass.lua` stays inert unless loaded manually.
- **Theme-switch contrast pipeline:** `liquid_glass.lua` reads `~/.local/state/omarchy/current/theme/colors.toml` once per reload. `omarchy/.config/omarchy/hooks/theme-set.d/55-fish-palette` runs on theme switch, checks WCAG contrast against the terminal background, and atomically writes `~/.local/state/omarchy/current/theme/m1-prompt.colors`. `omarchy/.config/omarchy/themed/kitty.conf.tpl` binds Kitty's cursor and `cursor_trail_color` to the theme accent.
- **Low-fork shell & multiplexer:** `fish_prompt.fish` runs a single read-only `git --no-optional-locks status --porcelain=v1 --branch` call and switches to single-line mode below `68` columns; Tmux spawns zero external scripts from its status bar; `netspeed.sh` reads `/proc/net/route` and `/sys/class/net` in pure Bash on a 4-second interval.
- **Responsive Fastfetch breakpoints:** `config-wide.jsonc` (`>= 130` cols), `config.jsonc` (`90–129`), `config-narrow.jsonc` (`63–89`), `config-minimal.jsonc` (`48–62`), and `config-ansi.jsonc` (Tmux/SSH/non-Kitty).
- **Kitty motion profile (`Fluid 02`):** Block cursor, hollow unfocused, `0.68` cubic-bezier blink stopping after 9s, `cursor_trail 1`, `decay 0.16 0.54`, `threshold 0`.

</details>

## Repository Layout

```text
dotfiles/
├── assets/demo/  # Live desktop, bar motion, terminal, and toolkit captures
├── bat/          # Bat syntax and colored man-page config
├── fastfetch/    # Responsive ASCII Fastfetch configs (wide, standard, narrow, ansi, minimal)
├── fish/         # Fish 4.x config, native prompt, syntax colors, aliases, and CLI helpers
├── hypr/         # Hyprland 0.56+ modular Lua config (hypr.obsidian.*, bindings, input, rules)
├── kitty/        # Portable Kitty motion.conf (included from local kitty.conf)
├── lazygit/      # Lazygit config (autoFetch: false, Nerd Font v3)
├── omarchy/      # Quickshell bar (adibayu.bar, adibayu.workspaces), shell.json, theme hook, Kitty template
├── tmux/         # Modular Tmux config (conf/ + FZF/Zoxide session switcher)
└── waybar/       # Retired Waybar archive kept for reference only
```

Neovim lives in its own repository: [Adibayuluthfiansyah/nvim-config](https://github.com/Adibayuluthfiansyah/nvim-config).

## Dependencies

- **Required:** `stow`, `hyprland` (`>= 0.56` for native Lua config), `quickshell` (Omarchy 4.0+ with Qt 6 `QtQuick.Effects`), `fish` (`>= 4.0` for transient prompts), `tmux` (`>= 3.4`; tested on `3.8`), `fastfetch` (`>= 2.0`; tested on `2.70`), `kitty` (`>= 0.40` for `cursor_trail_color`), `python3` (`>= 3.8`, used by `55-fish-palette`), `Inter Display`, and a Nerd Font (`CaskaydiaMono Nerd Font` or `FiraCode Nerd Font`).
- **Recommended:** `fzf` (`>= 0.48`), `zoxide`, `mise`, `eza`, `bat`, `fd`, `ripgrep`, `lazygit`, `wl-clipboard` (`wl-copy`).
- **Optional:** `yazi`, `docker`, `waydroid`, `neovim`.

## Installation

Back up existing files under `~/.config/` first. Skip `stow --adopt` unless you want local files overwriting the repo.

```bash
git clone https://github.com/Adibayuluthfiansyah/dotfiles.git ~/dotfiles
cd ~/dotfiles

# 1. Dry-run for conflicts
stow -n -v -t ~ hypr omarchy fish tmux fastfetch kitty bat lazygit

# 2. Link selected packages
stow -v -t ~ hypr omarchy fish tmux fastfetch kitty bat lazygit

# 3. Reload Hyprland and Omarchy shell
hyprctl reload && hyprctl configerrors
omarchy restart shell
```

### Post-Stow Setup

- **Kitty motion:** `kitty/` only links `~/.config/kitty/motion.conf` so your own font, opacity, and theme lines stay local. Add `include motion.conf` to `~/.config/kitty/kitty.conf`.
- **Tmux navigation (no TPM):** Clone `vim-tmux-navigator` once:
  ```bash
  mkdir -p ~/.config/tmux/plugins
  git clone https://github.com/christoomey/vim-tmux-navigator ~/.config/tmux/plugins/vim-tmux-navigator
  ```
- **Theme hook:** Stowing `omarchy` links `55-fish-palette` (`0755`) into `~/.config/omarchy/hooks/theme-set.d/`. Omarchy's `omarchy-hook` runner invokes every script in `theme-set.d/` via `bash` on theme switches. Run `omarchy theme set <theme>` once (or execute `~/.config/omarchy/hooks/theme-set.d/55-fish-palette` directly) to generate `m1-prompt.colors` for Fish.

## Keybindings & Daily Commands

- **Fish:** `Ctrl+R` (FZF history, `Ctrl+Y` copy), `Ctrl+T` (file picker with `bat` preview), `Alt+C` (directory jump with `eza` preview), `p` (project & Tmux picker), `fsearch [query]` (`rg` + `fzf` + `bat` to Neovim), `z` / `zi` (Zoxide), `please` (`sudo` last command), `about` (responsive Fastfetch), `kitty-motion [fluid|subtle|blade|off]`.
- **Tmux (`Prefix = Ctrl+Space`, fallback `Ctrl+b`):** `Prefix + s` (session/project switcher), `Prefix + g` (Lazygit popup), `Prefix + f` (shell popup), `Prefix + h` / `Prefix + v` (split down / right), `Ctrl + h/j/k/l` (Neovim/Tmux pane navigation), `Prefix + [` → `v` → `y` (Vi copy to `wl-copy` + OSC 52), `Prefix + z` (pane zoom), `Prefix + q` (reload config).
- **Local overrides:** Put machine-specific env vars or helpers in `~/.config/fish/local.fish` (sourced automatically if present, gitignored).

## Customization & Rollback

- **Hyprland profiles:** Switch `"cinematic"` to `"balanced"` or `"lightweight"` in `hypr/.config/hypr/hyprland.lua`, then run `hyprctl reload && hyprctl configerrors`.
- **Cursor motion:** Neovim's cursor animation stays enabled by default. To keep a single cursor engine in one session, run `kitty-motion off` or `NVIM_REDUCED_MOTION=1 nvim`.
- **Unlink packages:**
  ```bash
  stow -D -v -d ~/dotfiles -t ~ hypr omarchy fish tmux fastfetch kitty bat lazygit
  ```

## Credits & License

Built on [GNU Stow](https://www.gnu.org/software/stow/), [Omarchy](https://omarchy.org/), [Hyprland](https://hypr.land/), [Quickshell](https://quickshell.outfoxxed.me/), [Fish](https://fishshell.com/), [Tmux](https://github.com/tmux/tmux), [Fastfetch](https://github.com/fastfetch-cli/fastfetch), [Kitty](https://sw.kovidgoyal.net/kitty/), and [vim-tmux-navigator](https://github.com/christoomey/vim-tmux-navigator).

No separate license file is currently declared; shared as-is for reference.
