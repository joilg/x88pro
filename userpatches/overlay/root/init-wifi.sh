#!/bin/sh -e

ENV_FILE="/boot/armbianEnv.txt"
OVERLAY_DIR="/boot/dtb/rockchip/overlay"
PREFIX="rockchip-rk3528"
CONFIGFS_OVL="/sys/kernel/config/device-tree/overlays/wifi-auto"

# 1. Prüfen, ob bereits ein Wi-Fi-Overlay in armbianEnv.txt eingetragen ist
#if grep -qE "^overlays=.*wifi-" "$ENV_FILE" 2>/dev/null; then
#    exit 0
#fi

# 2. Kurz warten, bis der SDIO-Controller den Chip initialisiert hat (max. 5 Sek.)
SDIO_VENDOR=""
SDIO_DEVICE=""
for i in 1 2 3 4 5; do
    for dev in /sys/bus/sdio/devices/*; do
        if [ -f "$dev/vendor" ] && [ -f "$dev/device" ]; then
            SDIO_VENDOR=$(cat "$dev/vendor")
            SDIO_DEVICE=$(cat "$dev/device")
            break 2
        fi
    done
    sleep 1
done

# Falls kein SDIO-Gerät gefunden wurde, sauber beenden
if [ -z "$SDIO_VENDOR" ]; then
    logger -t wifi-autodetect "Kein SDIO-WLAN-Chip gefunden."
    exit 0
fi
OVERLAY_NAME=""
DEVICE_ID=$(cat /sys/bus/sdio/devices/*/device 2>/dev/null | head -n 1)
#  Chip Name	Driver     DKMS-Version vendor_id device id 
#	LGX8800G	aic8800-sdio    5.0		ac2a    0x0145
#	EA6521QF	ea6x21-dkms		6.1    	8800    0x0000  vendor kvers 6.1
#	EA6521QF	ea6621q         1.0		8800    0x0000  current, edge > 6.18
#   EA6521S		ea6621s			1.01	0001    0x6621



echo "Device: $SDIO_DEVICE    Vendor: $SDIO_VENDOR   ID:$DEVICE_ID "   
sed -i 's/wifi-sv6160//'  /boot/armbianEnv.txt
sed -i 's/wifi-sv6160lite//'  /boot/armbianEnv.txt
sed -i 's/wifi-aic8800//'  /boot/armbianEnv.txt

