# Befehle und Aussagen, die nicht bestätigt sind

Prüfliste für den ersten Durchlauf in den Hyper-V-VMs: Befund und Datum eintragen, danach den Hinweis in der Übung entfernen. Legende: **Q** = gegen Quelle gelesen; **L** = im Labor (Container) ausgeführt; **–** = weder noch.

| Modul | Befehl oder Aussage | Status | Nächster Schritt |
|---|---|---|---|
| alle | Aufbau der Labor-VMs (Linux-Server, Linux-Client, privater Hyper-V-Switch) | – | laut Lehrplan aufbauen und vor jeder Übung einen Snapshot anlegen |
| 01 | `uname`, `lscpu`, `lsmod`, `udevadm info`, `systemctl get-default`, `shutdown --help` | **echt** ausgeführt (Ubuntu 24.04.5, Container); `modinfo`, `who -r`, UEFI-Prüfung gehen im Container nicht | auf der VM wiederholen, auch Bootmeldungen mit `dmesg` |
| 02 | `sfdisk`, `mkfs.ext4`, `mkswap`, `blkid`, `mount`, `ldd`, `ldconfig`, `systemd-detect-virt` | **echt** auf Image-Datei und Loop-Gerät; GRUB-Werkzeuge im Container **nicht** vorhanden | `grub-install` und `update-grub` auf der VM prüfen |
| 03 | `dpkg`, `apt-cache`, `apt-get download`, `rpmbuild`, `rpm -qpi/-qpl/-qf/-V` | **echt** ausgeführt; `dnf`/`yum` und RPM-Repository **nicht** vorhanden | `dnf` auf einer RPM-Distribution prüfen |
| 04 | `export`, `type`, `cp`, `mv`, `cut`, `sort`, `uniq`, `tr`, `wc`, Umleitungen | **echt** ausgeführt | – |
| 05 | `ps`, `kill`, `jobs`, `nice`, `renice`, `grep`, `sed`, `awk`, `ex -s` | **echt** ausgeführt | – |
| 06 | `e2fsck`, `tune2fs`, `mount -o`, `df`, `du`, `chmod`, `chown`, `umask`, `ln` | **echt** auf Loop-Gerät; Quotas und echte fstab **nicht** ausgeführt | fstab und Quotas auf der VM prüfen |
| 07 | `bash -n`, `bash -x`, `set -euo pipefail`, `trap`, `shellcheck` | **echt** ausgeführt; `shellcheck`-Version nicht notiert | Version notieren |
| 08 | `Xvfb`, `xdpyinfo`, `xauth` | **echt** ausgeführt; Display-Manager und Desktop **nicht** vorhanden | auf einer Desktop-VM prüfen (Priorität 2) |
| 09 | `groupadd`, `useradd`, `usermod`, `chage`, `crontab -n`, `iconv`, `TZ` | **echt** im Sandkasten (`--root`); `at`/`anacron` **nicht** ausgeführt; deutsche Locales fehlen | `locale-gen` auf der VM prüfen |
| 10 | `chronyd -p`, `rsyslogd -N1`, `logger`, `logrotate`, `postconf`, `postalias`, `systemd-analyze verify` | **echt** ausgeführt; `systemctl`, `timedatectl`, `hwclock` und CUPS **nicht** im Container | mit systemd auf der VM prüfen |
| 11 | `ip`, `ss`, `ping`, `traceroute`, `getent`, Netzwerk-Namensräume | **echt** in Namensräumen; Netplan und `/etc/network/interfaces` **nicht** ausgeführt | Netplan auf der VM prüfen |
| 12 | `visudo -cf`, `ssh-keygen`, `sshd -t/-T`, `gpg`, `tar`, `sha256sum`, `rsync` | **echt** ausgeführt; SSH-Server nicht gestartet | Anmeldung per Schlüssel zwischen den VMs prüfen |

**Nachtrag 18.12.2026:** die Befehle liefen als root im Sandkasten `/tmp/lpic1`; die Ausgabe entsprach `beispiele/` bis auf Werte, die sich je Lauf ändern (UUIDs, Kernelnummer, Geräte- und Schnittstellennummern, Zeiten) Nicht ausgeführt: Hyper-V-Labor mit `vm01`/`vm02`, echter Start und Herunterfahren, Kernelmodule und systemd als init, Paketinstallationen auf einem echten System, Schreib- und Planungsaufgaben. Von lpi.org wurden nur die Themenüberschriften gelesen; es gibt keine Prüfungsfragen. Für alle Skriptläufe wurden im Container zusätzliche Pakete aus den Ubuntu-Archiven installiert (siehe `werkzeuge-einrichten.md`). Es wurde keine externe Quelle gelesen.
