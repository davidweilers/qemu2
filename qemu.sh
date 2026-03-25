#!/bin/bash

DIR=$(dirname $(readlink -f $0))
BOOT=/mnt/boot
ROOTFS=/mnt/rootfs
SDCARD=sd-card.img
URL_IMG=https://downloads.raspberrypi.com/raspios_oldstable_lite_armhf/images/raspios_oldstable_lite_armhf-2025-11-24/2025-11-24-raspios-bookworm-armhf-lite.img.xz
IMG=2025-11-24-raspios-bookworm-armhf-lite.img
echo "DIR: $DIR"
# rm -f $SDCARD

if [ ! -f $SDCARD ]; then
	if [ ! -f $IMG ]; then
		wget $URL_IMG
		unxz $IMG.xz
	fi
	# cp 2025-12-04-raspios-trixie-armhf-lite.img $SDCARD
	cp $IMG $SDCARD
	qemu-img resize $SDCARD 4G
fi

fdisk -l $SDCARD
SD_FDISK_1=$(fdisk -l $SDCARD | grep sd-card.img1 | awk '{print $2}' | sed 's/.*\///')
SD_FDISK_2=$(fdisk -l $SDCARD | grep sd-card.img2 | awk '{print $2}' | sed 's/.*\///')

echo "SD_FDISK_1: $SD_FDISK_1"
echo "SD_FDISK_2: $SD_FDISK_2"

if [ ! -d $BOOT ]; then
	sudo mkdir -p $BOOT
fi
if [ ! -d $ROOTFS ]; then
	sudo mkdir -p $ROOTFS
fi

sudo mount -o loop,offset=$(($SD_FDISK_1*512)) $SDCARD $BOOT
cp $BOOT/kernel*.img .
# cd $DIR
# tree
# bash
cp $BOOT/*rpi*.dtb .
cp $BOOT/*zero*.dtb .
# cat $BOOT/
cd $BOOT
# sudo touch ssh
# PASS=$(openssl passwd -6)
# echo 'pi:$6$v.N0CZelyPzePvDj$dFeDbdbSl8LIA2wojo9iDIGxwkEVpzSS3uZ70NF0VjGdqoELjlFys12XPpv0WAG4lJsW5h4.I3EcUia1MfqU5.' | sudo tee userconf.txt
# bash
ls -al
# cat userconf.txt
# cp $BOOT/bcm2708-rpi-zero.dtb .
cd ${DIR}
sudo umount $BOOT

# exit
sudo mount -o loop,offset=$(($SD_FDISK_2*512)) $SDCARD $ROOTFS
cd $ROOTFS
ls -al
# bash
cd ${DIR}
sudo umount $ROOTFS

cd $DIR

# exit
qemu=(
	-M versatilepb
	-sd $SDCARD
	# -m 512M
	-smp 1
	# -cpu cortex-a15
	-kernel kernel.img
	# -dtb bcm2708-rpi-zero.dtb
	# -drive file=./sd-card.img,format=raw,if=sd
	# -serial pty
	# -serial stdio
	-serial mon:stdio
	# -append "root=/dev/mmcblk0p2 rw console=ttyAMA0,115200 loglevel=8 earlyprintk=serial,ttyAMA0"
	-no-reboot
	-no-shutdown
	-nographic
)

qemu=(
	-M raspi2b
	# -sd $SDCARD
	-kernel kernel7.img
	-dtb bcm2709-rpi-2-b.dtb
	-drive if=sd,file=./sd-card.img,format=raw
	# -serial mon:stdio
	# -drive if=scsi,driver=file,filename=./sd-card.img,format=raw
	-append "ro root=/dev/mmcblk0p2 rootwait loglevel=8"
	# -append "console=ttyAMA0 ro root=/dev/mmcblk0p2 rootwait loglevel=8 earlyprintk=serial,ttyAMA0"
	# -m 512M
	# -smp 1
	# -device virtio-net-pci,netdev=mynet
	# -netdev user,id=mynet,hostfwd=tcp::2222-:22
	# -device virtio-net-pci,netdev=mynet
	-netdev user,id=mynet0
	-device virtio-net-device,netdev=mynet0
	-no-reboot
	-no-shutdown
	-nographic
)

qemu-system-arm "${qemu[@]}"
