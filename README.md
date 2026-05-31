# SISOP-5-2026-IT-089

## Member

| No | Nama | NRP |
| --- | --- | --- |
| 1 | Nathania Tiara Wahyudi | 5027251089 |

## Soal 1 - Farewell Party

### Penjelasan

Soal 1 meminta untuk membangun sebuah sistem operasi Linux minimal dari nol, mulai dari kompilasi kernel, pembuatan filesystem single-user dan multi-user, pembuatan ISO bootable, hingga emulasi menggunakan QEMU. Semua proses diotomatisasi menggunakan shell script.

#### kernel.sh

Script ini bertugas mendownload source code kernel Linux versi 6.1.1 dari kernel.org, melakukan ekstraksi, konfigurasi, kompilasi, lalu menyalin hasil `bzImage` ke direktori `osboot/`.

Konfigurasi kernel tidak menggunakan `make menuconfig` karena memerlukan ukuran terminal minimum yang tidak selalu tersedia. Sebagai gantinya digunakan `scripts/config --enable` untuk mengaktifkan fitur-fitur yang diperlukan satu per satu, kemudian `make olddefconfig` untuk menyelesaikan konfigurasi secara otomatis. Fitur yang diaktifkan antara lain 64-bit kernel, TTY, FUSE filesystem, ext4, virtio drivers, TCP/IP networking, devtmpfs, BusyBox support, dan lainnya sesuai kebutuhan sistem minimal.

```bash
make tinyconfig

scripts/config --enable CONFIG_64BIT
scripts/config --enable CONFIG_PRINTK
scripts/config --enable CONFIG_FUTEX
scripts/config --enable CONFIG_BLK_DEV_INITRD
scripts/config --enable CONFIG_TTY
scripts/config --enable CONFIG_VIRTIO_CONSOLE
scripts/config --enable CONFIG_FUSE_FS
scripts/config --enable CONFIG_EXT4_FS
scripts/config --enable CONFIG_PROC_FS
scripts/config --enable CONFIG_SYSFS
scripts/config --enable CONFIG_UNIX
scripts/config --enable CONFIG_INET
scripts/config --enable CONFIG_DEVTMPFS
scripts/config --enable CONFIG_DEVTMPFS_MOUNT
# ...dst

make olddefconfig
make -j$(nproc)
cp arch/x86/boot/bzImage ..
```

Proses kompilasi menggunakan `make -j$(nproc)` agar memanfaatkan seluruh core CPU yang tersedia sehingga lebih cepat. Hasil akhir berupa file `bzImage` yang disalin ke folder `osboot/`.

#### single.sh

Script ini membuat single-user filesystem menggunakan BusyBox sebagai penyedia utilitas dasar dan initramfs sebagai container filesystem yang dimuat ke memori saat booting.

Struktur direktori yang dibuat di dalam `myramdisk` adalah `bin`, `dev`, `proc`, `sys`, `etc`, `tmp`, dan `root`. File-file device penting seperti `null`, `tty*`, `zero`, dan `console` disalin dari sistem host ke direktori `dev`. BusyBox kemudian disalin ke `bin` dan diinstal menggunakan `--install` sehingga semua utilitas seperti `ls`, `sh`, `mount`, dan lainnya tersedia.

File `init` yang dibuat bersifat sangat sederhana, hanya melakukan mounting proc, sysfs, dan devtmpfs kemudian langsung mengeksekusi shell sebagai root tanpa proses login apapun. Ini sesuai dengan spesifikasi single-user mode yang hanya memperbolehkan akses root secara langsung.

```bash
#!/bin/sh
/bin/mount -t proc none /proc
/bin/mount -t sysfs none /sys
/bin/mount -t devtmpfs none /dev
exec /bin/sh
```

Setelah semua file siap, seluruh isi `myramdisk` dikemas menggunakan `cpio` dan dikompresi dengan `gzip` menjadi file `single.gz`. Direktori `myramdisk` kemudian dihapus untuk menjaga kebersihan folder.

```bash
find . | cpio -oHnewc | gzip > ../single.gz
```

#### multi.sh

Script ini membuat multi-user filesystem yang lebih kompleks dari single-user. Filesystem ini mendukung login dari beberapa user berbeda dengan password dan hak akses yang sudah dikonfigurasi.

Struktur direktori yang dibuat meliputi semua direktori single-user ditambah `etc`, `root`, dan `home/{henn,hann,viii,kids}` untuk masing-masing user. Password setiap user dienkripsi menggunakan `openssl passwd -1` sebelum disimpan ke file `etc/passwd`.

