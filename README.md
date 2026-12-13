# My Dotfiles — Obsidian Blade

> *My dotfiles. They work on my machine. Good luck on yours.*

![Hyprland Obsidian Liquid Glass & Omarchy Glass Elite](assets/demo/hyprland.gif)

My Arch Linux setup, managed with [GNU Stow](https://www.gnu.org/software/stow/). Everything across the desktop and terminal shares one dark smoked-glass palette (`#060F12` ground, `#7FC9C4` glacier teal, selective `#A9DC76` green) without relying on prompt engines, Tmux plugin managers, or Hyprland plugins.

## Showcase

### Terminal Startup & Native Fish Prompt (`Obsidian Sigil Ultimate`)

![Obsidian Sigil Ultimate & Native Fish](assets/demo/showcase.gif)

### Status Bar (`Omarchy Quickshell Glass Elite`)

![Omarchy Quickshell Glass Elite Bar](assets/demo/bar.gif)

### Kitty Fluid Cursor Motion & Fish Syntax Feedback

![Kitty Fluid Motion & Fish Syntax](assets/demo/motion.gif)

### Tmux 3.8 & Neovim V3 Workspace

![Tmux 3.8 Dark-Glass & Neovim V3](assets/demo/tmux.gif)

### Obsidian Developer Toolkit (`FZF` · `Bat` · `Lazygit` · Unified Project Picker)

![Obsidian Developer Toolkit](assets/demo/toolkit.gif)

## What's Inside

- **Hyprland (`hypr/`):** Modular Lua config (`hypr.obsidian.*`, clean `hyprctl reload` cache invalidation) with zero plugins. Ships three profiles: **`cinematic`** *(default: slow native `borderangle` `92.0` + `glowangle` `100.0` shimmer, `pulseSettle` focus pulse, `blur passes = 2`, `gaps 8/13`, squircle `rounding 10` / `power 3.5`)*, **`balanced`** *(event-driven sheen, ~2.7% idle CPU)*, and **`lightweight`** *(reduced motion, 1 blur pass)*. On my 165 Hz Iris Xe + RTX 3050 laptop, `cinematic` runs ~20% compositor idle CPU while keeping the RTX 3050 `suspended`.
- **Omarchy Quickshell Bar (`omarchy/` & `~/.config/omarchy/`):** The active status bar is **Omarchy Quickshell QML** (`adibayu.bar` + `adibayu.workspaces`), not Waybar. Two-layer smoked-glass floating capsule, sliding glacier-teal active workspace pill, `#A9DC76` occupied underlines, event-driven light-sheen sweep on workspace change (`0.13%` 60s steady-state idle CPU), and a pure-Bash tabular `netspeed.sh` (~5 ms vs the old 1 s `sleep` script).
- **Fastfetch (`fastfetch/`):** **Obsidian Sigil Ultimate** — pre-rendered `680×510` transparent PNG (`sigil.png`) built from a vector master (`sigil.svg`) and rendered natively via Kitty Graphics Protocol (`kitty-direct`, ~6–7 ms, zero startup conversion). Auto-selects layout from native Fish `$COLUMNS` and `$KITTY_WINDOW_ID`: `config-wide.jsonc` (+18% fullscreen ≥130 cols), `config.jsonc` (90–129 cols), stacked `config-narrow.jsonc` (63–89 cols), `config-ansi.jsonc` (ANSI fallback for Tmux, SSH, and non-Kitty terminals), and `config-minimal.jsonc` (48–62 cols).
- **Fish 4.9 (`fish/`):** Native single-call `git --no-optional-locks status --porcelain=v1 --branch` prompt (~6–11 ms), transient historical prompts, crimson error rail (` N ❯`), Obsidian Blade syntax colors (`10-colors.fish`), deduplicated `mise` + `zoxide`, native `fzf --fish`, and clean `fish_add_path`.
- **Tmux 3.8 (`tmux/`):** Layered dark-glass top status bar with **0 external status subprocesses**, zero TPM, direct `vim-tmux-navigator`, OSC 52 + `wl-copy`, CSI-u extended keys, Kitty Graphics passthrough, and a `Prefix + s` FZF/Zoxide session switcher popup.
- **Kitty Motion (`kitty/`):** Minimal portable `motion.conf` enabling native GPU glacier-teal cursor trails (`#7FC9C4`, `decay 0.08 0.28`, `threshold 0`) and `0.55 ease-in-out` blinking, while keeping Neovim V3's own animations untouched.
- **Developer Toolkit (`bat/`, `lazygit/`, `fish/conf.d/30-toolkit.fish`, `tmux/scripts/session-switcher.sh`):** Shared Obsidian palette across `fzf` (`fd` backend excluding `.git`/caches/secrets, bounded `bat` preview on `Ctrl+T` with sensitive-file guard, `eza` tree on `Alt+C`, clean `Ctrl+R` history, `fsearch` ripgrep-to-Neovim), `bat` (`Monokai Extended` + colored `MANPAGER`), `lazygit` (`nerdFontsVersion: "3"`, `git.autoFetch: false`, `update.method: never`, Tmux `Prefix + g` floating popup), and a unified `p` / `Prefix + s` project picker with on-demand Git + `eza` preview and duplicate-basename disambiguation.

## Repository Structure

```text
dotfiles/
├── hypr/        # Hyprland 0.56+ — Obsidian Liquid Glass (`hypr.obsidian.*` modular Lua)
├── fastfetch/   # Fastfetch 2.70+ — Obsidian Sigil Ultimate (`sigil.svg`, `sigil.png`, ANSI/responsive configs)
├── fish/        # Fish 4.9+ — native prompt, syntax colors, env, aliases, responsive Fastfetch hook
├── tmux/        # Tmux 3.8+ — modular config (options, keybindings, theme, FZF/Zoxide switcher)
├── kitty/       # Kitty 0.49+ — portable `motion.conf` (Fluid profile + optional presets)
├── bat/         # Bat 0.26+ — Monokai Extended syntax & man-page theme
├── lazygit/     # Lazygit 0.66+ — Obsidian Edition (`autoFetch: false`, Nerd Font v3)
├── omarchy/     # Omarchy Quickshell Glass Elite (`plugins/adibayu.{bar,workspaces}`, `shell.json`, `bar/modules/menubtn.qml`, pure-Bash `netspeed.sh`)
├── waybar/      # Legacy Waybar archive (retired after migrating to Omarchy 4.0 Quickshell; kept for reference)
└── assets/demo/ # Production desktop & terminal demo GIFs
```

Neovim V3 lives in its own repository: [Adibayuluthfiansyah/nvim-config](https://github.com/Adibayuluthfiansyah/nvim-config).

## Dependencies

| Tier | Packages |
| :--- | :--- |
| **Required** | `stow`, `hyprland` (`>= 0.56`), `quickshell` (Omarchy 4.0+), `fish` (`>= 4.0`), `tmux` (`>= 3.8`), `fastfetch` (`>= 2.70` with ImageMagick/zlib), `kitty` (`>= 0.37`), a Nerd Font (`FiraCode Nerd Font` or `CaskaydiaMono Nerd Font`) |
| **Recommended** | `fzf` (`>= 0.48`), `zoxide`, `mise`, `eza`, `bat`, `fd`, `ripgrep`, `lazygit`, `wl-clipboard` (`wl-copy`), `librsvg` (`rsvg-convert` only if re-exporting `sigil.svg`) |
| **Optional** | `yazi`, `docker`, `waydroid`, `neovim` ([nvim-config](https://github.com/Adibayuluthfiansyah/nvim-config)) |

## Installation (Selective GNU Stow)

Back up existing configs under `~/.config/` first. Don't run `stow --adopt` blindly unless you enjoy overwriting repo files with local leftovers.

```bash
git clone https://github.com/Adibayuluthfiansyah/dotfiles.git ~/dotfiles
cd ~/dotfiles

# 1. Dry-run first to catch conflicts
stow -n -v -t ~ hypr omarchy fish tmux fastfetch kitty bat lazygit

# 2. Deploy selected packages
stow -v -t ~ hypr omarchy fish tmux fastfetch kitty bat lazygit

# 3. Reload Omarchy shell so Glass Elite bar plugins activate
omarchy restart shell
```

### Enable Kitty Fluid Motion

`kitty/` only symlinks `~/.config/kitty/motion.conf` so it won't touch your font, theme, or opacity. Add one line to `~/.config/kitty/kitty.conf`:

```conf
include motion.conf
```

### Tmux Plugin Setup (No TPM)

Clone `vim-tmux-navigator` directly once:

```bash
mkdir -p ~/.config/tmux/plugins
git clone https://github.com/christoomey/vim-tmux-navigator ~/.config/tmux/plugins/vim-tmux-navigator
```

## Essential Keybindings & Workflows

### Fish Shell
| Key / Command | Action |
| :--- | :--- |
| `Ctrl + R` / `Ctrl + T` / `Alt + C` | FZF history (`Ctrl+Y` copy) / file picker (`bat` preview, `Ctrl+/`) / directory jump (`eza` preview) |
| `p` / `fsearch [query]` | Unified Project & Tmux Session Picker / interactive `rg` + `fzf` + `bat` → Neovim search |
| `z <dir>` / `zi` | Zoxide jump / interactive FZF jump |
| `please` | Re-run last command with `sudo` (recursion-safe) |
| `n [path]` / `ff` | Open Neovim (default `.`) / FZF file finder with `bat` preview |
| `about` | Run Obsidian Sigil Ultimate Fastfetch (auto-selects Kitty PNG or Tmux/SSH ANSI fallback) |
| `kitty-motion [fluid\|subtle\|blade\|off]` | Launch a Kitty window with an alternate cursor motion profile |

### Tmux (`Prefix = Ctrl+Space`, fallback `Ctrl+b`)
| Key | Action |
| :--- | :--- |
| `Prefix + s` / `Prefix + g` | Unified Project & Session Picker (`82% × 72%`) / Lazygit Obsidian popup (`92% × 88%`, `autoFetch: false`) |
| `Prefix + Tab` | Native Tmux 3.8 fuzzy switcher |
| `Prefix + f` / `Prefix + *` | `80% × 70%` shell popup / native Tmux 3.8 floating pane |
| `Prefix + h` / `Prefix + v` | Split down / right in current directory |
| `Ctrl + h/j/k/l` | Seamless Neovim V3 ↔ Tmux navigation (`Prefix + C-l` sends literal `Ctrl+L` clear screen) |
| `Prefix + [` → `v` → `y` | Vi copy mode → `wl-copy` + OSC 52 |
| `Prefix + z` / `Prefix + k` / `Prefix + K` | Toggle pane zoom / kill window or session (with confirmation) |
| `Prefix + q` | Reload `~/.config/tmux/tmux.conf` |

*Tmux sessions survive terminal detaches while the server is running, not OS reboots. Use `Prefix + s` to spin project sessions back up from Zoxide.*

## Customization, Profiles & Hot Reload

- **Hyprland Profiles:** Edit one line in `hypr/.config/hypr/hyprland.lua` (`require("hypr.obsidian.liquid_glass").apply("cinematic")`) to switch between `cinematic`, `balanced`, and `lightweight`, then run `hyprctl reload && hyprctl configerrors`. Because all personal modules use the `hypr.` namespace, Omarchy's `bootstrap.lua` clears their Lua cache automatically on reload.
- **Fastfetch Artwork:** Edit `fastfetch/.config/fastfetch/sigil.svg`, re-export `rsvg-convert -w 680 -h 510 -o sigil.png sigil.svg`, or tweak thresholds in `fish/.config/fish/config.fish`.
- **Kitty & Neovim Motion:** Neovim V3's `smear-cursor.nvim` stays active by default (`NVIM_REDUCED_MOTION` is not set globally). For single-engine motion in one session, run `kitty-motion off` or `NVIM_REDUCED_MOTION=1 nvim`.
- **Private Local Overrides:** Put tokens or private helpers in `~/.config/fish/local.fish` (auto-sourced if present, gitignored).

## Troubleshooting & Rollback

- **Icons render as boxes:** Verify Kitty uses a Nerd Font (`FiraCode Nerd Font` or `CaskaydiaMono Nerd Font`).
- **Fastfetch logo blank inside Tmux:** Use `about` (which auto-selects `config-ansi.jsonc`) or run `fastfetch --config ~/.config/fastfetch/config-ansi.jsonc`.
- **High idle CPU on battery:** Switch Hyprland from `"cinematic"` to `"balanced"` or `"lightweight"` and run `hyprctl reload`.
- **Safe updates & rollback:**
  ```bash
  git -C ~/dotfiles pull --ff-only
  stow -D -v -d ~/dotfiles -t ~ hypr omarchy fish tmux fastfetch kitty bat lazygit
  ```

## Credits & License

- Built on [GNU Stow](https://www.gnu.org/software/stow/), [Hyprland](https://hypr.land/), [Omarchy](https://omarchy.org/), [Quickshell](https://quickshell.outfoxxed.me/), [Fish](https://fishshell.com/), [Tmux](https://github.com/tmux/tmux), [Fastfetch](https://github.com/fastfetch-cli/fastfetch), [Kitty](https://sw.kovidgoyal.net/kitty/), and [vim-tmux-navigator](https://github.com/christoomey/vim-tmux-navigator).
- No separate license file is currently declared; shared as-is for reference.
