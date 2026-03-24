#!/bin/bash

DIR=$(dirname $(readlink -f $0))
BOOT=/mnt/boot
ROOTFS=/mnt/rootfs
SDCARD=sd-card.img
RPI_DTB=rpi-codeczero.dtbo
echo "DIR: $DIR"
# rm -f $SDCARD

if [ ! -f $SDCARD ]; then
	# cp 2025-12-04-raspios-trixie-armhf-lite.img $SDCARD
	cp 2025-11-24-raspios-bookworm-armhf-lite.img $SDCARD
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
# cp $BOOT/bcm2708-rpi-zero.dtb .
sudo umount $BOOT
ls -al

sudo mount -o loop,offset=$(($SD_FDISK_2*512)) $SDCARD $ROOTFS
cd $ROOTFS
# openssl passwd -6 | sudo tee userconf.txt
ls -al

cd ${DIR}
sleep 1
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
	-no-reboot
	-no-shutdown
	-nographic
)

qemu-system-arm "${qemu[@]}"
