#!/bin/bash

cd osboot

if [ "$1" == "--single" ]; then
    qemu-system-x86_64 \
        -smp 2 -m 256 \
        -display curses \
        -vga std \
        -kernel bzImage \
        -initrd single.gz

elif [ "$1" == "--multi" ]; then
    qemu-system-x86_64 \
        -smp 2 -m 256 \
        -display curses \
        -vga std \
        -kernel bzImage \
        -initrd multi.gz

elif [ "$1" == "--all" ]; then
    qemu-system-x86_64 \
        -smp 2 -m 256 \
        -display curses \
        -vga std \
        -cdrom farewell.iso
fi
