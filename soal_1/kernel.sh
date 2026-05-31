#!/bin/bash

cd osboot

wget https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-6.1.1.tar.xz
tar -xvf linux-6.1.1.tar.xz
cd linux-6.1.1

make tinyconfig

scripts/config --enable CONFIG_64BIT
scripts/config --enable CONFIG_PRINTK
scripts/config --enable CONFIG_FUTEX
scripts/config --enable CONFIG_BLK_DEV_INITRD
scripts/config --enable CONFIG_CGROUPS
scripts/config --enable CONFIG_BLOCK
scripts/config --enable CONFIG_TTY
scripts/config --enable CONFIG_VIRTIO_CONSOLE
scripts/config --enable CONFIG_DEVMEM
scripts/config --enable CONFIG_VIRTIO_NET
scripts/config --enable CONFIG_ATA
scripts/config --enable CONFIG_VIRTIO_BLK
scripts/config --enable CONFIG_BLK_DEV_LOOP
scripts/config --enable CONFIG_BLK_DEV_RAM
scripts/config --enable CONFIG_VIRTIO
scripts/config --enable CONFIG_BINFMT_ELF
scripts/config --enable CONFIG_BINFMT_SCRIPT
scripts/config --enable CONFIG_FUSE_FS
scripts/config --enable CONFIG_EXT4_FS
scripts/config --enable CONFIG_PROC_FS
scripts/config --enable CONFIG_SYSCTL
scripts/config --enable CONFIG_SYSFS
scripts/config --enable CONFIG_UNIX
scripts/config --enable CONFIG_INET
scripts/config --enable CONFIG_DEVTMPFS
scripts/config --enable CONFIG_DEVTMPFS_MOUNT

make olddefconfig
make -j$(nproc)

cp arch/x86/boot/bzImage ..
cd ../..
