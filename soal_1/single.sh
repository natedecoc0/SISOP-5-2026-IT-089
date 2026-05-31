#!/bin/bash

cd osboot
sudo bash << 'EOF'

mkdir -p myramdisk/{bin,dev,proc,sys,etc,tmp,root}

cp -a /dev/null myramdisk/dev
cp -a /dev/tty* myramdisk/dev
cp -a /dev/zero myramdisk/dev
cp -a /dev/console myramdisk/dev

cp /usr/bin/busybox myramdisk/bin
cd myramdisk/bin
./busybox --install .
cd ..

cat > init << 'INITEOF'
#!/bin/sh
/bin/mount -t proc none /proc
/bin/mount -t sysfs none /sys
/bin/mount -t devtmpfs none /dev
exec /bin/sh
INITEOF

chmod +x init

find . | cpio -oHnewc | gzip > ../single.gz
cd ..
rm -rf myramdisk

EOF
