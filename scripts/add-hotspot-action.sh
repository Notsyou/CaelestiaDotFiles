#!/usr/bin/env bash
# Installs the hotspot toggle and adds it to the Caelestia launcher. Safe to re-run.
set -e
cd "$(dirname "$0")/.."
install -Dm755 scripts/hotspot-toggle.sh ~/.local/bin/hotspot-toggle.sh

python3 - <<'PY'
import json, os, shutil
p = os.path.expanduser("~/.config/caelestia/shell.json")
os.makedirs(os.path.dirname(p), exist_ok=True)
cfg = {}
if os.path.exists(p):
    cfg = json.load(open(p))
    shutil.copy(p, p + ".pre-hotspot.bak")
launcher = cfg.setdefault("launcher", {})
# A custom list replaces the built-in one, so start from the defaults
actions = launcher.get("actions") or json.load(open("caelestia/default-actions.json"))
actions = [a for a in actions if a.get("name") != "Hotspot"]
actions.append({
    "name": "Hotspot",
    "icon": "wifi_tethering",
    "description": "Turn the Wi-Fi hotspot on or off",
    "command": [os.path.expanduser("~/.local/bin/hotspot-toggle.sh")],
    "enabled": True,
    "dangerous": False,
})
launcher["actions"] = actions
json.dump(cfg, open(p, "w"), indent=4)
PY
