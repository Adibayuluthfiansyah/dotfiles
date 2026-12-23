#!/usr/bin/env bash
# Read-only post-upgrade health check for MORN1NGST4R dotfiles.
# Never reloads services, switches themes, writes managed.json, or mutates system state.
set -uo pipefail

REPO="${1:-$(cd "$(dirname "$0")/.." && pwd)}"
LIVE_CFG="${2:-$HOME/.config}"
FAILS=0
PASSES=0
SKIPS=0

report() {
  local status="$1" name="$2" detail="${3:-}"
  printf '[%-10s] %s%s\n' "$status" "$name" "${detail:+ — $detail}"
  case "$status" in
    PASS) PASSES=$((PASSES + 1)) ;;
    FAIL) FAILS=$((FAILS + 1)) ;;
    SKIP|UNVERIFIED|BLOCKED) SKIPS=$((SKIPS + 1)) ;;
  esac
}

# 1. Lua syntax across all Hyprland modules
if command -v luac >/dev/null 2>&1; then
  lua_err=""
  while IFS= read -r -d '' f; do
    if ! out=$(luac -p "$f" 2>&1); then
      lua_err+="$f: $out; "
    fi
  done < <(find "$REPO/hypr/.config/hypr" -name '*.lua' -print0)
  if [[ -z "$lua_err" ]]; then report PASS "lua-syntax" "all Hyprland Lua files valid"
  else report FAIL "lua-syntax" "$lua_err"; fi
else
  report BLOCKED "lua-syntax" "luac not installed"
fi

# 2. Offline regression suites
for suite in "bindings:lua $REPO/tests/bindings.lua" "obsidian:lua $REPO/tests/obsidian.lua" "move-workspace:python3 -B $REPO/tests/move-workspace.py"; do
  name="${suite%%:*}"
  cmd="${suite#*:}"
  if out=$(cd "$REPO" && $cmd 2>&1); then
    report PASS "test-$name" "$(printf '%s' "$out" | tail -n 1)"
  else
    report FAIL "test-$name" "$(printf '%s' "$out" | tail -n 1)"
  fi
done

# 3. Git diff whitespace/conflict check (read-only)
if git -C "$REPO" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  if out=$(git -C "$REPO" diff --check 2>&1) && [[ -z "$out" ]]; then
    report PASS "git-diff-check" "clean"
  else
    report FAIL "git-diff-check" "$(printf '%s' "$out" | head -n 1)"
  fi
else
  report SKIP "git-diff-check" "not a git checkout"
fi

# 4. Plugin manifests & omarchy-plugin-validate (every plugin checked individually; no masking)
plugin_fails=0
plugin_checked=0
for p in "$REPO"/omarchy/.config/omarchy/plugins/adibayu.*; do
  [[ -d "$p" ]] || continue
  plugin_checked=$((plugin_checked + 1))
  pname=$(basename "$p")
  if ! python3 -c 'import json, sys; json.load(open(sys.argv[1]))' "$p/manifest.json" 2>/dev/null; then
    report FAIL "plugin-manifest:$pname" "invalid or missing manifest.json"
    plugin_fails=$((plugin_fails + 1))
    continue
  fi
  if command -v omarchy-plugin-validate >/dev/null 2>&1; then
    out=$(omarchy-plugin-validate "$p" 2>&1)
    rc=$?
    if [[ $rc -ne 0 || -n "$out" ]]; then
      report FAIL "plugin-validate:$pname" "${out:-exit $rc}"
      plugin_fails=$((plugin_fails + 1))
    else
      report PASS "plugin-validate:$pname" "valid"
    fi
  else
    report SKIP "plugin-validate:$pname" "omarchy-plugin-validate unavailable"
  fi
done
if [[ $plugin_checked -eq 0 ]]; then report FAIL "plugins-discovery" "no adibayu.* plugins found"; fi

STRIP="$REPO/omarchy/.config/omarchy/plugins/adibayu.workspaces/shoreline/IndexStrip.qml"
if [[ -r "$STRIP" ]] && grep -Eq 'id: orbPlate$' "$STRIP" && grep -q 'const shade = g.createRadialGradient' "$STRIP" && ! grep -Eq 'solar_lens|solarShader' "$STRIP"; then
  report PASS "solar-canvas" "Canvas plate present, no lens shader dependency"
