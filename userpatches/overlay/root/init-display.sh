#!/bin/bash


KERNEL_MAJOR_MINOR=$(uname -r | cut -d. -f1,2)

install -d -m 0755 "/usr/bin"
install -d -m 0755 "/usr/lib/systemd/system"

if linux-version compare "${KERNEL_MAJOR_MINOR}" le "6.2"; then
	echo "Install openvfd Display driver"
	if dkms status openvfd | grep installed ; then
		dkms remove -m openvfd -v 8fadd10  
		systemctl stop openvfd
		rmmod openvfd 2>> /dev/null | true
	fi
	dkms add -m openvfd -v 8fadd10
	dkms build -m openvfd -v 8fadd10  
	dkms install -m openvfd -v 8fadd10
	echo openvfd  > /etc/modules-load.d/openvfd.conf
	make -C /var/lib/dkms/openvfd/8fadd10/source OpenVFDService install 
	modprobe -q openvfd 2> /dev/null
	install -m 0644 "/usr/src/bsp/openvfd/openvfd.service" "/usr/lib/systemd/system/openvfd.service"
	install -m 0644 "/usr/src/bsp/openvfd/vfd-network.service" "/usr/lib/systemd/system/vfd-network.service"
	install -m 0755 "/usr/src/bsp/openvfd/vfd-network.sh" "/usr/local/bin/vfd-network.sh"
	systemctl enable openvfd.service
	systemctl start openvfd.service
	systemctl enable vfd-network.service
	systemctl start vfd-network.service 
	echo 7 >   /sys/class/leds/openvfd/brightness
else
	# tm16xx is in current and edge kernel
	echo "Install tm16xx Display driver"
	install -m 0644 "/usr/src/bsp/tm16xx/tm16xx.conf" "/etc/modules-load.d/tm16xx.conf"
	modprobe tm16xx_spi
fi
	echo "Install Display driver for lan,wlan-2.4 wlan-5G"
	install -m 0755 "/usr/src/bsp/tm16xx/display-service" "/usr/sbin/display-service"
	install -m 0644 "/usr/src/bsp/tm16xx/display.service" "/usr/lib/systemd/system/display.service"
	systemctl daemon-reload  
	systemctl enable display    
	systemctl restart display
	echo 7 >   /sys/class/leds/display/brightness
  