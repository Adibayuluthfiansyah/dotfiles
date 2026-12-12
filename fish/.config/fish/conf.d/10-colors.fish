# ~/.config/fish/conf.d/10-colors.fish — Obsidian Blade Elite Syntax Highlighting
# Skip in non-interactive shells; zero per-keystroke subprocess overhead.
status is-interactive; or return

set -g fish_color_normal d8e4e6
set -g fish_color_command 7fc9c4 --bold
set -g fish_color_keyword a9dc76
set -g fish_color_quote e5b567
set -g fish_color_redirection 78dce8
set -g fish_color_end 78dce8
set -g fish_color_error ff6188 --bold
set -g fish_color_param c8d8da
set -g fish_color_option a9dc76
set -g fish_color_comment 5c7876
set -g fish_color_operator 78dce8
set -g fish_color_escape e5b567
set -g fish_color_autosuggestion 527074
set -g fish_color_valid_path --underline a9dc76
set -g fish_color_selection --background=1a363e e8f3f2
set -g fish_color_search_match --background=1a363e 7fc9c4
set -g fish_pager_color_prefix 7fc9c4 --bold
set -g fish_pager_color_completion c8d8da
set -g fish_pager_color_description 78989b
set -g fish_pager_color_selected_background --background=1a363e
set -g fish_pager_color_selected_prefix a9dc76 --bold
