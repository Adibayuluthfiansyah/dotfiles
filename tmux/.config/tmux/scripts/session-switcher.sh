#!/usr/bin/env bash
# ~/.config/tmux/scripts/session-switcher.sh — Obsidian Unified Project & Session Picker
# Works inside Tmux (switch-client) and outside Tmux (attach-session, never nested).
set -euo pipefail

if ! command -v fzf >/dev/null 2>&1; then
  printf 'session-switcher: fzf is not installed.\n' >&2
  exit 127
fi

TMUX_BIN=(tmux)
if [ -n "${TMUX_PICKER_SOCKET:-}" ]; then
  TMUX_BIN=(tmux -L "$TMUX_PICKER_SOCKET")
fi

# Preview helper mode (invoked on-demand by fzf --preview; zero startup scan, zero network)
if [ "${1:-}" = "--preview" ]; then
  kind="${2:-}"
  label="${3:-}"
  dir="${4:-}"

  if [ "$kind" = "S" ]; then
    sess="$label"
    printf '\033[1;38;2;127;201;196m  TMUX SESSION\033[0m  \033[1;38;2;224;239;236m%s\033[0m\n' "$sess"
    printf '\033[38;2;82;112;116m%s\033[0m\n' "$dir"
    printf '\033[38;2;43;69;75m────────────────────────────────────────\033[0m\n'
    "${TMUX_BIN[@]}" list-windows -t "=${sess}" -F '  #{?window_active,◆,·} #{window_index}: #{window_name} (#{pane_current_command})' 2>/dev/null | head -n 12 || true
    printf '\n'
  else
    printf '\033[1;38;2;169;220;118m󰉋  PROJECT\033[0m  \033[1;38;2;224;239;236m%s\033[0m\n' "$label"
    printf '\033[38;2;82;112;116m%s\033[0m\n' "$dir"
    printf '\033[38;2;43;69;75m────────────────────────────────────────\033[0m\n'
  fi

  if [ -d "$dir" ]; then
    if git -C "$dir" --no-optional-locks rev-parse --is-inside-work-tree >/dev/null 2>&1; then
      branch="$(git -C "$dir" --no-optional-locks rev-parse --abbrev-ref HEAD 2>/dev/null || echo 'detached')"
      printf '\033[38;2;127;201;196m %s\033[0m\n' "$branch"
      git -C "$dir" --no-optional-locks status -sb 2>/dev/null | sed -n '2,12p' || true
      printf '\n'
    fi
    if command -v eza >/dev/null 2>&1; then
      eza --icons=always --color=always --group-directories-first -a -L 1 -- "$dir" 2>/dev/null | head -n 30 || true
    else
      ls -la -- "$dir" 2>/dev/null | head -n 30 || true
    fi
  else
    printf '\033[38;2;255;97;136m  [directory not found]\033[0m\n'
  fi
  exit 0
fi

# Collect active Tmux sessions and Zoxide projects (deduplicated by path)
declare -A seen_paths=()
candidates="$(
  while IFS=$'\t' read -r s_name s_path; do
    [ -z "$s_name" ] && continue
    seen_paths["$s_path"]=1
    printf 'S\t%s\t%s\t  %-22s %s\n' "$s_name" "$s_path" "$s_name" "$s_path"
  done < <("${TMUX_BIN[@]}" list-sessions -F '#{session_name}	#{session_path}' 2>/dev/null || true)

  if command -v zoxide >/dev/null 2>&1; then
    while IFS= read -r z_dir; do
      [ -z "$z_dir" ] && continue
      [ -d "$z_dir" ] || continue
      if [ -n "${seen_paths[$z_dir]:-}" ]; then
        continue
      fi
      seen_paths["$z_dir"]=1
      printf 'D\t%s\t%s\t󰉋  %s\n' "$(basename -- "$z_dir")" "$z_dir" "$z_dir"
    done < <(zoxide query -l 2>/dev/null | head -n 60)
  fi
)"

if [ -z "$candidates" ]; then
  printf 'session-switcher: no active sessions or zoxide projects found.\n' >&2
  exit 0
fi

self_path="$(readlink -f -- "$0")"

choice="$(
  printf '%s\n' "$candidates" | \
  fzf \
    --layout=reverse \
    --border=none \
    --info=inline-right \
    --prompt='❯ ' \
    --pointer='▎' \
    --marker='◆' \
    --separator='─' \
    --scrollbar='│' \
    --with-shell='sh -c' \
    --bind='ctrl-/:toggle-preview' \
    --color='bg+:#0F2129,bg:-1,spinner:#7FC9C4,hl:#A9DC76,fg:#C8DCDA,header:#527074,info:#E5B567,pointer:#7FC9C4,marker:#A9DC76,fg+:#E0EFEC,prompt:#7FC9C4,hl+:#A9DC76,border:#2B454B,gutter:-1,query:#E0EFEC,separator:#1E353B,label:#B5DFDC' \
    --delimiter=$'\t' \
    --with-nth=4 \
    --header='Enter attach/switch · Ctrl+/ preview · Esc cancel' \
    --preview-window='right:52%:border-left:wrap' \
    --preview "'$self_path' --preview {1} {2} {3}" || true
)"

[ -z "${choice:-}" ] && exit 0

IFS=$'\t' read -r kind label dir _display <<< "$choice"

sanitize_name() {
  local raw="$1"
  local cleaned
  cleaned="$(printf '%s' "$raw" | tr -cs '[:alnum:]_-' '_' | sed 's/^_//; s/_$//')"
  printf '%s' "${cleaned:-work}"
}

attach_or_switch() {
  local target="$1"
  if [ -n "${TMUX:-}" ] && [ -z "${TMUX_PICKER_SOCKET:-}" ]; then
    "${TMUX_BIN[@]}" switch-client -t "=${target}"
  else
    exec "${TMUX_BIN[@]}" attach-session -t "=${target}"
  fi
}

if [ "$kind" = "S" ]; then
  attach_or_switch "$label"
else
  if [ ! -d "$dir" ]; then
    printf 'session-switcher: directory no longer exists: %s\n' "$dir" >&2
    exit 1
  fi

  base_name="$(sanitize_name "$(basename -- "$dir")")"
  name="$base_name"

  # Handle duplicate basenames: reuse if same path, otherwise disambiguate with parent directory
  if "${TMUX_BIN[@]}" has-session -t "=${name}" 2>/dev/null; then
    existing_path="$("${TMUX_BIN[@]}" display-message -p -t "=${name}" '#{session_path}' 2>/dev/null || true)"
    real_existing="$(readlink -f -- "$existing_path" 2>/dev/null || printf '%s' "$existing_path")"
    real_target="$(readlink -f -- "$dir" 2>/dev/null || printf '%s' "$dir")"
    if [ "$real_existing" != "$real_target" ]; then
      parent_name="$(sanitize_name "$(basename -- "$(dirname -- "$dir")")")"
      name="${parent_name}_${base_name}"
      if ! "${TMUX_BIN[@]}" has-session -t "=${name}" 2>/dev/null; then
        "${TMUX_BIN[@]}" new-session -d -s "$name" -c "$dir"
      fi
    fi
  else
    "${TMUX_BIN[@]}" new-session -d -s "$name" -c "$dir"
  fi

  attach_or_switch "$name"
fi
