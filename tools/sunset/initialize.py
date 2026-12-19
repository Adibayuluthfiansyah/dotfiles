"""Create the first private manifest from a reviewed, matching checkout."""
from hashlib import sha256
import json
from pathlib import Path
from material import resolve
from recolor import target

home = Path.home()
base = Path(__file__).resolve().parent
if base != home / ".local/state/morn1ngst4r/sunset":
    raise SystemExit("Install the generator in the user state directory first.")
assets = resolve(home / ".local/state/omarchy/current/theme/colors.toml")
manifest = {}
for name, text in assets.items():
    data = target(name).read_bytes()
    if data != text.encode():
        raise SystemExit(f"Review {name} first. The checkout must match the current palette.")
    manifest[name] = sha256(data).hexdigest()
with (base / "managed.json").open("x") as output:
    json.dump(manifest, output, sort_keys=True)
