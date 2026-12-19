"""Exercise moveTo.sh with a private fake hyprctl. No compositor connection."""
import json
from pathlib import Path
import subprocess
import tempfile

script = Path(__file__).resolve().parents[1] / "hypr/.config/hypr/scripts/moveTo.sh"
with tempfile.TemporaryDirectory() as directory:
    root = Path(directory)
    fake = root / "hyprctl"
    fake.write_text("""#!/bin/bash
case "$*" in
  '-j monitors') echo "$MONITORS";;
  '-j clients') echo "$CLIENTS";;
  dispatch*)
    echo "$2" >> "$LOG"
    if [[ -n "$BAD" && "$2" == *"$BAD"* ]]; then echo error; else echo ok; fi;;
  *) exit 2;;
esac
[[ "$*" != "$FAIL" ]]
""")
    fake.chmod(0o700)
    log = root / "calls"
    clients = [{"address": address, "workspace": {"id": i}}
               for address, i in [("0x1", 2), ("0x2", 2), ("0x3", 1), ("0x4", -99)]]

    def check(target="10", expected=0, calls=0, data=clients, special=0, active=2,
              fail="", bad="", monitors=None):
        log.write_text("")
        env = dict(PATH=f"{root}:/usr/bin", LOG=str(log), FAIL=fail, BAD=bad,
                   CLIENTS=json.dumps(data), MONITORS=json.dumps([
                       {"focused": True, "activeWorkspace": {"id": active},
                        "specialWorkspace": {"id": special}}]) if monitors is None else monitors)
        run = subprocess.run([script, *target.split()], env=env, capture_output=True, text=True)
        actions = log.read_text().splitlines()
        assert (run.returncode, len(actions)) == (expected, calls), (target, run, actions)
        return run.stderr, actions

    for arg in ("", "0", "-1", "11", "01", "1 2", "null", "1;bad"):
        check(arg, 1)
    for invalid in (None, -5, 0, "2", 1.2):
        check(active=invalid, expected=1)
    for address in (None, "0x0", "0x1\n", "0x1;bad", 123):
        check(data=[clients[0], dict(clients[1], address=address)], expected=1)
    for invalid in (None, {}, [None], [clients[0]] * 2):
        check(data=invalid, expected=1)
    check(monitors="not json", expected=1)
    # 0.57.2 omits id when the focused monitor has no special workspace.
    blank = {"address": "", "name": "", "type": ""}
    for state in (blank, None, {}, {"id": None}, {"id": 0, "name": "special:up"},
                  dict(blank, name="special:up"), {"id": -99}):
        monitors = json.dumps([{"focused": True, "activeWorkspace": {"id": 2},
                                "specialWorkspace": state}])
        check(monitors=monitors, expected=0 if state == blank else 1,
              calls=3 if state == blank else 0)
    check(special=-99, expected=1)
    check(fail="-j monitors", expected=1)
    check(fail="-j clients", expected=1)
    check("2")
    assert "focus" in check("1", data=[], calls=1)[1][0]
    err, actions = check(calls=3)
    assert not err and all('workspace = "10"' in a for a in actions)
    assert all(f"address:0x{i}" in a and "follow = false" in a
               for i, a in enumerate(actions[:2], 1))
    assert "focus" in actions[2]
    assert "1 of 2" in check(bad="0x1", calls=2, expected=1)[0]
    assert "focus failed" in check(bad="focus", calls=3, expected=1)[0]
    print("PASS: moveTo mock IPC")
