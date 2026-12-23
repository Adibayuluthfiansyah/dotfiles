# Installation, restore and recovery

## Preflight

Use Bash for the examples. Check [dependencies and versions](desktop.md) and review the code at the revision you intend to deploy. The published default branch may predate the Lua fixes. The Sunset ownership check expects the checkout at `~/dotfiles`.

For a fresh home, clone only if the target is absent. On an existing setup, use the current checkout and inspect local changes first.

```bash
git clone https://github.com/Adibayuluthfiansyah/dotfiles.git "$HOME/dotfiles"
```

Before linking, record which destinations are absent, ordinary files or links. Back up each selected destination **and its resolved contents** privately, including user edits in the checkout. Confirm that the backup is readable without following the original links. Keep private Fish functions, account configuration and application state out of public packages.

### Trial in a temporary home

```bash
cd "$HOME/dotfiles" || exit 1
trial=$(mktemp -d) || exit 1
packages=(hypr fish tmux fastfetch kitty bat lazygit)
mkdir -p "$trial/.config/omarchy/"{plugins,hooks/theme-set.d,themed}
stow --target="$trial" omarchy
stow --no-folding --target="$trial" "${packages[@]}"
find "$trial" -xtype l -print
stow --no-folding --delete --target="$trial" "${packages[@]}"
stow --delete --target="$trial" omarchy
```

This checks linking. The links point to your source files, so avoid editing through the trial directory. Run a generator test only on an independent copy of the checkout.

## Selective deployment

A fresh Omarchy installation already has configuration files. Compare each conflict with the matching package. For a customized installation, retain local settings and merge only the intended changes. An existing directory symlink can point straight into a live repository. Avoid replacing it with another directory or adopting its contents.

Start with a small set. Add other packages to the array only after reviewing their targets. Install all Hyprland modules together and deploy the Omarchy plugins before selecting the custom bar. Prefer doing this outside the active graphical session.

```bash
cd "$HOME/dotfiles" || exit 1
packages=(bat lazygit)
stow --no-folding --simulate --verbose --target="$HOME" "${packages[@]}"
```

Stop on conflicts. After resolving them and verifying the preview, use the same array for the actual operation.

```bash
stow --no-folding --verbose --target="$HOME" "${packages[@]}"
```

Do not use automatic adoption. Keep a record of exactly which links this operation created. The checked-in shell style uses base size 12. An existing, identical local file still needs an explicit decision about ownership.

### Link the Omarchy shell

For `omarchy`, use the default Stow directory folding. Each personal plugin should be one directory link. With `--no-folding`, Stow creates links inside the plugin, which the Omarchy validator rejects. Keep the shared plugin, hook and theme directories local so new files stay outside the checkout.

Inspect the parent paths first. Stop if they point into another checkout or if any of the plugin directories already contain local files.

```bash
cd "$HOME/dotfiles" || exit 1
mkdir -p "$HOME/.config/omarchy/"{plugins,hooks/theme-set.d,themed}
stow --simulate --verbose --target="$HOME" omarchy
```

