function p --description 'Unified Obsidian Project & Tmux Session Picker'
    set -l script "$HOME/.config/tmux/scripts/session-switcher.sh"
    if test -x "$script"
        command "$script" $argv
    else
        echo "p: missing executable $script" >&2
        return 127
    end
end
