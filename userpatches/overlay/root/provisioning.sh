#!/bin/bash

echo "Provisioning started V1.2  $(date '+%B %V %T.%3N:')"

sh /root/init-display.sh
sh /root/init-wifi.sh

#hold linux-dtb packages on update until x88pro will be supported on armbian build
apt-mark hold linux-dtb-vendor-rk35xx 
apt-mark hold linux-dtb-edge-rockchip64
apt-mark hold linux-dtb-current-rockchip64

#prevent user from install to eMMC via Armbian config/install
#sudo mv /usr/sbin/nand-sata-install /usr/sbin/nand-sata-install.orig
#sudo nano /usr/sbin/nand-sata-install
#!/bin/bash
#whiptail --title "Funktion deaktiviert" --msgbox "Bitte nutzen Sie das vorinstallierte Spezial-Tool für die eMMC-Installation." 10 60
#exit 1
#sudo chmod +x /usr/sbin/nand-sata-install
#sudo chattr +i /usr/sbin/nand-sata-install

echo
echo "Provisioning complete."
echo 