Check the preview for conflicts and unexpected links. Once the preview matches the intended layout, run `stow --verbose --target="$HOME" omarchy`. Validate the [plugin sources](#check-the-shell-plugins) directly. The validator also rejects a symlink passed as the plugin root.

## Local settings and external projects

| Source | Destination or procedure |
| --- | --- |
| [Kitty template](../templates/kitty/kitty.conf) | Merge into `~/.config/kitty/kitty.conf` after linking the Kitty motion package. Keep socket permissions local. |
| [Alacritty template](../templates/alacritty/alacritty.toml) | Compare with `~/.config/alacritty/alacritty.toml`. |
| [XDG templates](../templates/xdg/) | Merge paths relative to `~/.config`. Preserve unrelated URI handlers, portal backends and private associations. Keep exactly one entry per key in the default applications section. |
| Editor | Select Neovim through Omarchy's editor preferences. Check Fish, the session editor and any legacy UWSM override. |
| Olympus | Restore the reviewed theme revision into `~/.config/omarchy/themes/olympus`. Select it through Omarchy and choose the recorded wallpaper before initializing Sunset. |
| Navigator | Restore the reviewed plugin under `~/.config/tmux/plugins/vim-tmux-navigator`. The Tmux configuration checks the executable directly. |
| Neovim | Restore [Event Horizon V4](https://github.com/Adibayuluthfiansyah/nvim-config) independently. |
| Local assets | Restore personally licensed branding, desktop launchers and the verified native plugin from a private backup. Recreate monitor preferences for the actual display. |

### Sunset

Install the generator only after linking Fastfetch and Tmux. For an existing installation, keep the current generator and manifest together, compare source changes and avoid reinitializing approved hashes.

For a fresh installation with matching rendered files, the following creates a new directory and refuses to replace an existing installation.

```bash
(
  set -eu
  umask 077
  cd "$HOME/dotfiles"
  dest="$HOME/.local/state/morn1ngst4r/sunset"
  mkdir -p "$(dirname "$dest")"
  mkdir "$dest"
  cp -R tools/sunset/*.py tools/sunset/plates "$dest/"
  python3 -B "$dest/initialize.py"
)
```

Initialization compares all six deployed files with the current palette and checks their resolved paths. A mismatch needs review. Restore a matching checkout and palette or recover the original reviewed manifest and corresponding outputs. Keep `managed.json` and `.lock` private.

Review the [hook templates](../templates/omarchy/hooks/theme-set.d/) individually and copy only missing, approved hooks to the corresponding `~/.config/omarchy/hooks/theme-set.d/` directory. Install `50-sunset` last. Omarchy invokes non-sample hooks with Bash, including files without an executable bit. The tracked Fish palette hook runs during a theme change. Avoid leaving duplicate hooks under new names.

## Validation and maintenance

Run the read-only post-upgrade health check from the checkout root:

```bash
cd "$HOME/dotfiles" || exit 1
./tests/health-check.sh
```

Or run individual checks directly:

```bash
cd "$HOME/dotfiles" || exit 1
git --no-optional-locks status --short
git diff --check
lua tests/bindings.lua
lua tests/obsidian.lua
python3 -B tests/move-workspace.py
hyprctl configerrors
xdg-terminal-exec --print-id
```

The Lua and Python tests mock compositor dispatch and palette files. The last two commands inspect an active session. After an Omarchy or Qt6 upgrade, run `./tests/health-check.sh` and compare the installed vendor bindings, shell layout sections, theme templates, `hyprglass` ABI pin, and the Solar Shoreline Canvas in `IndexStrip.qml`. Check the active number and reflection after a workspace change. No shader compilation is required.

### Check the shell plugins

Run these checks from the checkout on a machine with Omarchy installed.

```bash
(
  set -e
  for plugin in "$PWD"/omarchy/.config/omarchy/plugins/adibayu.*; do
    omarchy-plugin-validate "$plugin"
  done
)
```

After linking, check `omarchy-plugin-list --json`. Expect `adibayu.bar` to be active. Check that `adibayu.workspaces`, `adibayu.controls`, `adibayu.glass-shelf`, `adibayu.switcher`, `adibayu.clipboard`, `adibayu.notifications`, and `adibayu.osd` are enabled. Leave `omarchy.dock`, `omarchy.clipboard`, `omarchy.notifications`, `omarchy.osd`, and `adibayu.orbit` disabled. Run `omarchy-shell shell debugBarGeometry` and look for a visible `adibayu.workspaces` entry. Check the dock on both empty and occupied workspaces.

If the previous design persists after `omarchy-shell shell reloadPlugins`, save your work and run `omarchy-restart-shell` in an unlocked session. This briefly interrupts shell panels and the dock. Recheck the plugins afterward.

## Recovery and troubleshooting

- **Stow conflict** — inspect the destination and its resolved target. If `shell.toml` is a regular file, compare it with `cmp ~/.config/omarchy/shell.toml omarchy/.config/omarchy/shell.toml`. If identical, move the regular file to a private backup before linking. If they differ, merge the intended settings first. Once linked, changing the display text size in Omarchy can update the checkout through this symlink. Keep the original backup until the new session has been tested.
- **Missing module** — check the bootstrap and the personal placeholder files. A partial Hyprland installation may fail during startup.
- **Wrong terminal** — inspect desktop-specific XDG terminal lists before the generic user list. Verify that the desktop ID and binary exist.
- **Glass missing** — check `hyprctl plugin list` and compare both local hashes against the reviewed pins. The native layer is optional.
- **Sunset refuses to render** — preserve local edits. Compare the template, rendered output and private manifest before deciding which version to keep.
- **Rollback** — preview `stow --no-folding --simulate --delete --target="$HOME" PACKAGE` for a newly linked package. For the shell package, preview with `stow --simulate --delete --target="$HOME" omarchy`. Only unstow if every affected link belongs to this installation. For partial deployments, reverse just the recorded new links. Restore original files, link targets, permissions and any prior generator/manifest pair from your private backup. Unstowing cannot recover overwritten content.
- **Before publication** — review staged paths, generated diffs, image frames, license terms and historical privacy separately. Never distribute private state or local account wrappers.
