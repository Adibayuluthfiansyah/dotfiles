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
alias r='rails'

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

# Docker / Node / Laravel (safe empty-list guards)
alias dps='docker ps'
function dstop --description 'Stop all running Docker containers'
    set -l ids (docker ps -q)
    test (count $ids) -gt 0; and docker stop $ids; or echo "dstop: no running containers"
end
function drm --description 'Remove all Docker containers'
    set -l ids (docker ps -aq)
    test (count $ids) -gt 0; and docker rm $ids; or echo "drm: no containers to remove"
end
function drmi --description 'Remove all Docker images'
    set -l ids (docker images -q)
    test (count $ids) -gt 0; and docker rmi $ids; or echo "drmi: no images to remove"
end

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

# Fixed `please`: re-run the most recent command with sudo (Fish $history[1] is newest-first)
function please --description 'Re-run the last command with sudo'
    set -l last_cmd $history[1]
    if test -z "$last_cmd"; or string match -qr '^please(\s|$)' -- "$last_cmd"
        echo "please: no runnable previous command" >&2
        return 1
    end
    if string match -qr '^sudo\s' -- "$last_cmd"
        eval $last_cmd
    else
        eval sudo $last_cmd
    end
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
alias matugen='cd $HOME/dotfiles/hypr/.config/hypr/scripts/ && ./set-theme.sh'
alias save='powerprofilesctl set power-saver'
alias balance='powerprofilesctl set balanced'
alias perf='powerprofilesctl set performance'
alias getmode='powerprofilesctl get'

# GTK inspection
alias gtk-theme="grep -E 'gtk-theme-name' ~/.config/gtk-3.0/settings.ini ~/.config/gtk-4.0/settings.ini | awk -F'=' '{print \$2}'"
alias getgtktheme='gsettings get org.gnome.desktop.interface gtk-theme'
alias icon-theme="grep -E 'gtk-icon-theme-name' ~/.config/gtk-3.0/settings.ini ~/.config/gtk-4.0/settings.ini | awk -F'=' '{print \$2}'"
alias gtk-colorscheme="grep -E 'gtk-application-prefer-dark-theme' ~/.config/gtk-3.0/settings.ini ~/.config/gtk-4.0/settings.ini | awk -F'=' '{print \$2}'"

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
