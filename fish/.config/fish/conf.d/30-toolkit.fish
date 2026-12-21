# ~/.config/fish/conf.d/30-toolkit.fish — Obsidian Developer Toolkit
# Scoped strictly to interactive Fish shells; non-interactive scripts, AGY, Codex, and UWSM stay untouched.
status is-interactive; or return

# The theme hook rewrites these files atomically. Respect explicit user overrides.
set -l devkit "$HOME/.local/state/morn1ngst4r/devkit"
if not set -q FZF_DEFAULT_OPTS_FILE; and test -r "$devkit/fzf"
    set -gx FZF_DEFAULT_OPTS_FILE "$devkit/fzf"
end
set -l lg "$HOME/.config/lazygit/config.yml"
if test -n "$XDG_CONFIG_HOME"
    set lg "$XDG_CONFIG_HOME/lazygit/config.yml"
end
if not set -q LG_CONFIG_FILE; and not set -q CONFIG_DIR; and test -r "$lg"; and test -r "$devkit/lazygit.yml"
    set -gx LG_CONFIG_FILE "$lg,$devkit/lazygit.yml"
end

# Interactive editor & Bat / Man-page integration
if type -q nvim
    set -gx EDITOR nvim
    set -gx VISUAL nvim
end

if type -q bat
    # Bat previews are piped, so terminal background detection is unreliable.
    function __m1_bat_theme --on-variable __m1_syntax_palette
        set -l mode "$HOME/.local/state/morn1ngst4r/devkit/bat-theme"
        if test -r "$mode"; and read -l value < "$mode"; and test "$value" = GitHub
            set -gx BAT_THEME GitHub
        else
            set -gx BAT_THEME ansi
        end
    end
    __m1_bat_theme
    set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"
    set -gx MANROFFOPT "-c"
end

# FZF — Obsidian Fuzzy Interface (global visual tokens only; context-specific previews below)
if type -q fzf
    if type -q fd
        set -gx FZF_DEFAULT_COMMAND "fd --type f --hidden --strip-cwd-prefix --exclude .git --exclude node_modules --exclude target --exclude dist --exclude build --exclude .next --exclude .cache --exclude .venv --exclude __pycache__ --exclude '.env*' --exclude '*.key' --exclude '*.pem' --exclude '*.p12' --exclude '*.pfx' --exclude 'id_rsa*' --exclude 'id_ed25519*' --exclude '.npmrc' --exclude '.netrc' --exclude 'credentials*' --exclude 'secrets*'"
        set -gx FZF_CTRL_T_COMMAND "$FZF_DEFAULT_COMMAND"
        set -gx FZF_ALT_C_COMMAND "fd --type d --hidden --strip-cwd-prefix --exclude .git --exclude node_modules --exclude target --exclude dist --exclude build --exclude .next --exclude .cache --exclude .venv --exclude __pycache__"
    end

    set -gx FZF_DEFAULT_OPTS "\
--height=55% \
--layout=reverse \
--border=rounded \
--info=inline-right \
--prompt='❯ ' \
--pointer='▎' \
--marker='◆' \
--separator='─' \
--scrollbar='│' \
--with-shell='sh -c' \
--bind='ctrl-/:toggle-preview'"

    # File picker (Ctrl+T): bounded Bat preview with sensitive-file guard
    set -gx FZF_CTRL_T_OPTS "\
--border-label=' Files ' \
--header='Ctrl+/ preview · Tab multi' \
--preview-window='right:55%:border-left:wrap' \
--preview 'case {} in *.env*|*/*.env*|*.key|*.pem|*.p12|*.pfx|*id_rsa*|*id_ed25519*|*.npmrc|*.netrc|*secret*|*credential*) printf \"  [protected file — preview blocked]\\n\" ;; *) if [ -d {} ]; then eza --tree --level=2 --icons=always --color=always -- {} 2>/dev/null | head -n 120; else bat --style=numbers --color=always --line-range=:120 -- {} 2>/dev/null; fi ;; esac'"

    # Directory picker (Alt+C): bounded Eza tree preview
    set -gx FZF_ALT_C_OPTS "\
--border-label=' Directories ' \
--header='Ctrl+/ preview' \
--preview-window='right:50%:border-left' \
--preview 'eza --tree --level=2 --icons=always --color=always -- {} 2>/dev/null | head -n 120'"

    # History picker (Ctrl+R): clean command-only list (no Bat file preview)
    set -gx FZF_CTRL_R_OPTS "\
--border-label=' History ' \
--header='Enter run · Ctrl+Y copy' \
--bind='ctrl-y:execute-silent(printf %s {2..} | wl-copy)+abort'"
end
