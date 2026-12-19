#!/usr/bin/env bash
# Move a snapshot of the focused monitor's regular workspace. Never target a scratchpad.
set -euo pipefail
die() { printf 'moveTo: %s\n' "$*" >&2; exit 1; }
[[ $# == 1 && $1 =~ ^([1-9]|10)$ ]] || die 'expected one workspace number (1–10)'
target=$1
dispatch() {
    local reply
    reply=$(hyprctl dispatch "$1") && [[ $reply == ok ]]
}

source_id=$(hyprctl -j monitors | jq -er '
    [.[] | select(.focused == true)] | select(length == 1) | .[0]
    | select(.specialWorkspace == {"address":"","name":"","type":""}
             or (.specialWorkspace.id == 0 and (.specialWorkspace.name // "") == ""))
    | .activeWorkspace.id | numbers | select(. > 0 and . == floor)
') || die 'no regular focused workspace, special workspace visible or IPC failed'
[[ $source_id =~ ^[1-9][0-9]*$ ]] || die 'invalid workspace'
[[ $source_id != "$target" ]] || exit 0

addresses=$(hyprctl -j clients | jq -er --argjson src "$source_id" '
    if type != "array" or any(.[]; (.workspace.id | type) != "number")
    then error("invalid clients") else . end
    | [.[] | select(.workspace.id == $src) | .address]
    | if any(.[]; type != "string" or (test("^0x[0-9A-Fa-f]+\\z") | not) or test("^0x0+$"))
         or length != (unique | length)
      then error("invalid window address") else join("\n") end
') || die 'cannot read a valid client list'
windows=()
if [[ -n $addresses ]]; then mapfile -t windows <<< "$addresses"; fi

failed=0
for address in "${windows[@]}"; do
    [[ $address =~ ^0x[0-9A-Fa-f]+$ ]] || die 'invalid address'
    if ! dispatch "hl.dsp.window.move({window = \"address:$address\", workspace = \"$target\", follow = false})"; then
        printf 'moveTo: failed to move %s\n' "$address" >&2
        ((++failed))
    fi
done
(( failed == 0 )) || die "$failed of ${#windows[@]} moves failed; focus unchanged"
dispatch "hl.dsp.focus({workspace = \"$target\"})" || die "moves accepted (${#windows[@]}), focus failed"
