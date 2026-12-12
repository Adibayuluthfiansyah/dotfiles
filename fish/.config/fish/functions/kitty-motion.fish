function kitty-motion --description 'Launch Kitty with an alternate motion profile (fluid|subtle|blade|off)'
    set -l mode (test (count $argv) -gt 0; and echo $argv[1]; or echo "fluid")
    switch $mode
        case fluid
            kitty -o cursor_trail=1 -o "cursor_trail_decay=0.08 0.28" -o cursor_trail_start_threshold=0 -o cursor_trail_color=#7fc9c4 -o "cursor_blink_interval=0.55 ease-in-out" >/dev/null 2>&1 &
            disown
        case subtle
            kitty -o cursor_shape=beam -o cursor_trail=2 -o "cursor_trail_decay=0.06 0.16" -o cursor_trail_start_threshold=1 -o cursor_trail_color=#4a8b8c -o "cursor_blink_interval=0.65 ease-in-out" >/dev/null 2>&1 &
            disown
        case blade
            kitty -o cursor_trail=1 -o "cursor_trail_decay=0.14 0.48" -o cursor_trail_start_threshold=0 -o cursor_trail_color=#7fc9c4 -o "cursor_blink_interval=0.45 ease-in-out" >/dev/null 2>&1 &
            disown
        case off reduced
            kitty -o cursor_trail=0 -o cursor_blink_interval=0 >/dev/null 2>&1 &
            disown
        case '*'
            echo "Usage: kitty-motion [fluid|subtle|blade|off]" >&2
            return 1
    end
end
