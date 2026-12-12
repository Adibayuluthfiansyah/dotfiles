# My Dotfiles — Obsidian Blade

> *My dotfiles. They work on my machine. Good luck on yours.*

![Obsidian Blade Showcase](assets/demo/showcase.gif)

Personal Arch Linux dotfiles managed with [GNU Stow](https://www.gnu.org/software/stow/). The terminal stack (**Fish 4.9**, **Tmux 3.8**, **Fastfetch 2.70**, and **Kitty 0.49**) shares one unified dark industrial visual identity — **Obsidian Blade Elite** — built around native shell/multiplexer primitives, zero prompt engines, zero Tmux status subprocesses, and native GPU cursor motion.

## Highlights

- **Fastfetch (`fastfetch/`):** Procedural 3D chiseled `ARCH` wordmark (`logo.ansi`), Nerd Font iconography, dual-GPU readout, and `━━━━━━━━──` Memory/Storage bar meters. Runs automatically once on new interactive Kitty windows (`>= 90` columns, outside Tmux/SSH) in ~5–11 ms.
- **Native Fish 4.9 (`fish/`):** Replaces Oh My Posh with a single-call `git --no-optional-locks status --porcelain=v1 --branch` prompt (~6–11 ms), transient historical prompts, dimmed parent / emphasized leaf directory typography, crimson error rail (` N ❯`), Obsidian Blade syntax highlighting (`10-colors.fish`), deduplicated `mise` + `zoxide`, native `fzf --fish` bindings, and clean `fish_add_path`.
- **Native Tmux 3.8 (`tmux/`):** Layered dark-glass top status bar with selective Monokai green active markers, top pane headers, unified `#213940` split hairlines, **0 external status subprocesses**, zero TPM overhead, direct `vim-tmux-navigator`, OSC 52 clipboard + `wl-copy`, CSI-u extended keys, Kitty Graphics Protocol passthrough, and a hardened `Prefix + s` FZF/Zoxide session switcher popup.
- **Kitty Fluid Motion (`kitty/`):** Minimal portable `motion.conf` enabling native GPU glacier-teal (`#7FC9C4`) cursor trails (`cursor_trail 1`, `decay 0.08 0.28`, `threshold 0`) and smooth `0.55 ease-in-out` blinking, while keeping Neovim V3's own animations untouched.

### Typing Motion &amp; Syntax Feedback

![Fluid Motion & Fish Syntax Feedback](assets/demo/motion.gif)

### Tmux 3.8 &amp; Neovim Workspace

![Tmux 3.8 Layered Dark-Glass & Neovim V3](assets/demo/tmux.gif)

## Repository Structure

```text
dotfiles/
├── fish/        # Fish 4.9+ — Obsidian Blade Elite prompt, syntax colors, env, aliases, kitty-motion helper
├── tmux/        # Tmux 3.8+ — modular config (options, keybindings, theme, FZF/Zoxide session switcher)
├── fastfetch/   # Fastfetch 2.70+ — 3D chiseled ARCH wordmark + user-override config.jsonc
├── kitty/       # Kitty 0.49+ — minimal portable motion.conf (Fluid profile + optional presets)
├── hypr/        # Hyprland compositor config (maintained separately; not part of the Obsidian Blade redesign)
├── omarchy/     # Omarchy shell/bar QML modules (maintained separately; not part of the Obsidian Blade redesign)
├── waybar/      # Waybar config & scripts (maintained separately; not part of the Obsidian Blade redesign)
└── assets/demo/ # Production terminal demo GIFs
```

Neovim V3 lives in its own repository: [Adibayuluthfiansyah/nvim-config](https://github.com/Adibayuluthfiansyah/nvim-config).

## Dependencies


| Tier            | Packages                                                                                                                                                           |
| :--------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Required**    | `stow`, `fish` (`>= 4.0`), `tmux` (`>= 3.8`), `fastfetch`, `kitty` (`>= 0.37` for `cursor_trail`), a Nerd Font (`FiraCode Nerd Font` or `CaskaydiaMono Nerd Font`) |
| **Recommended** | `fzf` (`>= 0.48` for `fzf --fish`), `zoxide`, `mise`, `eza`, `bat`, `fd`, `ripgrep`, `wl-clipboard` (`wl-copy`)                                                    |
| **Optional**    | `yazi`, `docker`, `waydroid`, `neovim` ([nvim-config](https://github.com/Adibayuluthfiansyah/nvim-config))                                                         |


## Tested Environment

- **OS:** Arch Linux (Omarchy / Hyprland Wayland)
- **Versions:** `fish 4.9.3`, `tmux 3.8`, `fastfetch 2.70.0`, `kitty 0.49.2`, `stow 2.4.1`, `neovim 0.12.6`
- **Performance (warm median):** Fish non-interactive ~11 ms, Fish prompt ~6–11 ms (1 `git` call), Fastfetch ~5–11 ms, Tmux status bar `0` subprocesses.

## Installation (Selective GNU Stow)

Back up any existing configs under `~/.config/{fish,tmux,fastfetch}` before stowing. Never run `stow --adopt` blindly — it overwrites repository files with your local files.

```bash
git clone https://github.com/Adibayuluthfiansyah/dotfiles.git ~/dotfiles
cd ~/dotfiles

# 1. Dry-run first to verify symlink targets and catch conflicts
stow -n -v -t ~ fish tmux fastfetch kitty

# 2. Deploy the terminal stack
stow -v -t ~ fish tmux fastfetch kitty
```

### Enable Kitty Fluid Motion

The `kitty/` package only symlinks `~/.config/kitty/motion.conf` so it won't clobber your existing font, theme, or opacity settings. Add one line to your `~/.config/kitty/kitty.conf`:

```conf
include motion.conf
```

### Tmux Plugin Setup (No TPM)

TPM is intentionally omitted to avoid startup overhead and socket cross-talk. Clone `vim-tmux-navigator` directly once:

```bash
mkdir -p ~/.config/tmux/plugins
git clone https://github.com/christoomey/vim-tmux-navigator ~/.config/tmux/plugins/vim-tmux-navigator
```

## Essential Keybindings

### Fish Shell


| Key / Command                           | Action                                                         |
| :--------------------------------------- | :-------------------------------------------------------------- |
| `Ctrl + R` / `Ctrl + T` / `Alt + C`     | FZF history search / file finder / directory jump              |
| `z <dir>` / `zi`                        | Zoxide frecency jump / interactive FZF jump                    |
| `please`                                | Re-run last command with `sudo` (recursion-safe)               |
| `n [path]` / `ff`                       | Open Neovim (default `.`) / FZF file finder with `bat` preview |
| `about` or `fastfetch`                  | Print Fastfetch manually                                       |
| `kitty-motion [fluid|subtle|blade|off]` | Launch a Kitty window with an alternate cursor motion profile  |


### Tmux (`Prefix = Ctrl+Space`, fallback `Ctrl+b`)


| Key                         | Action                                                   |
| :--------------------------- | :-------------------------------------------------------- |
| `Prefix + s`                | FZF + Zoxide session &amp; project switcher popup        |
| `Prefix + Tab`              | Native Tmux 3.8 fuzzy switcher (`switch-mode`)           |
| `Prefix + f` / `Prefix + *` | `80% × 70%` shell popup / native Tmux 3.8 floating pane  |
| `Prefix + h` / `Prefix + v` | Split down / right in current directory                  |
| `Ctrl + h/j/k/l`            | Seamless Neovim V3 ↔ Tmux split/pane navigation          |
| `Prefix + C-l`              | Send literal `Ctrl+L` (clear screen) to Fish inside Tmux |
| `Prefix + [` → `v` → `y`    | Vi copy mode → Wayland clipboard (`wl-copy`) + OSC 52    |
| `Prefix + z`                | Toggle pane zoom (`󰊓` badge in active tab)              |
| `Prefix + k` / `Prefix + K` | Kill window / session (with confirmation prompt)         |
| `Prefix + q`                | Reload `~/.config/tmux/tmux.conf`                        |


## Session &amp; Project Workflows

Tmux sessions persist across terminal detaches while the server stays up; they do not survive OS reboots. Hit `Prefix + s` to jump into any existing session or spin up a new project session directly from your Zoxide directory history.

## Kitty Fluid Motion &amp; Neovim V3 Compatibility

`kitty/.config/kitty/motion.conf` enables Kitty's native GPU cursor trail (`#7FC9C4`, `decay 0.08 0.28`, `threshold 0`) with `0.55 ease-in-out` blinking.

Neovim V3's own `smear-cursor.nvim` animations are preserved intact (`NVIM_REDUCED_MOTION` is **not** set globally). Kitty does not expose per-application `cursor_trail` toggles without enabling remote-control sockets; if you prefer single-engine cursor motion during an editing session, use either:

- **Disable Kitty trail for one window:** `kitty-motion off` (or comment `include motion.conf` in `~/.config/kitty/kitty.conf` to disable globally).
- **Disable Neovim smear-cursor for one invocation:** `NVIM_REDUCED_MOTION=1 nvim`.
- **Switch Kitty motion intensity:** `kitty-motion subtle` or `kitty-motion blade` (presets are also documented in `kitty/.config/kitty/motion.conf`).

## Customization &amp; Local Overrides

- **Fish local overrides:** Put machine-specific exports, tokens, or private functions in `~/.config/fish/local.fish` (auto-sourced if present, gitignored).
- **Palette &amp; prompt:** Edit `fish/.config/fish/conf.d/10-colors.fish`, `fish/.config/fish/functions/fish_prompt.fish`, and `tmux/.config/tmux/conf/theme.conf`.
- **Fastfetch:** Edit `fastfetch/.config/fastfetch/config.jsonc` or swap `fastfetch/.config/fastfetch/logo.ansi`. User config at `~/.config/fastfetch/config.jsonc` cleanly overrides system/Omarchy defaults.

## Troubleshooting

- **Missing icons / boxes:** Ensure Kitty uses a Nerd Font (`FiraCode Nerd Font` or `CaskaydiaMono Nerd Font`).
- **FZF keybindings inactive:** Requires `fzf >= 0.48` (supporting `fzf --fish`).
- **`Ctrl+L` doesn't clear screen inside Tmux:** `Ctrl+L` is bound to `vim-tmux-navigator` right-pane navigation; use `Prefix + C-l`.
- **Tmux `Prefix + s` closes immediately:** Verify `fzf` is installed (`command -v fzf`).
- **Kitty complains about `cursor_trail`:** Upgrade to Kitty `>= 0.37` (tested on `0.49.2`) or comment out `include motion.conf`.

## Safe Updates &amp; Rollback

```bash
# Pull updates cleanly (changes apply immediately via Stow symlinks)
git -C ~/dotfiles pull --ff-only

# Unstow any package without deleting repo files
stow -D -v -d ~/dotfiles -t ~ fish tmux fastfetch kitty
```