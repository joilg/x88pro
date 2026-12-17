#! /bin/sh
set -x
# set -e
PACKAGE_NAME=rknpu-0.9.8


#INSTALL
# sudo dkms add -m ${PACKAGE_NAME} -v ${PACKAGE_VERSION}
# sudo dkms build -m ${PACKAGE_NAME} -v ${PACKAGE_VERSION}

#Prepare
mkdir -p ~/src
cd ~/src
rm -rf $PACKAGE_NAME
sudo git clone https://github.com rknpu-0.9.8
cd $PACKAGE_NAME/driver
PACKAGE_VERSION=$(git log -1 --pretty=format:"%h")
PACKAGE_DIR=$(pwd)

cat << 'EOF' >Makefile
obj-m := openvfd.o
openvfd-objs += protocols/i2c_sw.o
openvfd-objs += protocols/i2c_hw.o
openvfd-objs += protocols/spi_sw.o
openvfd-objs += controllers/dummy.o
openvfd-objs += controllers/seg7_ctrl.o
openvfd-objs += controllers/fd628.o
openvfd-objs += controllers/fd650.o
openvfd-objs += controllers/hd44780.o
openvfd-objs += controllers/gfx_mono_ctrl.o
openvfd-objs += controllers/ssd1306.o
openvfd-objs += controllers/pcd8544.o
openvfd-objs += controllers/il3829.o
openvfd-objs += openvfd_drv.o
EOF

cat > dkms.conf << EOT
PACKAGE_NAME=${PACKAGE_NAME}
PACKAGE_VERSION=${PACKAGE_VERSION}
AUTOINSTALL=yes
CLEAN="make -C \$kernel_source_dir M=\$dkms_tree/\$PACKAGE_NAME/\$PACKAGE_VERSION/build clean"
MAKE="make -C \$kernel_source_dir M=\$dkms_tree/$PACKAGE_NAME/\$PACKAGE_VERSION/build"

BUILT_MODULE_NAME="/openvfd"
DEST_MODULE_LOCATION="/updates/dkms"
EOT

sudo rm -rf  /usr/src/${PACKAGE_NAME}-${PACKAGE_VERSION}
sudo mkdir -p  /usr/src/${PACKAGE_NAME}-${PACKAGE_VERSION}
sudo cp -rfv  ./  /usr/src/${PACKAGE_NAME}-${PACKAGE_VERSION}/

# find  /usr/src/${PACKAGE_NAME}-${PACKAGE_VERSION}

sudo dkms remove -m ${PACKAGE_NAME} -v ${PACKAGE_VERSION} | true
sudo dkms add -m ${PACKAGE_NAME} -v ${PACKAGE_VERSION}
# sudo dkms build -m ${PACKAGE_NAME} -v ${PACKAGE_VERSION}
sudo dkms install -m ${PACKAGE_NAME} -v ${PACKAGE_VERSION}