else
  report FAIL "solar-canvas" "check the active Solar Shoreline material"
fi

# 6. Fastfetch JSON validity & read-only Sunset template consistency
if python3 - "$REPO" <<'PYEOF'
import json, sys
from pathlib import Path
repo = Path(sys.argv[1])
for p in sorted((repo / "fastfetch/.config/fastfetch").glob("*.jsonc")):
    json.loads(p.read_text())
for p in sorted((repo / "tools/sunset/plates/Volumetric").glob("*.jsonc")):
    json.loads(p.read_text())
PYEOF
then
  report PASS "fastfetch-json" "all templates and generated configs parse cleanly"
else
  report FAIL "fastfetch-json" "invalid JSON in Fastfetch config or Volumetric plate"
fi

THEME_TOML="$HOME/.local/state/omarchy/current/theme/colors.toml"
if [[ -r "$THEME_TOML" ]]; then
  if python3 - "$REPO" "$THEME_TOML" <<'PYEOF'
import hashlib, sys
from pathlib import Path
repo, theme = Path(sys.argv[1]), Path(sys.argv[2])
sys.path.insert(0, str(repo / "tools/sunset"))
import material
assets = material.resolve(theme)
mismatches = []
for name, expected in assets.items():
    pkg = name.split("/")[0]
    actual = (repo / pkg / ".config" / name).read_bytes()
    if hashlib.sha256(actual).hexdigest() != hashlib.sha256(expected.encode()).hexdigest():
        mismatches.append(name)
if mismatches:
    print("drift: " + ", ".join(mismatches))
    sys.exit(1)
PYEOF
  then
    report PASS "sunset-consistency" "all 6 managed outputs match active palette (read-only)"
  else
    report FAIL "sunset-consistency" "output differs from active theme template resolution"
  fi
else
  report SKIP "sunset-consistency" "active colors.toml not present"
fi

# 7. Symlink integrity (no broken links under live ~/.config targets)
broken=""
for d in hypr fish tmux bat omarchy/plugins; do
  if [[ -e "$LIVE_CFG/$d" || -L "$LIVE_CFG/$d" ]]; then
    b=$(find "$LIVE_CFG/$d" -maxdepth 2 -xtype l 2>/dev/null || true)
    [[ -n "$b" ]] && broken+="$b "
  fi
done
if [[ -z "$broken" ]]; then report PASS "symlinks" "no broken symlinks in live targets"
else report FAIL "symlinks" "broken links: $broken"; fi

# 8. Live Hyprland configerrors & Hyprglass plugin status (when session reachable)
if command -v hyprctl >/dev/null 2>&1 && hyprctl version >/dev/null 2>&1; then
  errs=$(hyprctl configerrors 2>&1 | tr -d '\r\n')
  if [[ -z "$errs" ]]; then
    report PASS "hyprctl-configerrors" "0 errors"
  else
    report FAIL "hyprctl-configerrors" "$errs"
  fi
  if hyprctl plugin list 2>/dev/null | grep -q "Plugin hyprglass"; then
    report PASS "hyprglass-plugin" "loaded"
  else
    report UNVERIFIED "hyprglass-plugin" "not loaded (optional ABI-pinned plugin)"
  fi
else
  report SKIP "hyprctl-live" "no reachable Hyprland session"
fi

if [[ -n ${QML_SINCE:-} ]]; then
  if ! out=$(journalctl --user -b --since "$QML_SINCE" --no-pager -o cat -t omarchy-shell 2>/dev/null); then
    report UNVERIFIED "qml-window" "journal unavailable or invalid QML_SINCE"
  elif grep -Eq '(Bar|Osd|BarWidget|IndexStrip|Service)\.qml.*(Binding loop detected|pluginBarApiFor|TypeError|ReferenceError|is not a type)' <<<"$out"; then
    report UNVERIFIED "qml-window" "inspect recent QML warnings in the user journal"
  else
    report PASS "qml-window" "no matching warnings in the selected journal interval"
  fi
fi

printf '\nSummary: PASS=%d FAIL=%d SKIP/UNVERIFIED=%d\n' "$PASSES" "$FAILS" "$SKIPS"
[[ $FAILS -eq 0 ]]
