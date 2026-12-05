#!/usr/bin/env bash
# Toggles the NetworkManager "Hotspot" connection, creating it on first use.
fail() { notify-send -u critical "Hotspot failed" "$1"; exit 1; }

# "password <new>": change the password, restarting the hotspot if it is on
if [ "$1" = password ]; then
    [ "${#2}" -ge 8 ] && [ "${#2}" -le 63 ] || fail "The password must be 8 to 63 characters"
    out=$(nmcli connection modify Hotspot wifi-sec.psk "$2" 2>&1) || fail "$out"
    if nmcli -t -f NAME connection show --active | grep -qx Hotspot; then
        out=$(nmcli connection up Hotspot 2>&1) || fail "$out"
    fi
    notify-send "Hotspot password changed" "Reconnect your devices with the new password"
    exit
fi

dev=$(nmcli -t -f DEVICE,TYPE device | awk -F: '$2 == "wifi" { print $1; exit }')
[ -n "$dev" ] || fail "No Wi-Fi device found"

if nmcli -t -f NAME connection show --active | grep -qx Hotspot; then
    out=$(nmcli connection down Hotspot 2>&1) || fail "$out"
    notify-send "Hotspot off"
    exit
fi

if nmcli -t -f NAME connection show | grep -qx Hotspot; then
    out=$(nmcli connection up Hotspot 2>&1) || fail "$out"
else
    # No password given, so nmcli generates a random one
    out=$(nmcli device wifi hotspot ifname "$dev" con-name Hotspot ssid "$(uname -n)-hotspot" 2>&1) || fail "$out"
fi

ssid=$(nmcli -g 802-11-wireless.ssid connection show Hotspot)
pass=$(nmcli -s -g 802-11-wireless-security.psk connection show Hotspot)
notify-send "Hotspot on" "Network: $ssid
Password: $pass"
