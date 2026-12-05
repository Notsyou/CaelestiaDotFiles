#!/usr/bin/env bash
# Installs the pacman hook that re-applies the hotspot patches after shell updates.
# Root gets its own copies, so it never runs files from your home folder. Re-run after changing them.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")/.."
dest=/usr/local/lib/caelestia-hotspot
sudo rm -rf "$dest"
sudo install -d "$dest" /etc/pacman.d/hooks
sudo install -m644 patches/shell-hotspot-*.patch shell/Hotspot.qml "$dest/"
sudo install -m755 hooks/apply.sh "$dest/"
sudo install -m644 hooks/caelestia-hotspot.hook /etc/pacman.d/hooks/
sudo "$dest/apply.sh"
