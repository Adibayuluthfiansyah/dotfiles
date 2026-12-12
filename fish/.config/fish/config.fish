# ~/.config/fish/config.fish — Obsidian Blade Elite
# Non-interactive shells exit early; PATH & MISE_FISH_AUTO_ACTIVATE=0 live in conf.d/00-env.fish.
status is-interactive; or return

# Native Fish 4.x transient prompt (collapses past prompts to `❯ `)
set -g fish_transient_prompt 1

# Core CLI integrations (each initialized exactly once, guarded by availability)
type -q mise; and mise activate fish | source
type -q zoxide; and zoxide init fish | source
type -q fzf; and fzf --fish | source

# Fastfetch startup policy:
# Runs once per newly opened interactive non-Tmux, non-SSH terminal >= 90 columns.
if not set -q TMUX; and not set -q SSH_CONNECTION; and not set -q FASTFETCH_SHOWN; and type -q fastfetch
    set -gx FASTFETCH_SHOWN 1
    set -l cols (test -n "$COLUMNS"; and echo $COLUMNS; or echo 100)
    if test $cols -ge 90
        fastfetch
        echo ""
    end
end

# Optional machine-local private overlay (untracked)
if test -f "$HOME/.config/fish/local.fish"
    source "$HOME/.config/fish/local.fish"
end
