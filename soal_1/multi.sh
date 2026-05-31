#!/bin/bash

cd osboot
sudo bash << 'EOF'

mkdir -p myramdisk/{bin,dev,proc,sys,etc,tmp,root,home/{henn,hann,viii,kids}}

cp -a /dev/null myramdisk/dev
cp -a /dev/tty* myramdisk/dev
cp -a /dev/zero myramdisk/dev
cp -a /dev/console myramdisk/dev

cp /usr/bin/busybox myramdisk/bin
cd myramdisk/bin
./busybox --install .
cd ..

ROOT_PASS=$(openssl passwd -1 "root123")
HENN_PASS=$(openssl passwd -1 "henn123")
HANN_PASS=$(openssl passwd -1 "hann123")
VIII_PASS=$(openssl passwd -1 "viii123")
KIDS_PASS=$(openssl passwd -1 "kids123")

cat > etc/passwd << PASSEOF
root:${ROOT_PASS}:0:0:root:/root:/bin/sh
henn:${HENN_PASS}:1001:1001:henn:/home/henn:/bin/sh
hann:${HANN_PASS}:1002:1002:hann:/home/hann:/bin/sh
viii:${VIII_PASS}:1003:1003:viii:/home/viii:/bin/sh
kids:${KIDS_PASS}:1004:1004:kids:/home/kids:/bin/sh
PASSEOF

cat > etc/group << GROUPEOF
root:x:0:root
users:x:100:henn,hann,viii,kids
henn:x:1001:
hann:x:1002:
viii:x:1003:
kids:x:1004:
GROUPEOF

chmod 700 root
chmod 755 home
chmod 700 home/henn
chmod 700 home/hann
chmod 700 home/viii
chmod 700 home/kids

cat > init << 'INITEOF'
#!/bin/sh
/bin/mount -t proc none /proc
/bin/mount -t sysfs none /sys
/bin/mount -t devtmpfs none /dev
/bin/hostname multiuser

while true; do
    /bin/getty -L tty1 115200 vt100
    sleep 1
done
INITEOF

chmod +x init

find . | cpio -oHnewc | gzip > ../multi.gz
cd ..
rm -rf myramdisk

EOF
