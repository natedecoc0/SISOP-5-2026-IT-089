#!/bin/bash

cd osboot

mkdir -p mylinuxiso/boot/grub

cp bzImage mylinuxiso/boot
cp single.gz mylinuxiso/boot
cp multi.gz mylinuxiso/boot

cat > mylinuxiso/boot/grub/grub.cfg << 'EOF'
set timeout=5
set default=0

menuentry "MyLinux - Single User" {
  linux /boot/bzImage
  initrd /boot/single.gz
}

menuentry "MyLinux - Multi User" {
  linux /boot/bzImage
  initrd /boot/multi.gz
}
EOF

grub-mkrescue -o farewell.iso mylinuxiso
cd ..
