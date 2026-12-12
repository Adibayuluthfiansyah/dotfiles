#!/usr/bin/env bash
set -euo pipefail

if ! command -v fzf >/dev/null 2>&1; then
  printf 'session-switcher: fzf is not installed.\n' >&2
  exit 127
fi

choice=$(
  {
    tmux list-sessions -F '  #{session_name}' 2>/dev/null || true
    if command -v zoxide >/dev/null 2>&1; then
      zoxide query -l 2>/dev/null | head -n 40 | sed 's|^|󰉋  |'
    fi
  } | fzf --reverse --border=none --prompt='❯ ' --header='Switch Tmux session or open project' || true
)

[ -z "${choice:-}" ] && exit 0

if [[ "$choice" == "  "* ]]; then
  target="${choice#  }"
  tmux switch-client -t "=${target}"
else
  dir="${choice#󰉋  }"
  [ -d "$dir" ] || exit 1
  raw_name="$(basename -- "$dir")"
  # Restrict session names to safe alphanumeric/underscore/hyphen characters
  name="$(printf '%s' "$raw_name" | tr -cs '[:alnum:]_-' '_' | sed 's/^_//; s/_$//')"
  [ -n "$name" ] || name="work"
  tmux has-session -t "=${name}" 2>/dev/null || tmux new-session -d -s "$name" -c "$dir"
  tmux switch-client -t "=${name}"
fi
