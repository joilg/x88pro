#!/bin/bash
STATE_FILE="/tmp/ir_standby_state"

# X11-Umgebung für XFCE ermitteln
export DISPLAY=:0
X_USER=$(who | awk '($2 ~ /^:0/ || $5 ~ /\(:0\)/) {print $1; exit}')
[ -n "$X_USER" ] && export XAUTHORITY="/home/$X_USER/.Xauthority"

# LAN-Interface automatisch finden (z.B. eth0 oder end0)
ETH_IF=$(ip -o link show | awk -F': ' '/^[0-9]+: (eth|end|enp)/ {print $2; exit}')

if [ ! -f "$STATE_FILE" ]; then
    # ==========================================
    # --- IN DEN PSEUDO-STANDBY WECHSELN ---
    # ==========================================
    touch "$STATE_FILE"

    # 1. XFCE Bildschirm & HDMI abschalten
    xset dpms force off 2>/dev/null
    for p in /sys/class/drm/card*-HDMI-A-*/status; do
        [ -e "$p" ] && echo off > "$p"
    done

    # 2. OpenVFD Frontdisplay ausschalten
    if systemctl is-active --quiet openvfd; then
        systemctl stop openvfd
    elif [ -e /sys/class/leds/openvfd/brightness ]; then
        echo 0 > /sys/class/leds/openvfd/brightness
    fi

    # 3. WLAN & LAN deaktivieren
    nmcli radio wifi off 2>/dev/null || rfkill block wifi 2>/dev/null
    [ -n "$ETH_IF" ] && ip link set "$ETH_IF" down

    # 4. CPU auf Energiesparmodus drosseln
    for cpu in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do
        [ -e "$cpu" ] && echo powersave > "$cpu"
    done

else
    # ==========================================
    # --- WIEDER AUFWECKEN ---
    # ==========================================
    rm -f "$STATE_FILE"

    # 1. CPU-Takt wieder freigeben
    for cpu in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do
        [ -e "$cpu" ] && echo schedutil > "$cpu"
    done

    # 2. HDMI & XFCE Bildschirm wieder einschalten
    for p in /sys/class/drm/card*-HDMI-A-*/status; do
        [ -e "$p" ] && echo detect > "$p"
    done
    xset dpms force on 2>/dev/null
    xset s reset 2>/dev/null

    # 3. OpenVFD Frontdisplay wieder einschalten
    if systemctl list-unit-files | grep -q "^openvfd.service"; then
        systemctl start openvfd
    elif [ -e /sys/class/leds/openvfd/brightness ]; then
        echo 1 > /sys/class/leds/openvfd/brightness
    fi

    # 4. LAN & WLAN wieder aktivieren
    [ -n "$ETH_IF" ] && ip link set "$ETH_IF" up
    nmcli radio wifi on 2>/dev/null || rfkill unblock wifi 2>/dev/null
fi

