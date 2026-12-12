# Obsidian Blade — Elite: Native Fish 4.9 Prompt
# Single-subprocess Git status + control-character sanitization + Fish 4.x transient prompt
function _ob_git_fast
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
        set_color e5b567; echo -n " $branch"
        test $staged -gt 0; and begin; set_color a9dc76; echo -n " +$staged"; end
        test $modified -gt 0; and begin; set_color e5b567; echo -n " ~$modified"; end
        test $deleted -gt 0; and begin; set_color ff6188; echo -n " -$deleted"; end
        test $untracked -gt 0; and begin; set_color 78dce8; echo -n " ?$untracked"; end
    else
        set_color a9dc76; echo -n " $branch"
    end
end

function fish_prompt
    set -l last_status $status
    if contains -- --final-rendering $argv
        set_color 7fc9c4; echo -n "❯ "; set_color normal; return
    end

    set -l cols (test -n "$COLUMNS"; and echo $COLUMNS; or echo 100)
    set -l acc 7fc9c4; set -l rail 315c5c; set -l glyph a9dc76
    if test $last_status -ne 0
        set acc ff6188; set rail ff6188; set glyph ff6188
    end

    set -l short_path (prompt_pwd --dir-length=1 --full-length-dirs=(test $cols -lt 68; and echo 1; or echo 2))
    set short_path (string replace -ra '[\x00-\x1f\x7f]' '' -- "$short_path")
    set -l base (path basename -- "$short_path")
    set -l parent (path dirname -- "$short_path")

    if test $cols -lt 68
        set_color $acc; echo -n "󰉋 "
        if test "$parent" != "." -a "$parent" != "$short_path"
            set_color 78989b; echo -n "$parent/"
        end
        set_color --bold e8f3f2; echo -n "$base "
        test $last_status -ne 0; and begin; set_color --bold ff6188; echo -n " $last_status "; end
        set_color --bold $glyph; echo -n "❯ "; set_color normal; return
    end

    set_color --bold $rail; echo -n "┏─ "
    if test (id -u) -eq 0
        set_color --bold ff6188; echo -n "󰌾 root "
    else if set -q SSH_CONNECTION
        set_color e5b567; echo -n "󰣀 "(prompt_hostname)" "
    end

    set_color $acc; echo -n "󰉋 "
    if test "$parent" != "." -a "$parent" != "$short_path"
        set_color 78989b; echo -n "$parent/"
    end
    set_color --bold e8f3f2; echo -n "$base"; set_color normal

    _ob_git_fast
    if set -q VIRTUAL_ENV
        set -l venv (string replace -ra '[\x00-\x1f\x7f]' '' -- (path basename -- "$VIRTUAL_ENV"))
        set_color 78dce8; echo -n "   $venv"
    end
    if set -q CMD_DURATION; and test $CMD_DURATION -ge 1000
        set -l secs (math -s1 "$CMD_DURATION / 1000")
        set_color 78989b; echo -n "  󰔟 "$secs"s"
    end

    echo ""
    set_color --bold $rail; echo -n "┗─ "
    if test $last_status -ne 0
        set_color --bold ff6188; echo -n " $last_status "
    end
    set_color --bold $glyph; echo -n "❯ "; set_color normal
end

function fish_right_prompt
end