```bash
ROOT_PASS=$(openssl passwd -1 "root123")
HENN_PASS=$(openssl passwd -1 "henn123")
HANN_PASS=$(openssl passwd -1 "hann123")
VIII_PASS=$(openssl passwd -1 "viii123")
KIDS_PASS=$(openssl passwd -1 "kids123")
```

File `etc/passwd` dan `etc/group` dibuat secara manual sesuai format standar Linux. Permission setiap home directory diatur menggunakan `chmod 700` agar hanya pemiliknya yang bisa mengakses. File `init` pada mode ini menggunakan `getty` untuk menampilkan prompt login di terminal, berbeda dengan single-user yang langsung masuk shell.

```bash
#!/bin/sh
/bin/mount -t proc none /proc
/bin/mount -t sysfs none /sys
/bin/mount -t devtmpfs none /dev
/bin/hostname multiuser

while true; do
    /bin/getty -L tty1 115200 vt100
    sleep 1
done
```

Sama seperti single.sh, hasil akhir dikemas menjadi file `multi.gz` menggunakan `cpio` dan `gzip`.

#### iso.sh

Script ini menggabungkan kernel (`bzImage`), single filesystem (`single.gz`), dan multi filesystem (`multi.gz`) ke dalam satu file ISO bootable menggunakan GRUB sebagai bootloader.

Pertama dibuat struktur direktori `mylinuxiso/boot/grub/`, kemudian semua file disalin ke dalamnya. File konfigurasi GRUB (`grub.cfg`) dibuat dengan dua menu entry sehingga user bisa memilih ingin boot ke single-user atau multi-user saat ISO dijalankan.

```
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
```

ISO bootable kemudian dibuat menggunakan `grub-mkrescue` dan menghasilkan file `farewell.iso` yang siap dijalankan di QEMU maupun di-burn ke media fisik.

```bash
grub-mkrescue -o farewell.iso mylinuxiso
```

#### qemu.sh

Script ini digunakan untuk menjalankan emulasi sistem operasi yang telah dibuat menggunakan QEMU. Script menerima satu argumen yang menentukan mode boot yang diinginkan.

| Argumen | Fungsi |
| --- | --- |
| `--single` | Boot langsung menggunakan kernel dan single-user filesystem |
| `--multi` | Boot langsung menggunakan kernel dan multi-user filesystem |
| `--all` | Boot dari ISO `farewell.iso`, menampilkan menu GRUB untuk memilih mode |

Semua mode menggunakan konfigurasi QEMU yang sama yaitu 2 vCPU, 256MB RAM, display mode curses agar bisa dijalankan di terminal biasa tanpa GUI, dan VGA standard.

```bash
qemu-system-x86_64 \
    -smp 2 -m 256 \
    -display curses \
    -vga std \
    -kernel bzImage \
    -initrd single.gz   # atau multi.gz, atau -cdrom farewell.iso
```

#### backup.sh

Script ini mengarsip semua file hasil build ke dalam satu file zip dengan nama yang menyertakan timestamp saat backup dilakukan. Format nama filenya adalah `farewell_backup_[DDMMYYYY-HHMMSS].zip`. Setelah proses zip selesai, file-file asli (`bzImage`, `single.gz`, `multi.gz`, `farewell.iso`) dihapus dari direktori `osboot/` untuk menghemat ruang.

```bash
TIMESTAMP=$(date +%d%m%Y-%H%M%S)
BACKUP_NAME="farewell_backup_[${TIMESTAMP}].zip"
zip "$BACKUP_NAME" bzImage single.gz multi.gz farewell.iso
rm -f bzImage single.gz multi.gz farewell.iso
```

### Kendala

Saat menjalankan `make menuconfig` pada proses konfigurasi kernel, muncul error `Your display is too small to run Menuconfig. It must be at least 19 lines by 80 columns` karena ukuran terminal terlalu kecil. Solusinya adalah mengganti seluruh proses konfigurasi manual via menuconfig dengan menggunakan `scripts/config --enable` untuk setiap config yang diperlukan, kemudian menjalankan `make olddefconfig` untuk menyelesaikan konfigurasi sisanya secara otomatis.

Selain itu, saat pertama kali push ke GitHub muncul error `GH001: Large files detected` karena file `linux-6.1.1.tar.xz` berukuran 128MB melebihi batas maksimal GitHub sebesar 100MB. Solusinya adalah menambahkan file tersebut beserta folder `linux-6.1.1/` ke `.gitignore`, lalu menghapus file tersebut dari seluruh git history menggunakan `git filter-branch` sebelum melakukan force push ulang.

```bash
git filter-branch --force --index-filter \
"git rm --cached --ignore-unmatch soal_1/osboot/linux-6.1.1.tar.xz" \
--prune-empty --tag-name-filter cat -- --all

git push -u origin main --force
```