case "$SDIO_DEVICE" in
    "0x0145"|"0x0146")
        #AIC8800 WIFI
		echo "AIC8800 Wifi6 - InstallChip AIC8800 wifi driver"
		OVERLAY_NAME="wifi-aic8800"
		MODULES=""
		rm -f /etc/modules-load.d/ea6621q.conf 
		rm -f /etc/modules-load.d/ea6621s.conf
		rm -f  
		dkms remove swt6621s/1.1.0 2>> /dev/null
		dkms remove ea6621q/1.0 2>> /dev/null
		install -m 0644 "/usr/src/bsp/aic8800/aic8800.conf" "/etc/modules-load.d/aic8800-btlpm.conf"
		install -m 0644 "/usr/src/bsp/aic8800/options-aic8800-btlpm.conf" "/etc/modprobe.d/aic8800-btlpm.conf"
		install -m 0755 "/usr/src/bsp/aic8800/aic-bluetooth" "/usr/bin/aic-bluetooth"
		install -m 0644 "/usr/src/bsp/aic8800/aic-bluetooth.service" "/usr/lib/systemd/system/aic-bluetooth.service"
		;;
    "0x0000")
	   # Seekwave EA6521q:  ea6621q/1.0
	    OVERLAY_NAME="wifi-sv6160"
		MODULES="skw_sdio skw_bootcoms skw skwbt"
		
		echo "Wifi Chip = ea6521q Install Seekwave EA6521q driver"
		modprobe -r -a swt6621s_wifi skw_sdio_lite  2>> /dev/null
		dkms remove swt6621s/1.1.0 2>> /dev/null
		dkms status ea6621q/1.0 | grep installed || dkms install ea6621q/1.0 2>> /dev/null
		rm -f /etc/modules-load.d/ea6621s.conf 
		rm -f /etc/modules-load.d/aic8800.conf 
		rm -f /etc/modprobe.d/ea6621s.conf 
		rm -f /etc/modprobe.d/aic8800-btlpm.conf 
		install -m 0644 "/usr/src/bsp/ea6621/ea6621q.conf" "/etc/modules-load.d/ea6621q.conf"
		install -m 0644 "/usr/src/bsp/ea6621/options-ea6621q.conf" "/etc/modprobe.d/ea6621q.conf"
		modprobe -a skw_sdio skw_bootcoms skw skwbt
 		echo "Seekwave EA6521q driver installed"
        ;;
    "0x6621")
	   # Seekwave EA6521s:   swt6621s/1.1.0
	    echo "Seekwave Wifi6 Chip detected"
		echo "Wifi Chip = ea6521    blacklist AIC8800 Driver "
		OVERLAY_NAME="wifi-sv6160lite"
		MODULES="skw_sdio_lite swt6621s_wifi"
		modprobe -r -a skw skwbt skw_bootcoms skw_sdio 2>> /dev/null
		dkms remove ea6621q/1.0 2>> /dev/null 
		dkms status swt6621s/1.1.0 | grep installed || dkms install swt6621s/1.1.0 2>> /dev/null 
		rm -f /etc/modules-load.d/ea6621q.conf 
		rm -f /etc/modules-load.d/aic8800.conf 
		rm -f /etc/modprobe.d/ea6621q.conf 
		rm -f /etc/modprobe.d/aic8800-btlpm.conf 
		install -m 0644 "/usr/src/bsp/ea6621/ea6621s.conf" "/etc/modules-load.d/ea6621s.conf"
		install -m 0644 "/usr/src/bsp/ea6621/options-ea6621s.conf" "/etc/modprobe.d/ea6621s.conf"
		#modprobe -a skw_sdio_lite swt6621s_wifi
       ;;
    *)
        echo "Unbekannter SDIO Chip oder kein Gerät gefunden: $DEVICE_ID" 
        ;;
esac

DTBO_FILE="${OVERLAY_DIR}/${PREFIX}-${OVERLAY_NAME}.dtbo"

if [ ! -f "$DTBO_FILE" ]; then
    logger -t wifi-autodetect "Overlay-Datei nicht gefunden: $DTBO_FILE"
    exit 0
fi

logger -t wifi-autodetect "Erkannt: Vendor=$SDIO_VENDOR Device=$SDIO_DEVICE -> Aktiviere $OVERLAY_NAME"

# 4. Dauerhaft in /boot/armbianEnv.txt eintragen (für alle künftigen Boots)
if grep -q "^overlays=" "$ENV_FILE"; then
    # Bestehende overlays=-Zeile ergänzen
    sed -i "s/^overlays=\(.*\)/overlays=\1 ${OVERLAY_NAME}/" "$ENV_FILE"
else
    # Neue overlays=-Zeile hinzufügen
    echo "overlays=${OVERLAY_NAME}" >> "$ENV_FILE"
fi

# 5. Sofort im laufenden System via ConfigFS aktivieren (kein Reboot nötig)
if [ -d "/sys/kernel/config/device-tree/overlays" ]; then
    mkdir -p "$CONFIGFS_OVL"
    cat "$DTBO_FILE" > "${CONFIGFS_OVL}/dtbo"
    logger -t wifi-autodetect "Live-Overlay $OVERLAY_NAME erfolgreich via ConfigFS geladen."
else
    logger -t wifi-autodetect "ConfigFS nicht aktiv – WLAN ist nach dem nächsten Neustart verfügbar."
fi

modprobe -a $MODULES


exit 0
