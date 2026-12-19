function fsearch --description 'Interactive ripgrep + FZF source-code search with bounded Bat preview'
    if not type -q rg; or not type -q fzf; or not type -q bat; or not type -q nvim
        echo "fsearch: requires rg, fzf, bat and nvim" >&2
        return 127
    end

    set -l initial_query (string join ' ' -- $argv)
    set -l rg_flags --column --line-number --no-heading --color=always --smart-case --hidden --glob '!.git' --glob '!node_modules' --glob '!target' --glob '!*.env*' --glob '!*.key' --glob '!*.pem' --glob '!*id_rsa*' --glob '!*id_ed25519*'

    set -l selected (
        command rg $rg_flags -- "$initial_query" 2>/dev/null | \
        fzf --ansi \
            --delimiter=':' \
            --border-label=' Ripgrep Search ' \
            --header='Enter open in nvim · Ctrl+/ preview' \
            --preview-window='right:55%:border-left:+{2}+3/3:~3' \
            --preview 'bat --style=numbers --color=always --highlight-line {2} --line-range=:200 -- {1} 2>/dev/null'
    )

    test -z "$selected"; and return 0
    set -l parts (string split -m 2 ':' -- "$selected")
    if test (count $parts) -ge 2
        nvim "+$parts[2]" -- "$parts[1]"
    end
end
