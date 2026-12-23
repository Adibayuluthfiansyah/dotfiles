set -g status on
set -g status-interval 5
set -g status-left-length 32
set -g status-right-length 46
set -g window-status-separator '  '
set -g status-style 'bg=default,fg=@fg@'
set -g pane-border-lines single
set -g pane-border-style 'fg=@shade@'
set -g pane-active-border-style 'fg=@pane@'
set -g message-style 'fg=@bg@,bg=@ink@,bold'
set -g message-command-style 'fg=@ink@,bg=@seat@'
set -g mode-style 'fg=@bg@,bg=@accent@,bold'
set -g popup-border-style 'fg=@accent@'
set -g popup-border-lines rounded
set -g status-position top
set -g status-justify centre
set -g pane-border-status top
set -g pane-border-format '#{?pane_active,#[fg=@ink@ bg=@seat@]  ,#[fg=@quiet@]  }#{pane_index}  #{?#{>=:#{pane_width},25},#{=16:pane_current_command},#{=8:pane_current_command}}  '
set -g status-left '#{?client_prefix,#[reverse bold] PREFIX #[default] ,#[fg=@accent@] ◓ #[fg=@ink@ bold]#{?#{>=:#{client_width},100},#{=14:session_name},#{=8:session_name}}#[default]}  '
set -g window-status-format '#[fg=@quiet@]#I #{?#{>=:#{client_width},100},#{=16:window_name},#{=6:window_name}}#{?window_bell_flag,#[fg=red bold] !,#{?window_activity_flag,#[fg=yellow bold] •,}}'
set -g window-status-current-format '#[fg=@accent@]#[fg=@bg@ bg=@accent@ bold]#I#[fg=@ink@ bg=@seat@ nobold] #{?#{>=:#{client_width},100},#{=16:window_name},#{=6:window_name}}#{?window_zoomed_flag,  ZOOM,} #[fg=@seat@ bg=default]#[default]'
set -g status-right '#{?pane_in_mode,#[reverse bold] COPY #[default] ,}#{?pane_floating_flag,FLOAT ,}#{?#{>=:#{client_width},100},#[fg=@quiet@]  #{=18:#{b:pane_current_path}}  ,}#{?#{>=:#{client_width},100},#[fg=@accent@]╱ #[fg=@ink@ bold]%H:%M ,}'