#/var/lib/dkms/linux_openvfd/dd45249/build
sudo cp /var/lib/dkms/$PACKAGE_NAME/$PACKAGE_VERSION/build/*.ko  /usr/lib/modules/6.1.115-vendor-rk35xx/updates/dkms/

sudo mkdir /usr/src/overlay
sudo bash -c "cat << 'EOF' >rk3528_openvfd.dts
/dts-v1/;
/plugin/;

/ {
	compatible = "rockchip,rk3528";

	fragment@0 {
		target = <&openvfd>;
		__overlay__ {
			compatible = "open,vfd";
			dev_name = "openvfd";
			status = "okay";
			vfd_gpio_clk='4,4,0' 
			vfd_gpio_dat='4,6,0'
			vfd_gpio_stb='4,5,0'
			vfd_chars='4,3,2,1,0'
			vfd_dot_bits='0,1,3,2,4,5,6'
			vfd_display_type='0x03,0x00,0x00,0x00'
		};
	};
};
EOF"


sudo armbian-add-overlay rk3528_openvfd.dts

#modinfo:
#parm:           vfd_gpio_chip_name:charp
#parm:           vfd_gpio_clk:array of uint
#parm:           vfd_gpio_dat:array of uint
#parm:           vfd_gpio_stb:array of uint
#parm:           vfd_gpio0:array of uint
#parm:           vfd_gpio1:array of uint
#parm:           vfd_gpio2:array of uint
#parm:           vfd_gpio3:array of uint
#parm:           vfd_gpio_protocol:array of uint
#parm:           vfd_chars:array of uint
#parm:           vfd_dot_bits:array of uint
#parm:           vfd_display_type:array of uint
#parm:           vfd_display_auto_power:byte
#parm:           vfd_brightness:uint

sudo bash -c "cat << 'EOF' > /etc/openvfd.conf
vfd_gpio_clk='4,4,0' 
vfd_gpio_dat='4,6,0'
vfd_gpio_stb='4,5,0'
vfd_chars='4,3,2,1,0'
vfd_dot_bits='0,1,3,2,4,5,6'
vfd_display_type='0x03,0x00,0x00,0x00'
EOF"


sudo bash -c "cat << 'EOF' > /etc/modprobe.d/openvfd.conf
vfd_gpio_clk='4,4,0' 
vfd_gpio_dat='4,6,0'
vfd_gpio_stb='4,5,0'
vfd_chars='4,3,2,1,0'
vfd_dot_bits='0,1,3,2,4,5,6'
vfd_display_type='0x03,0x00,0x00,0x00'
EOF"




sudo bash -c "echo openvfd > /etc/modules-load.d/openvfd.conf"
sudo depmod -a
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------
exit 
To build and run rknpu natively via DKMS on an X88PRO13 (RK3528) running a mainline Linux 7.3 image (such as the Armbian edge builds from joilg/x88pro), you must combine a mainline-ported rknpu DKMS source with a Device Tree Overlay (.dtbo) so the kernel creates the /dev/dri/renderD* or NPU platform device. [1] (/goto?url=CAESVwHEIkXXcCFX8RzOFQqQjwF_d2JbdKOMs5H9jWcU-0acT7Tlkc2PnqFobT6obcbxUS8akMYJTrmaVv8tN2cFzJXn4-0UAFTGP8Nzd3DWMEP7_J9GpKhWbg)

Step 1: Install Kernel Headers and Build Tools

On the X88PRO13, ensure you have the exact headers matching your running 7.3.x kernel along with dkms and device-tree-compiler:
bash
sudo apt update
sudo apt install -y build-essential dkms git device-tree-compiler linux-headers-$(uname -r)
Verwende Code mit Vorsicht.
(Note: If you compiled Linux 7.3 manually rather than installing an Armbian .deb image, ensure /lib/modules/$(uname -r)/build points to your prepared kernel source tree.)

Step 2: Clone and Patch the DKMS Source for RK3528 + Linux 7.3

Use a mainline-ported DKMS repository such as w568w/rknpu-module (which targets Linux 7.x APIs) or bmilde/rknpu-driver-dkms, and verify RK3528 compatibility before registering with DKMS: [1] (/goto?url=CAESYwHEIkXXgEyDQb_2QZ6g7n5sk6JplhfIdbh-TpNbbBgBz46agY09Rhz4uJj77VBjo7uJyGJ0DCTFImh-DHUvOM-luHL3zBEwFGYzSX2ELlC9WYSsOiTnxxPt2BtqbYcE4xLW4Q), [2] (/goto?url=CAESZgHEIkXX9rtzIMRtGfuYAicX2slBGeQg8gU644uM-ucZWwW8ep-1eSNuL4qeL2Cknlebdtv6ZQeoTqKnsgRS_C3NNtck-_itPy-Ap9CGiydBChxGPLx56tASbG0ACUSJaeRSr8CM0w), [3] (/goto?url=CAESZgHEIkXXNdxy8fDQhH83aQP-R8mbalueKWyuGniRFs6aoorPEtsDknp4gBubPjl4YImnj_zjKMieuW0REaO1BYPJuFnBmo26dtC3QtgYOuOWWo-GI06-1xEb7PYEMchJWmekrtGQmg)
bash
cd /usr/src
sudo git clone https://github.com rknpu-0.9.8
cd /usr/src/rknpu-0.9.8
Verwende Code mit Vorsicht.
Check the following two items in the source before building:
1. RK3528 Compatible String: Inspect rknpu_drv.c (or rknpu_iommu.c) for of_device_id match entries. Ensure "rockchip,rk3528-rknpu" is listed alongside "rockchip,rk3588-rknpu" and "rockchip,rk3568-rknpu". If missing, add:c
{ .compatible = "rockchip,rk3528-rknpu" },
Verwende Code mit Vorsicht.
2. Verify dkms.conf: Ensure PACKAGE_NAME="rknpu" and PACKAGE_VERSION="0.9.8" match your directory name (/usr/src/rknpu-0.9.8).

Step 3: Register, Build, and Install via DKMS

Run DKMS natively on the board:
bash
sudo dkms add -m rknpu -v 0.9.8
sudo dkms build -m rknpu -v 0.9.8
sudo dkms install -m rknpu -v 0.9.8
Verwende Code mit Vorsicht.
If dkms build fails on a Linux 7.3 header change, inspect /var/lib/dkms/rknpu/0.9.8/build/make.log—the most common 7.x adjustments are platform_driver .remove returning void, devfreq header includes (<linux/devfreq-governor.h> vs <linux/devfreq.h>), or dma_buf map signatures. [1] (/goto?url=CAESZgHEIkXX9rtzIMRtGfuYAicX2slBGeQg8gU644uM-ucZWwW8ep-1eSNuL4qeL2Cknlebdtv6ZQeoTqKnsgRS_C3NNtck-_itPy-Ap9CGiydBChxGPLx56tASbG0ACUSJaeRSr8CM0w)

Step 4: Add the RK3528 NPU Device Tree Overlay

Mainline Linux 7.3 DTBs for the X88PRO13 do not define the NPU hardware block, so rknpu.ko will load silently without probing unless you apply a DT overlay.
1. Create rk3528-rknpu.dts (verify the register address 0xff600000, clock IDs, and power domain ID against the Rockchip 6.1 BSP rk3528.dtsi):dts
/dts-v1/;
/plugin/;

/ {
    compatible = "rockchip,rk3528";

    fragment@0 {
        target-path = "/";
        __overlay__ {
            rknpu: npu@ff600000 {
                compatible = "rockchip,rk3528-rknpu";
                reg = <0x0 0xff600000 0x0 0x10000>;
                interrupts = <0 43 4>;
                clocks = <&cru 123>, <&cru 124>, <&cru 125>; /* Replace with exact RK3528 ACLK/HCLK/CLK_NPU IDs from rk3528-cru.h */
                clock-names = "aclk", "hclk", "npu";
                power-domains = <&power 5>; /* Replace with RK3528_PD_NPU ID from rk3528-power.h */
                iommus = <&rknpu_mmu>;
                status = "okay";
            };

            rknpu_mmu: iommu@ff60b000 {
                compatible = "rockchip,rk3528-iommu", "rockchip,iommu";
                reg = <0x0 0xff60b000 0x0 0x100>;
                interrupts = <0 44 4>;
                clocks = <&cru 123>, <&cru 124>;
                clock-names = "aclk", "iface";
                #iommu-cells = <0>;
                status = "okay";
            };
        };
    };
};
Verwende Code mit Vorsicht.
2. Compile and activate the overlay (on Armbian-based X88PRO13 images):bash
dtc -@ -I dts -O dtb -o /boot/dtb/rockchip/overlay/rk3528-rknpu.dtbo rk3528-rknpu.dts
Verwende Code mit Vorsicht.
Add user_overlays=rk3528-rknpu to /boot/armbianEnv.txt and reboot.

Step 5: Install Userspace Runtime (rknpu2) & Verify

1. Download librknnrt.so from rockchip-linux/rknpu2 (runtime/Linux/librknn_api/aarch64/librknnrt.so) and copy it to /usr/lib/librknnrt.so.
2. After rebooting, verify the driver probed and created the device node:bash
dmesg | grep -i rknpu
ls -l /dev/dri/renderD*
Verwende Code mit Vorsicht.
Would you like me to:
• Pull the exact clock, interrupt, and power-domain numbers from the Rockchip 6.1 BSP rk3528.dtsi so the overlay compiles directly?
• Troubleshoot a specific compiler error from your dkms build log?

