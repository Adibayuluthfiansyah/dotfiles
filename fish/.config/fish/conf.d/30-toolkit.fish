# ~/.config/fish/conf.d/30-toolkit.fish — Obsidian Developer Toolkit
# Scoped strictly to interactive Fish shells; non-interactive scripts, AGY, Codex, and UWSM stay untouched.
status is-interactive; or return

# Interactive editor & Bat / Man-page integration
if type -q nvim
    set -gx EDITOR nvim
    set -gx VISUAL nvim
end

if type -q bat
    set -gx BAT_THEME "Monokai Extended"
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
--bind='ctrl-/:toggle-preview' \
--color=bg+:#0F2129,bg:-1,spinner:#7FC9C4,hl:#A9DC76 \
--color=fg:#C8DCDA,header:#527074,info:#E5B567,pointer:#7FC9C4 \
--color=marker:#A9DC76,fg+:#E0EFEC,prompt:#7FC9C4,hl+:#A9DC76 \
--color=border:#2B454B,gutter:-1,query:#E0EFEC,separator:#1E353B,label:#B5DFDC"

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
