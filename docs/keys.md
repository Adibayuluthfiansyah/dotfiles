# Keyboard and mouse reference

The US layout swaps physical Alt and Super with `altwin:swap_alt_win`. Names below describe the logical modifiers. S = Super, C = Ctrl, A = Alt, ⇧ = Shift. A digit row is 1 through 9 followed by 0 for workspace 10.

The four personal binding files register 111 shortcuts, including the submap and clipboard manager. A+Tab and A+⇧+Tab each use two actions to coordinate focus and stacking order.

Press the physical Windows key with Tab to cycle windows. Add Shift to go backwards. Keep the Windows key down after pressing Tab to show the switcher.

## Applications and panels

| Keys | Action |
| --- | --- |
| S+Return · S+⇧+Return | Kitty · Alacritty, using the current terminal or Folio directory |
| S+A+Return | Floating Kitty |
| S+E | Folio |
| S+B · S+A+B · S+A+X | Default browser · private Firefox · incognito Chromium |
| S+N · S+H | Neovim · Neovim in the Hyprland configuration |
| S+A+M | Tmux in Kitty |
| S+A · S+Y · S+M · S+I | ChatGPT · YouTube · YouTube Music · Instagram |
| S+C+T · S+C+X | Time · battery |
| S+W · S+Z · S+A+V | Network · Bluetooth · clipboard manager |

## Windows and global workspaces

| Keys | Action |
| --- | --- |
| S+Q · S+End | Request normal close |
| S+C+Q | Interactive Hyprland kill tool. Use carefully. |
| S+⇧+Q | Confirm SIGTERM for the window's entire process, including sibling windows |
| S+[ · S+] | Previous · next grouped window |
| S+C+apostrophe · S+C+semicolon | Increase · decrease width by 100 |
| S+T | Float, resize to 1280×720 and center. Press again to tile. |
| S+D | Maximize |
| S+Home · S+⇧+Home | Focus workspace 1 · move window there |
| S+digit · S+⇧+digit | Focus · move to global workspace |
| S+C+digit | Move the focused monitor's regular workspace clients and focus the destination |
| S+⇧+wheel down / up | Move to relative previous / next workspace |
| S+⇧+Page Up / Page Down · S+⇧+Left / Right | Move to relative previous / next workspace |
| S+C+Left / Right | Focus relative previous / next workspace |
| S+Page Up / Page Down · mouse 275 / 276 | Focus workspace −1 / +1 |
| S+X | Enter `winedit` |
| Arrows in `winedit` | Move 10 units along the chosen axis |
| ⇧+arrows in `winedit` | Resize in steps of 10 |
| Escape or Return in `winedit` | Exit to the normal map |

The move-all helper refuses a visible special workspace. An empty regular workspace still switches focus. A partially failed move leaves successful moves in place and skips the final focus request. Check the source and destination before retrying.

## Scratchpads

Use **Super+Shift+letter** to toggle and **Super+Ctrl+letter** to send the active window without following it. Instagram uses its window rule for placement.

| Letter | Workspace | Additional toggle |
| --- | --- | --- |
| B | browser | |
| M | music | |
| E | file | |
| D | down | S+C+Down |
| U | up | S+C+Up |
| I | instagram | Toggle only |
| W | whatsapp | |
| V | video | |
| K | kitty | |
| C | chatgpt | |
| A | waydroid | |
| O | obsidian | |

Swipe horizontally with three fingers to change workspace, down or up for the corresponding special workspace, and with four fingers to move a window.

## Inherited Omarchy controls

- XF86 volume and brightness keys control audio and the display. **Shift+XF86AudioMute** switches output. Alt with volume or brightness makes fine adjustments.
- S+Space opens the menu. S+K shows bindings. S+C+L locks the session. S+C+⇧+Space opens the theme menu.
- S+C and S+V copy and paste. S+comma acts on notifications. Print captures a screenshot and Alt+Print controls recording.
- S+A+1…5 selects a group member. S+⇧+A+digit moves silently using Omarchy's monitor-aware numbering. The personal global mapping replaces only the three competing number rows. Other vendor actions can still use monitor-local numbering.
- S+S and S+A+S retain the vendor scratchpad. S+grave and S+⇧+grave retain the Quake console on this keyboard.

## Terminal workflow

Ctrl+O remains available to Neovim's jump list. Tmux uses Ctrl+Alt+arrows for pane focus and Ctrl+Alt+Shift+arrows for resizing. The normal prefix is Ctrl+Space, with Ctrl+B as fallback.

| After prefix | Action |
| --- | --- |
| s · g · f | Session picker · Lazygit · shell popup |
| h · v · x | Split down · split right · close pane |
| c · C | New window · new session |
| r · R | Rename window · rename session |
| k · K | Confirm closing window · session |
| P · N | Previous · next client session |
| q · Ctrl+L · Ctrl+Space | Reload Tmux configuration · send Ctrl+L · send prefix |
| [ then v, r or y | Begin selection, toggle rectangle or copy in vi copy mode |

Fish uses Ctrl+R for history, Ctrl+T for files and Alt+C for directories. Try `p`, `fsearch`, `about` or `kitty-motion fluid|subtle|blade|off`. The `please` helper accepts a simple previous command with confirmation. The Docker helpers list targets and require an interactive, uppercase YES.
