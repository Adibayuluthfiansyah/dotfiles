# Use the same contrast-adjusted palette as the prompt, including inside Tmux.
status is-interactive; or return

function __m1_syntax --argument-names accent edge muted ink err success warning info fg hint selection selected cmd option
    if test (count $argv) -ne 14
        set fg normal
        set hint brblack
        set selection blue
        set selected brwhite
        set cmd brcyan
        set option brblue
    end
    set -g fish_color_normal $fg
    set -g fish_color_command $cmd --bold
    set -g fish_color_builtin $cmd --bold
    set -g fish_color_function $cmd --bold
    set -g fish_color_keyword $success
    set -g fish_color_quote $warning
    set -g fish_color_redirection $info
    set -g fish_color_end $info
    set -g fish_color_error $err --bold
    set -g fish_color_param $fg
    set -g fish_color_option $option
    set -g fish_color_comment $muted
    set -g fish_color_operator $info
    set -g fish_color_escape $warning
    set -g fish_color_autosuggestion $hint
    set -g fish_color_valid_path --underline $success
    set -g fish_color_selection --background=$selection $selected
    set -g fish_color_search_match --background=$selection $selected --bold
    set -g fish_color_history_current $accent --bold
    set -g fish_color_cancel $err

    set -g fish_pager_color_background --background=normal
    set -g fish_pager_color_secondary_background --background=normal
    set -g fish_pager_color_secondary_prefix $cmd --bold
    set -g fish_pager_color_secondary_completion $fg
    set -g fish_pager_color_secondary_description $muted
    set -g fish_pager_color_progress $accent
    set -g fish_pager_color_prefix $cmd --bold
    set -g fish_pager_color_completion $fg
    set -g fish_pager_color_description $muted
    set -g fish_pager_color_selected_background --background=$selection
    set -g fish_pager_color_selected_prefix $selected --bold --underline
    set -g fish_pager_color_selected_completion $selected
    set -g fish_pager_color_selected_description $selected
    set -g __m1_syntax_palette "$argv"
end
