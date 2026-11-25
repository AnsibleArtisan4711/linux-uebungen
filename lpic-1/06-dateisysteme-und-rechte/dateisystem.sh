#!/usr/bin/env bash
# Modul 6: Dateisystemprüfung, Mount-Optionen, Platz, Rechte, Links, FHS. ext4-Image auf einem Loop-Gerät.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. Dateisystem anlegen und prüfen"
img_loop fs 32M
cmd mkfs.ext4 -q -L uebung "$DEV"
run "e2fsck -fn $DEV 2>&1 | tail -2 | sed 's|/dev/loop[0-9]*|LOOP|'"
run "tune2fs -l $DEV | grep -E '^(Filesystem volume name|Filesystem state|Block size|Mount count)'"
step "2. Einhängen mit Optionen"
cmd mount -o noexec,nosuid "$DEV" mnt
run "findmnt -n -o OPTIONS $W/mnt"
printf '#!/bin/sh\necho laeuft\n' > mnt/prog.sh; chmod +x mnt/prog.sh
run "$W/mnt/prog.sh"
cmd mount -o remount,ro,exec "$DEV" mnt
run "touch $W/mnt/neu.txt"
run "findmnt -n -o OPTIONS $W/mnt"
cmd mount -o remount,rw "$DEV" mnt
step "3. Belegung"
dd if=/dev/zero of=mnt/gross.bin bs=1M count=8 status=none
run "df -h $W/mnt | awk 'NR==2 {print \$2, \$3, \$4, \$5}'"
run "df -i $W/mnt | awk 'NR==2 {print \$2, \$3}'"
run "du -sh mnt/gross.bin | cut -f1"
step "4. Rechte und Besitzer"
mkdir -p mnt/team; touch mnt/team/datei
cmd chmod 640 mnt/team/datei; run "stat -c '%A %a %U:%G' mnt/team/datei"
cmd chmod u=rwx,g=rx,o= mnt/team; run "stat -c '%A %a' mnt/team"
run "umask; (umask 077; touch mnt/privat; stat -c '%a' mnt/privat)"
cmd chmod g+s mnt/team; run "stat -c '%A' mnt/team"
mkdir mnt/tmp; cmd chmod 1777 mnt/tmp; run "stat -c '%A' mnt/tmp"
cmd chown nobody:nogroup mnt/team/datei; run "stat -c '%U:%G' mnt/team/datei"
run "find mnt -perm /6000 -o -perm -1000 | sort"
step "5. Links und Dateisystemhierarchie"
echo daten > mnt/original; ln mnt/original mnt/hart; ln -s original mnt/weich
run "stat -c '%i %h %F: %N' mnt/original mnt/hart mnt/weich"
rm mnt/original
run "cat mnt/hart; cat mnt/weich 2>&1 | cut -c1-60"
run "for d in /bin /boot /dev /etc /home /lib /media /mnt /opt /proc /root /run /sbin /srv /sys /tmp /usr /var; do [ -e \$d ] && printf '%s ' \$d; done; echo"
run "readlink /bin; command -v find"
cmd umount mnt
