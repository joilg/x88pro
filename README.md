# Armbian for X88PRO13 TV Box
## WORK IN PROGRESS
### Build:
	git clone --branch < Armbian Branch>  https://github.com/armbian/build build
	git clone --branch < Version >        https://github.com/joilg/x88pro x88pro  
	cp -R ./x88pro/userpatches build/
	cd build/  
	./compile.sh BOARD=x88pro    # select kernel branch, OS release, desktop image  
	or 
	./compile.sh x88pro     # for edge image 
	./compile.sh x88prov	# for vendor image 
### Flash to mmc on linux: 
	xz -dc output/images/Armbian-unofficial_27.02.0-trunk_X88pro_trixie_edge_7.3.7.img.xz | sudo dd of=/dev/sdX bs=4M status=progress
#### What’s new:
#### 17.12.2026
	armbian branch:  v26.11.0-trunk.166
	Version:         V0.9
##### EDGE:
	Linux x88pro 7.3.9-edge-rockchip64 
##### Vendor
	Linux x88pro 6.1.172-vendor-rk35xx
##### Both:
rewrite setup for wlan in /root/provisioning   
Icons for lan, wlan, Bluetooth in front display
reboot after first boot only for vendor branch nessesary

#### 27.11.2026
	X88pro13 TV testet with  box  and Armbian build  branch v26.8.0-trunk.121

	git clone --branch v26.11.0-trunk.140 https://github.com/armbian/build build
	git clone  https://github.com/joilg/x88pro x88pro  
	cp -R ./x88pro/userpatches build/
	cd build/  

	./compile.sh BOARD=x88pro    # select kernel branch, OS release, desktop image  
	./compile.sh x88pro     # edge 
	./compile.sh x88prov	# vendor 
	Version 0.8


	|device|vendor|edge|
	| --- | --- | --- | --- |
	|BOOT|yes|yes|yes|no|
	|VERSION|v26.11 rolling
	|KERNEL|Linux x88pro 6.1.172-vendor-rk35xx |Linux x88pro 7.3.6-edge-rockchip64 |Linux x88pro 7.3.6-edge-rockchip64 |Linux x88pro 7.3.6-edge-rockchip64|
	|mmc|yes
	|emmc|yes|yes|yes|yes
	|flash to emmc|yes|yes|yes|yes|
	|NETWORK|100Mbs
	|WiFi AIC8800|yes
	|WiFi EA6521|yes
	|WiFi SV6521|yes      *)
	|USB2|480M |
	|USB3|5G |
	|HDMI|yes
	|HDMI-audio|yes
	|Frontdisplay
	IR-RemoteC|yes
	|Desktop
	armbian-debug:|https://paste.armbian.com/cufemawafesabatu|
----------------------------------------------------------
22.6.2026
* add first support  for current and edge kernel
      no HDMI yet
      LAN, USB ok
      current: only aic8800 wifi 
      edge:     no wifi at all

04.06.2026
*,Wifi also for Seekwave EA6521 Wifi Chip
* Display Driver for HT1628 
* Target OS update to Ubuntu resolute 26.01 


## Background

	X88PRO13 TV box is manufacted by Shenzhen Hugsun Technology Co., Ltd. 
	It is sold under various brand names, eg. LIPA, RUPA X88pro13. Installed operating system is Android 13.
	This repository is used to install and run Armbian operating system on the TV box.



### Specifications:  
    CPU: RK3528 Quad-core 64-bit Cortex-A53
    GPU: Mali 450 MP2
    FLASH: EMMC 16GB
    SDRAM: 2GB
    USB: 1 Type-A USB3.0, 1 Type-A USB2.0
    LAN: Ethernet: 10/100M standard RJ-45
    Bluetooth-compatible: V5.0
    Wireless: 2.4G/5G dual-band WiFi 802.11 a/b/g/n/ac/ax
    Card reader: TF card, maximum support 64GB (not included)
    DisplayPort: HD
    HD: HD 2.0b, for 60Hz 4k
    Power indicator (LED): Standby: red
    Remote control: IR

### Status

see Whats new
 
## Building Armbian 

Rockchip rk3528 is now supported by Armbian. Use my patch to build Image for X88Pro13.

### Download Patches and Armbian Build 

```bash
	$ git clone --depth=1 https://github.com/armbian/build build
	$ git clone --depth=1 https://github.com/joilg/x88pro x88pro  
	$ cp -R ./x88pro/userpatches build/
.```

### building server image with console interface

	$ cd build/  
	$ ./compile.sh x88pro

### building desktop image  

	$ cd build  
	$ ./compile.sh x88pro_desktop build BOARD=x88pro BRANCH=vendor BUILD_DESKTOP=yes BUILD_MINIMAL=no DESKTOP_APPGROUPS_SELECTED='browsers desktop_tools editors internet multimedia programming remote_desktop' DESKTOP_ENVIRONMENT=gnome DESKTOP_ENVIRONMENT_CONFIG_NAME=config_base KERNEL_CONFIGURE=no RELEASE=noble

### Build and test with GitHub Actions

The **Build and test Armbian images** workflow builds both the edge (`x88pro`) and vendor (`x88prov`) configurations with Armbian build `v26.11.0-trunk.166` when userpatches or the workflow change, and can also be started manually from the Actions tab. It uploads each compressed image as a seven-day artifact after checking its XZ stream, SHA-256 checksum, and GPT partition table. These checks do not replace boot testing on X88pro hardware.

## Install

#### Install Armbian on MicroSD Card

after building, find the compressed image in build/output/images

	$ ls ./output/images/*.img  
	./output/images/Armbian-unofficial_25.11.0-trunk_X88pro_noble_vendor_6.1.115.img  
	./output/images/Armbian-unofficial_25.11.0-trunk_X88pro_noble_vendor_6.1.115_gnome_desktop.img  

	Write the image with Armbian Imager to-SD card
	Insert mmc into the mmc slot on TV Box

# Usage

	Plugin the 5V Powersupply  to the TV Box. Follow one of three options to log into Armbian console.

## 1.) using HDMI monitor and USB Keyboard 

	Connect HDMI to Monitor
	connect USB Keyboard to the USB2 slot.
	Follow instruction from Monitor.  You  have to insert a new root Password.

## 2.) Log into console with serial interface 

	Open Case of the TV box. There are three solder pads on front side of the cuircuit board.
	from corner pin:  TX, RX, GND   3.3V
	Connect 3.3V USB Serial Interface to these Pins
	Use Putty to log in. Baudrate is 1500000 bps

## 3.) connect via ssh

	ssh is enabled by default. Connect network cable to the Box
	$ ssh ssh root@x88pro

#### Update Armbian

	$ arbian-Update


### Enable 2nd USB port as host

### EMMC
 
  Armbian build do not support writing to eMMC for TV Boxes.  Do not use  armbian-install to flash eMMC! 
  
  Command Write Image to EMMC:
		x88pro-install-emmc

## Maintainers

[@joilg](https://github.com/joilg).

## Contributing

Feel free contribute.  Tests are desired


## License

[MIT](LICENSE) © joilg
