"""Recolor managed files only when all six match the last approved versions."""
import fcntl
import hashlib
import json
import os
import subprocess
import tempfile
from pathlib import Path
from material import resolve

BASE = Path(__file__).resolve().parent
HOME = Path.home()
STATE = BASE / 'managed.json'


def digest(data):
    return hashlib.sha256(data).hexdigest()


def write(path, data):
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as tmp:
        tmp.write(data)
    dest = Path(tmp.name)
    try:
        if path.exists():
            dest.chmod(path.stat().st_mode & 0o777)
        dest.replace(path)
    finally:
        dest.unlink(missing_ok=True)


def target(name):
    path = (HOME / '.config' / name).resolve(strict=True)
    package = name.split('/')[0]
    expected = HOME / 'dotfiles' / package / '.config' / name
    if path != expected or path.stat().st_uid != os.getuid():
        raise RuntimeError(f'Stow ownership changed for {name}')
    return path


def refresh():
    theme = HOME / '.local/state/omarchy/current/theme/colors.toml'
    assets = resolve(theme)
    old = json.loads(STATE.read_text())
    new = {key: digest(text.encode()) for key, text in assets.items()}
    if old.keys() != new.keys():
        raise RuntimeError('Invalid Sunset manifest')
    paths = {key: target(key) for key in assets}
    for key, path in paths.items():
        if digest(path.read_bytes()) != old[key]:
            raise RuntimeError(f'Preserving local edits to {path}')
    if new == old:
        return
    changed = {}
    try:
        for key, path in paths.items():
            if old[key] != new[key]:
                data = path.read_bytes()
                if digest(data) != old[key]:
                    raise RuntimeError(f'Concurrent edit to {path}')
                write(path, assets[key].encode())
                changed[path] = data
        write(STATE, json.dumps(new, sort_keys=True).encode())
    except Exception:
        for path, data in changed.items():
            write(path, data)
        raise
    if subprocess.run(['tmux', 'has-session'], stderr=subprocess.DEVNULL).returncode == 0:
        subprocess.run(['tmux', 'source-file', str(paths['tmux/conf/theme.conf'])], check=True)


if __name__ == '__main__':
    with (BASE / '.lock').open('a') as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        refresh()
