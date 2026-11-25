#!/usr/bin/env bash
# Modul 4: Dateisysteme, Geräte, RAID, LVM, Speicherzugriff. Loop-Geräte unter /tmp/lpic2. RAID (md) und LVM-Volumes gehen im Container nicht und sind gekennzeichnet.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. Dateisysteme anlegen: ext4 und XFS auf Loop-Geräten"
img_loop a 64M; A=$DEV; img_loop b 320M; B=$DEV
run "mkfs.ext4 -q -L ext-daten $A && mkfs.xfs -q -L xfs-daten $B && echo angelegt"
run "blkid -s LABEL -s TYPE $A $B | sed 's|/dev/loop[0-9]*|LOOP|'"
run "lsblk -no NAME,SIZE $A $B | sed 's/loop[0-9]*/LOOP/'"
step "2. Einhängen und Optionen"
mkdir -p e x; mount $A e; mount -o noatime,nodev $B x
run "for m in e x; do findmnt -n -o FSTYPE,OPTIONS $W/\$m | cut -c1-50; done"
run "df -hT e x | awk 'NR>1 {print \$2, \$3}'"
step "3. Wartung: Kontrollen, Parameter, Vergrößern"
umount e x
run "e2fsck -fn $A 2>&1 | tail -1 | sed 's|^[a-z-]*: ||'"
run "tune2fs -l $A | grep -E '^(Filesystem features|Reserved block count)' | cut -c1-70"
run "tune2fs -m 1 $A | tail -1"
run "xfs_repair -n $B 2>&1 | grep -iE 'phase 1|No modify|done' | head -2"
truncate -s 128M a.img; losetup -c $A
run "blockdev --getsize64 $A"
run "e2fsck -fy $A >/dev/null 2>&1; resize2fs $A 2>&1 | grep 'blocks long'"
mount $A e
run "df -h e | awk 'NR==2 {print \$2}'"
umount e
step "4. Geräte: Kennungen und udev-Regeln (nur Syntax)"
run "blkid -s UUID -o value $A | awk '{print length(\$0), \"Zeichen\"}'"
cat > 99-uebung.rules <<'RULES'
SUBSYSTEM=="block", ENV{ID_FS_LABEL}=="ext-daten", SYMLINK+="uebung-daten"
RULES
run "udevadm verify 99-uebung.rules 2>&1 | tail -1 | sed 's|^.*99|99|'"
printf 'SUBSYSTEM==block SYMLINK+="x"\n' > kaputt.rules
run "udevadm verify kaputt.rules 2>&1 | head -2 | sed 's|^.*kaputt|kaputt|'"
step "5. RAID mit mdadm: Befehle nur als Text (Kernel-Treiber md fehlt im Container)"
run "ls /proc/mdstat 2>&1 | sed 's|.*No such.*|/proc/mdstat fehlt: kein md-Treiber im Container|'"
echo "# nicht ausgeführt: mdadm --create /dev/md0 --level=1 --raid-devices=2 /dev/loop1 /dev/loop2"
run "mdadm --version | cut -c1-12"
img_loop c 32M; C=$DEV; img_loop d 32M; D=$DEV
run "mdadm --create /dev/md0 --level=1 --raid-devices=2 --run $C $D 2>&1 | sed 's|/dev/loop[0-9]*|LOOP|g'; rm -f /dev/md0"
step "6. LVM: Metadaten (PV, VG) im Container möglich, logische Volumes nicht"
umount e 2>/dev/null
run "pvcreate -q $C $D | sed 's|/dev/loop[0-9]*|PV|'; echo Rückgabewert \$?"
run "vgcreate -q vgue $C | sed 's|/dev/loop[0-9]*|PV|'"
run "vgextend vgue $D | sed 's|/dev/loop[0-9]*|PV|'"
run "vgs --noheadings -o vg_name,pv_count,vg_size 2>/dev/null | tr -s ' '"
run "lvcreate -L 8M -n lvue vgue 2>&1 | head -2"
run "vgremove -f vgue | head -1; pvremove -q $C $D 2>&1 | head -1"
step "7. Erweiterter Speicherzugriff: Werkzeuge vorhanden?"
run "for c in iscsiadm tgtadm multipath nbd-client lsblk wipefs; do printf '%s:%s ' \$c \$(command -v \$c >/dev/null && echo ja || echo nein); done; echo"
step "8. Fehlersuche: Dateisystem beschädigt und repariert"
dd if=/dev/zero of=$A bs=1k seek=1 count=1 2>/dev/null
run "e2fsck -fn $A 2>&1 | grep -m2 -iE 'superblock|magic' | sed 's|/dev/loop[0-9]*|LOOP|'"
mkfs.ext4 -q $A; echo "# Gerät neu angelegt"
