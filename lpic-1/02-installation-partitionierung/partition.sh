#!/usr/bin/env bash
# Modul 2: Partitionstabelle, Dateisysteme, Mount, Bibliotheken. Image-Dateien auf Loop-Geräten, keine echte Platte.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. GPT-Partitionstabelle in einer Image-Datei"
truncate -s 64M disk.img
printf 'label: gpt\nsize=24M, type=L\nsize=16M, type=S\n' | sfdisk disk.img 2>&1 | grep -vE '^(Created|The partition table|Syncing|Leaving|Welcome|Checking|Old situation|New situation|$)' | head -8
run "sfdisk -l disk.img | sed -e '/^Disk identifier/d' -e '/^Units/d'"
step "2. Dateisysteme und Swap auf Loop-Geräten"
img_loop daten 24M; D1=$DEV
img_loop auslagerung 16M; D2=$DEV
cmd mkfs.ext4 -q -L daten "$D1"
cmd mkswap -L auslagerung "$D2"
run "blkid -s LABEL -s TYPE $D1 $D2 | sed 's|/dev/loop[0-9]*|LOOP|'"
step "3. Einhängen, Ausgabe prüfen, aushängen"
cmd mount "$D1" mnt
run "findmnt -n -o TARGET,FSTYPE,OPTIONS $W/mnt | cut -c1-60"
run "df -h $W/mnt | tail -1 | awk '{print \$2, \$5, \$6}'"
cmd umount mnt
step "4. Gemeinsame Bibliotheken"
run "ldd /bin/ls | awk '{print \$1}' | head -5"
run "ldconfig -p | wc -l"
run "ldconfig -p | grep -m1 libc.so.6 | awk '{print \$1, \$2}'"
step "5. GRUB 2 und Gastsystem"
run "command -v grub-install grub-mkconfig || echo 'GRUB-Werkzeuge nicht installiert (Container)'"
run "ls -d /etc/default/grub /boot/grub 2>&1 | head -2"
run "grep -m1 -o hypervisor /proc/cpuinfo || echo 'kein hypervisor-Flag'"
run "systemd-detect-virt 2>&1 | head -1"
