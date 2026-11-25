#!/usr/bin/env bash
# Modul 3: Kernel, Module, Laufzeitparameter, Start. Im Container nur lesend bzw. in Namensräumen; Kernel-Bau, GRUB und Neustart werden nicht ausgeführt.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. Kernel-Komponenten"
run "uname -r | sed 's/-.*//' | awk -F. '{print \"Hauptversion\", \$1, \"Nebenversion\", \$2}'"
run "cat /proc/version | cut -d' ' -f1-3"
run "ls /boot 2>&1 | head -2"
run "ls /lib/modules 2>&1 | head -2"
run "ls /sys/module | head -3"
step "2. Modulverwaltung: Konfiguration prüfen, ohne Module zu laden"
cat > modprobe-test.conf <<'CONF'
blacklist floppy
options loop max_loop=8
alias meinname loop
install uebung /bin/true
CONF
run "modprobe -C modprobe-test.conf -c | grep -E 'floppy|max_loop|meinname|uebung'"
run "lsmod 2>&1 | head -2"
run "modprobe -n -v loop 2>&1 | head -2"
step "3. Kernel bauen: Voraussetzungen prüfen (Quellen sind im Container nicht vorhanden)"
run "gcc --version | head -1 | cut -d' ' -f1,4"
run "make --version | head -1"
run "ls /usr/src 2>&1 | head -2"
run "zcat /proc/config.gz | grep -E '^CONFIG_(MODULES|BLK_DEV_LOOP|EXT4_FS|XFS_FS|BTRFS_FS)='"
step "4. Laufzeitparameter: sysctl lesen, in einem Netzwerk-Namensraum ändern"
run "sysctl -n kernel.hostname | sed 's/.*/<Rechnername>/'"
run "sysctl -n vm.swappiness"
run "sysctl net.ipv4.ip_forward"
ip netns add k3 2>/dev/null
run "ip netns exec k3 sysctl -w net.ipv4.ip_forward=1"
run "ip netns exec k3 sysctl -n net.ipv4.ip_forward; sysctl -n net.ipv4.ip_forward"
printf 'net.ipv4.ip_forward = 1\nvm.swappiness = 10\n' > 99-uebung.conf
run "grep -c '=' 99-uebung.conf"
run "sysctl -p /nonexistent 2>&1 | head -1"
ip netns del k3 2>/dev/null
step "5. Systemstart: initramfs von Hand bauen und lesen, GRUB-Eintrag als Text"
mkdir -p ir/bin ir/dev ir/proc; cp /bin/true ir/bin/; printf '#!/bin/true\n' > ir/init; chmod +x ir/init
( cd ir && find . | cpio -o -H newc --quiet | gzip > ../init.cpio.gz )
run "zcat init.cpio.gz | cpio -t --quiet | sort"
run "file init.cpio.gz 2>/dev/null | cut -d: -f2 | cut -c1-30"
cat > 40_uebung <<'GRUB'
menuentry 'Uebung Linux' {
    linux  /vmlinuz-6.8.0 root=/dev/sda2 ro quiet
    initrd /initrd.img-6.8.0
}
GRUB
run "grep -E 'linux|initrd' 40_uebung | awk '{print \$1}' | tr '\n' ' '; echo"
run "command -v update-grub grub-install grub-mkconfig mkinitramfs update-initramfs dracut | sed 's|.*/||'"
step "6. Systemstart prüfen: systemd-Dateien lesend"
run "systemd-analyze calendar 'Mon *-*-* 03:00' 2>&1 | grep Normalized"
run "ls /usr/lib/systemd/system/default.target /usr/lib/systemd/system/rescue.target /usr/lib/systemd/system/emergency.target"
step "7. Wiederherstellung: Rettungsmodus und Notfallmodus (nicht ausgeführt)"
run "grep -E '^(Description|Requires|After)=' /usr/lib/systemd/system/rescue.target"
run "grep -E '^(Description|Requires)=' /usr/lib/systemd/system/emergency.target"
