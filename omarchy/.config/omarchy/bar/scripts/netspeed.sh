#!/usr/bin/env bash
# Hardened pure-Bash network speed probe (<5ms, 0 sleep, 0 awk/cat/ip forks)
# Safe against interface switching, suspend/resume, counter reset, corrupt state & concurrency.
set -u

STATE_FILE="${OMARCHY_NETSPEED_STATE:-${XDG_RUNTIME_DIR:-/tmp}/omarchy-netspeed.state}"
ROUTE_FILE="${OMARCHY_NETSPEED_ROUTE:-/proc/net/route}"
SYS_NET="${OMARCHY_NETSPEED_SYSNET:-/sys/class/net}"

IFACE=""
if [[ -r "$ROUTE_FILE" ]]; then
  while read -r dev dest _rest; do
    if [[ "$dest" == "00000000" ]]; then
      IFACE="$dev"
      break
    fi
  done < "$ROUTE_FILE"
fi

if [[ -z "$IFACE" || ! -r "$SYS_NET/$IFACE/statistics/rx_bytes" || ! -r "$SYS_NET/$IFACE/statistics/tx_bytes" ]]; then
  printf '{"text": "↑  --.-  ↓  --.-", "tooltip": "Offline (no default route)"}\n'
  exit 0
fi

read -r RX < "$SYS_NET/$IFACE/statistics/rx_bytes" || RX=0
read -r TX < "$SYS_NET/$IFACE/statistics/tx_bytes" || TX=0
[[ "$RX" =~ ^[0-9]+$ ]] || RX=0
[[ "$TX" =~ ^[0-9]+$ ]] || TX=0

IFS=. read -r SEC USEC <<< "$EPOCHREALTIME"
NOW_MS=$(( 10#$SEC * 1000 + 10#${USEC:0:3} ))

DRX=0
DTX=0
if [[ -r "$STATE_FILE" ]]; then
  read -r PREV_IFACE PREV_MS PREV_RX PREV_TX < "$STATE_FILE" 2>/dev/null || true
  if [[ "${PREV_IFACE:-}" == "$IFACE" \
     && "${PREV_MS:-}" =~ ^[0-9]+$ \
     && "${PREV_RX:-}" =~ ^[0-9]+$ \
     && "${PREV_TX:-}" =~ ^[0-9]+$ ]]; then
    DT_MS=$(( NOW_MS - PREV_MS ))
    # Guard against suspend/resume (>30s) and rapid duplicate calls (<50ms) and counter reset (RX < PREV_RX)
    if (( DT_MS > 50 && DT_MS < 30000 )); then
      (( RX >= PREV_RX )) && DRX=$(( (RX - PREV_RX) * 1000 / DT_MS ))
      (( TX >= PREV_TX )) && DTX=$(( (TX - PREV_TX) * 1000 / DT_MS ))
    fi
  fi
fi

# Atomic state update via PID-unique temp file in same directory (concurrency-safe)
TMP_STATE="${STATE_FILE}.tmp.$$"
if printf '%s %s %s %s\n' "$IFACE" "$NOW_MS" "$RX" "$TX" > "$TMP_STATE" 2>/dev/null; then
  mv -f "$TMP_STATE" "$STATE_FILE" 2>/dev/null || rm -f "$TMP_STATE"
fi

fmt_tab() {
  local b=$1
  if (( b >= 1048576 )); then
    local whole=$(( b / 1048576 ))
    local frac=$(( (b % 1048576) * 10 / 1048576 ))
    printf '%3d.%dM' "$whole" "$frac"
  elif (( b >= 1024 )); then
    local whole=$(( b / 1024 ))
    local frac=$(( (b % 1024) * 10 / 1024 ))
    if (( whole >= 100 )); then
      printf '%4d K' "$whole"
    else
      printf '%2d.%d K' "$whole" "$frac"
    fi
  else
    printf '%4d B' "$b"
  fi
}

UP=$(fmt_tab "$DTX")
DOWN=$(fmt_tab "$DRX")
printf '{"text": "↑ %s  ↓ %s", "tooltip": "%s — up %s/s · down %s/s"}\n' "$UP" "$DOWN" "$IFACE" "$UP" "$DOWN"
