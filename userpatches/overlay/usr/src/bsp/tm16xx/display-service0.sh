#!/bin/sh

# Configuration: update interface names to match your system (check with `ip link`)
LAN_IF="end0"
WLAN_IF="wlan0"
LED_BASE="/sys/class/leds"

# Ensure the netdev LED trigger module is loaded
modprobe ledtrig_netdev 2>/dev/null

# Helper function to safely configure a netdev LED
setup_netdev_led() {
    local led="$1"
    local iface="$2"
    local link="$3"
    local rx="$4"
    local tx="$5"
    local path="${LED_BASE}/display::${led}"

    if [ -d "$path" ]; then
        echo netdev > "${path}/trigger"
        echo "$iface" > "${path}/device_name"
        echo "$link" > "${path}/link"
        echo "$rx" > "${path}/rx"
        echo "$tx" > "${path}/tx"
    fi
}

# 1. Turn on the main display and set brightness
if [ -d "${LED_BASE}/display" ]; then
    cat "${LED_BASE}/display/max_brightness" > "${LED_BASE}/display/brightness"
fi

# 2. Power / 'on' icon (solid on while service is running)
if [ -d "${LED_BASE}/display::on" ]; then
    echo none > "${LED_BASE}/display::on/trigger"
    echo 1 > "${LED_BASE}/display::on/brightness"
fi

# 3. 'lan' icon (solid on link, blinks on RX/TX traffic)
setup_netdev_led "lan" "$LAN_IF" 1 1 1

# 4. 'wlan-lo' and 'wlan-hi' icons (solid on link, blinks on RX/TX traffic)
setup_netdev_led "wlan-lo" "$WLAN_IF" 1 1 1
setup_netdev_led "wlan-hi" "$WLAN_IF" 1 1 1

# Keep the service alive and update the clock (remove/adjust loop if not using clock)
while true; do
    if [ -w "${LED_BASE}/display/value" ]; then
        date +"%H:%M" > "${LED_BASE}/display/value"
    fi
    sleep 1
done
