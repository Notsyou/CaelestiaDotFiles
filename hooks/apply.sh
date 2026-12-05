#!/usr/bin/env bash
# Run as root by the pacman hook. Applies all hotspot patches, or none if any no longer fits.
set -euo pipefail
here=$(dirname "$(readlink -f "$0")")
root=${CAELESTIA_ROOT:-/etc/xdg/quickshell/caelestia}

todo=()
for p in "$here"/shell-hotspot-*.patch; do
    target=$(head -1 "$p" | sed 's/^--- //;s/\t.*//')
    target="$root${target#/etc/xdg/quickshell/caelestia}"
    if patch -R --dry-run -s -f "$target" < "$p" >/dev/null 2>&1; then
        continue
    elif patch --dry-run -s -f "$target" < "$p" >/dev/null 2>&1; then
        todo+=("$p" "$target")
    else
        echo "Hotspot patches NOT applied: $target changed upstream and the patch needs porting" >&2
        exit 1
    fi
done

install -m644 "$here/Hotspot.qml" "$root/modules/bar/popouts/Hotspot.qml"
set -- ${todo[@]+"${todo[@]}"}
while [ $# -gt 0 ]; do
    patch -s --no-backup-if-mismatch "$2" < "$1"
    echo "patched: $2"
    shift 2
done
echo "Hotspot patches in place. Restart the shell: caelestia shell -k; caelestia shell -d"
