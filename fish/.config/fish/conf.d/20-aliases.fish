# ~/.config/fish/conf.d/20-aliases.fish
# Skip defining interactive aliases/functions in non-interactive shells.
status is-interactive; or return

# Core CLI upgrades (guarded by availability)
type -q bat; and alias cat='bat'
type -q fd; and alias find='fd'
type -q rg; and alias grep='rg'
alias ports='sudo ss -tulnp'
alias myip='curl -s ifconfig.me'
alias jctl='journalctl -xe'

if type -q eza
    alias ls='eza -a --icons=always'
    alias ll='eza -al --icons=always'
    alias lt='eza -a --tree --level=1 --icons=always'
end
alias shutdown='systemctl poweroff'

if type -q fzf; and type -q bat
    alias ff='fzf --preview "bat --style=numbers --color=always {}"'
end

# Open with xdg-open
function open --description 'Open file/URL detached via xdg-open'
    xdg-open $argv >/dev/null 2>&1 &
    disown
end

# Directory shortcuts
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias editfishalias='n ~/.config/fish/conf.d/20-aliases.fish'
alias themes='cd ~/.config/omarchy/themes'

# Tools
alias d='docker'
function r
    if test -x ./bin/rails
        ./bin/rails $argv
    else if command -q rails
        command rails $argv
    else
        echo 'r: no project or PATH Rails executable' >&2
        return 127
    end
end

function n --description 'Open Neovim in cwd or target path'
    if test (count $argv) -eq 0
        nvim .
    else
        nvim $argv
    end
end

# Git shortcuts
alias g='git'
alias gcm='git commit -m'
alias gcam='git commit -a -m'
alias gcad='git commit -a --amend'

# Snapshot the targets before confirmation. Never treat a Docker error as an empty list.
function __blade_docker
    command -q docker; or return 127
    set -l ids
    switch $argv[1]
        case stop
            set ids (command docker ps -q); or return 1
        case rm
            set ids (command docker ps -aq); or return 1
        case rmi
            set ids (command docker images -q); or return 1
        case '*'
            return 2
    end
    if string match -qrv '^[a-f0-9]+$' -- $ids
        echo "docker: invalid target ID" >&2
        return 1
    end
    set ids (printf "%s\n" $ids | sort -u | string match -r '.+')
    if not set -q ids[1]
        echo "docker $argv[1]: no targets"
        return 0
    end
    printf 'docker %s will affect %d targets\n' $argv[1] (count $ids)
    printf '  %s\n' $ids
    isatty stdin; or return 1
    read -l -P 'Type YES to continue: ' answer; or return 1
    test "$answer" = YES; or return 1
    command docker $argv[1] $ids
end
alias dps='docker ps'
alias dstop='__blade_docker stop'
alias drm='__blade_docker rm'
alias drmi='__blade_docker rmi'

alias artisan='php artisan'
alias nrd='npm run dev'
alias nrb='npm run build'
alias nrs='npm run start'
alias laravel-new='composer create-project laravel/laravel'
alias laravel-migrate='php artisan migrate'
alias laravel-rollback='php artisan migrate:rollback'
alias laravel-seed='php artisan db:seed'
alias laravel-cache-clear='php artisan cache:clear'
alias laravel-config-clear='php artisan config:clear'
alias laravel-version='php artisan --version'
alias crd='composer run dev'
alias ser='php artisan ser'
alias start='npm run dev'
alias migrate-fresh-seed='php artisan migrate:fresh --seed'

# Only replay a single literal command. Show the argv before escalating.
function please --description 'Confirm a simple previous command before running it as administrator'
    set -l line $history[1]
    if test -z "$line"; or string match -qr '[;&|<>$()*?{}\[\]\x60#\r\n]' -- "$line"
        echo 'please: enter complex commands manually' >&2
        return 1
    end
    printf '%s\n' "$line" | read --tokenize --array args; or return 1
    if test "$args[1]" = sudo
        set -e args[1]
    end
    set -q args[1]; and test "$args[1]" != please; and command -q -- "$args[1]"; or return 1
    isatty stdin; or return 1
    printf 'Run as administrator: %s\n' (string join ' ' (string escape -- $args))
    read -l -P 'Type YES to continue: ' answer; or return 1
    test "$answer" = YES; or return 1
    command sudo -- $args
end

alias reload.fish='source ~/.config/fish/config.fish'
alias weather='curl wttr.in'
alias c='clear && printf "\e[3J"'
function about --description 'Run Obsidian Sigil Ultimate Fastfetch (auto-selects Kitty PNG or Tmux/SSH ANSI fallback)'
    set -l cols (test -n "$COLUMNS"; and echo $COLUMNS; or echo 100)
    if set -q KITTY_WINDOW_ID; and not set -q TMUX; and not set -q SSH_CONNECTION
        if test $cols -ge 130
            fastfetch --config ~/.config/fastfetch/config-wide.jsonc $argv
        else if test $cols -ge 90
            fastfetch $argv
        else if test $cols -ge 63
            fastfetch --config ~/.config/fastfetch/config-narrow.jsonc $argv
        else
            fastfetch --config ~/.config/fastfetch/config-minimal.jsonc $argv
        end
    else
        if test $cols -ge 90
            fastfetch --config ~/.config/fastfetch/config-ansi.jsonc $argv
        else
            fastfetch --config ~/.config/fastfetch/config-minimal.jsonc $argv
        end
    end
end

# Hyprland & power profile
alias checkclass='hyprctl clients'
function matugen
    if command -q matugen
        command matugen $argv
    else
        echo 'Matugen is unavailable. Use the Omarchy theme menu (Super+Ctrl+Shift+Space).' >&2
        return 127
    end
end
alias save='powerprofilesctl set power-saver'
alias balance='powerprofilesctl set balanced'
alias perf='powerprofilesctl set performance'
alias getmode='powerprofilesctl get'

# GTK preferences are stored in GSettings on this desktop.
if command -q gsettings
    alias gtk-theme='gsettings get org.gnome.desktop.interface gtk-theme'
    alias getgtktheme='gtk-theme'
    alias icon-theme='gsettings get org.gnome.desktop.interface icon-theme'
    alias gtk-colorscheme='gsettings get org.gnome.desktop.interface color-scheme'
end

# Arch helpers
alias pac-version='pacman -V'
alias update='sudo pacman -Syu'
alias install='sudo pacman -S'
alias remove='sudo pacman -Rns'
alias search='pacman -Ss'
alias listpkgs='pacman -Qe'
alias outdated='pacman -Qu'
alias pkginfo='pacman -Qi'
alias clean='sudo pacman -Sc'

# Optional tools (guarded so missing binaries fail cleanly instead of broken aliases)
if type -q waydroid
    alias android='waydroid show-full-ui'
    alias android.off='waydroid session stop'
else
    function android --description 'Waydroid launcher (not installed)'
        echo "waydroid is not installed on this system." >&2
        return 127
    end
    function android.off --description 'Waydroid stop (not installed)'
        echo "waydroid is not installed on this system." >&2
        return 127
    end
end

if type -q yazi
    alias f='yazi'
else
    function f --description 'File manager shortcut (yazi not installed)'
        echo "yazi is not installed on this system (install with: pacman -S yazi)." >&2
        return 127
    end
end

alias res.kitty='killall -SIGUSR1 kitty'
alias restart.network='systemctl restart NetworkManager'
