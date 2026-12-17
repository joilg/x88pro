# SeekWave EA6521QF / SV6160 Wi-Fi and Bluetooth

This is the existing EA6521QF driver port, migrated into Armbian's native
directory-based extension layout.

The driver source archive and firmware checksums are preserved from the
previous mainline project. The extension builds and installs the four
modules through DKMS:

- skw_sdio
- skw_bootcoms
- skw
- skwbt

Firmware files are required locally at build time. 

Do not replace this source with an AIC8800 driver. X88pro13 V1.5 uses the
SeekWave EA6521QF/SV6160 SDIO device.
