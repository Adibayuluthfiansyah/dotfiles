# Obsidian Blade — Elite: Native Fish 4.9 Prompt
# Single-subprocess Git status + control-character sanitization + Fish 4.x transient prompt
function _ob_git_fast --argument-names err success warning info
    set -l out (command git --no-optional-locks status --porcelain=v1 --branch --untracked-files=normal 2>/dev/null)
    test $status -eq 0; or return

    set -l hdr $out[1]
    set -l branch (string replace -r '^## (?:No commits yet on )?([^. ]+).*' '$1' -- "$hdr")
    # Strip any ANSI/control characters from untrusted repository branch names
    set branch (string replace -ra '[\x00-\x1f\x7f]' '' -- "$branch")
    set -l files $out[2..-1]

    set -l staged (string match -r '^[MADRC]' -- $files | count)
    set -l modified (string match -r '^.[M]' -- $files | count)
    set -l deleted (string match -r '^.[D]' -- $files | count)
    set -l untracked (string match -r '^\?\?' -- $files | count)

    set -l dirty (math $staged + $modified + $deleted + $untracked)
    echo -n "  "
    if test $dirty -gt 0
        set_color $warning; echo -n " $branch"
        test $staged -gt 0; and begin; set_color $success; echo -n " +$staged"; end
        test $modified -gt 0; and begin; set_color $warning; echo -n " ~$modified"; end
        test $deleted -gt 0; and begin; set_color $err; echo -n " -$deleted"; end
        test $untracked -gt 0; and begin; set_color $info; echo -n " ?$untracked"; end
    else
        set_color $info; echo -n " "; set_color normal; echo -n "$branch"
    end
end

function fish_prompt
    set -l last_status $status
    # Read data only. The theme hook computes contrast once per switch.
    set -l palette "$HOME/.local/state/omarchy/current/theme/m1-prompt.colors"
    set -l colors
    set -l syntax
    if test -r "$palette"
        begin
            read -a colors
            read -a syntax
        end < "$palette"
    end
    if test (count $colors) -ne 8
        set colors cyan brblack normal normal red green yellow cyan
    end
    if status is-interactive; and test "$colors $syntax" != "$__m1_syntax_palette"
        # A running shell may still have the previous conf.d file in memory.
        functions -q __m1_syntax; or source "$__fish_config_dir/conf.d/10-colors.fish"
        __m1_syntax $colors $syntax
    end
    set -l accent $colors[1]
    set -l edge $colors[2]
    set -l muted $colors[3]
    set -l ink $colors[4]
    set -l err $colors[5]
    set -l success $colors[6]
    set -l warning $colors[7]
    set -l info $colors[8]
    if contains -- --final-rendering $argv
        set_color $muted
        test $last_status -ne 0; and set_color $err
        echo -n "❯ "; set_color normal; return
    end

    set -l cols (test -n "$COLUMNS"; and echo $COLUMNS; or echo 100)
    set -l rail $edge; set -l glyph $success
    if test $last_status -ne 0
        set rail $err; set glyph $err
    end

    set -l short_path (prompt_pwd --dir-length=1 --full-length-dirs=(test $cols -lt 68; and echo 1; or echo 2))
    set short_path (string replace -ra '[\x00-\x1f\x7f]' '' -- "$short_path")
    set -l base (path basename -- "$short_path")
    set -l parent (path dirname -- "$short_path")

    if test $cols -lt 68
        set_color $accent; echo -n "󰉋 "
        if test "$parent" != "." -a "$parent" != "$short_path"
            set_color $muted; echo -n "$parent/"
        end
        set_color --bold $ink; echo -n "$base "
        test $last_status -ne 0; and begin; set_color --bold $err; echo -n " $last_status "; end
        set_color --bold $glyph; echo -n "❯ "; set_color normal; return
    end

    set_color $rail; echo -n "╭─ "
    if test (id -u) -eq 0
        set_color --bold $err; echo -n "󰌾 root "
    else if set -q SSH_CONNECTION
        set_color $warning; echo -n "󰣀 "(prompt_hostname)" "
    end

    set_color $accent; echo -n "󰉋 "
    if test "$parent" != "." -a "$parent" != "$short_path"
        set_color $muted; echo -n "$parent/"
    end
    set_color --bold $ink; echo -n "$base"; set_color normal

    _ob_git_fast $err $success $warning $info
    if set -q VIRTUAL_ENV
        set -l venv (string replace -ra '[\x00-\x1f\x7f]' '' -- (path basename -- "$VIRTUAL_ENV"))
        set_color $muted; echo -n "   $venv"
    end
    if set -q CMD_DURATION; and test $CMD_DURATION -ge 1000
        set -l secs (math -s1 "$CMD_DURATION / 1000")
        set_color $muted; echo -n "  󰔟 "$secs" s"
    end

    echo ""
    set_color $rail; echo -n "╰─ "
    if test $last_status -ne 0
        set_color --bold $err; echo -n " $last_status "
    end
    set_color --bold $glyph; echo -n "❯ "; set_color normal
end

function fish_right_prompt
end
