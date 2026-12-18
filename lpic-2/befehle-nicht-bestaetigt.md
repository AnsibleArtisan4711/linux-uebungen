# Befehle und Aussagen, die nicht bestätigt sind

Prüfliste für den ersten Durchlauf in den Hyper-V-VMs: Befund und Datum eintragen, danach den Hinweis in der Übung entfernen. Legende: **Q** = gegen Quelle gelesen; **L** = im Labor (Container) ausgeführt; **–** = weder noch.

| Modul | Befehl oder Aussage | Status | Nächster Schritt |
|---|---|---|---|
| alle | Aufbau der Labor-VMs (Linux-Server, Linux-Client, privater Hyper-V-Switch) | – | laut Lehrplan aufbauen und vor jeder Übung einen Snapshot anlegen |
| 01 | `named-checkconf`, `type`, `help` | **echt** ausgeführt (Ubuntu 24.04.5, Container); `man`-Seiten im Container nicht installiert | `man` auf der VM prüfen |
| 02 | `vmstat`, `mpstat`, `iostat`, `free`, `dd`, `ss -s`, `ip -s link` | **echt** ausgeführt; Messwerte des Containers, Plattenwerte (Loop im Speicher) nicht repräsentativ | Messungen auf der VM wiederholen |
| 03 | `modprobe -C … -c`, `sysctl`, `mkinitramfs`-Demo, `systemctl cat` | **echt** ausgeführt; Kernel bauen/installieren, GRUB, Neustart, `lsmod`/`modprobe` ohne Module **nicht** ausgeführt | Kernelbau und Bootloader auf der VM prüfen |
| 04 | `mkfs.ext4`, `mkfs.xfs`, `e2fsck`, `tune2fs`, `xfs_repair -n`, `resize2fs`, `pvcreate`, `vgcreate`, `udevadm verify` | **echt** auf Loop-Geräten; `mdadm --create` und `lvcreate` scheitern (kein md-Treiber, kein Device-Mapper), iSCSI/Multipath **nicht** ausgeführt | RAID und LVM auf der VM prüfen |
| 05 | `ip netns`, `ip route`, `ip rule`, `nft`, `tcpdump`, `traceroute` | **echt** in Namensräumen und mit Bridge; IPv6, Bonding und VLAN **nicht** möglich, Netplan nur als YAML gelesen | Bond, VLAN, IPv6 und Netplan auf der VM prüfen |
| 06 | `tar`, `make`, `gcc`, `ldd`, `ldconfig -C`, `rsync --link-dest`, `cpio`, `crontab -n`, `systemd-analyze verify` | **echt** ausgeführt; `apt-get build-dep` scheitert ohne `deb-src`, Mailversand und Timer-Start **nicht** ausgeführt | Quellpakete auf der VM prüfen |
| 07 | `named`, `named-checkconf`, `named-checkzone`, `dig`, `host`, `dnssec-keygen`, `dnssec-signzone` | **echt** mit drei Instanzen auf 127.0.0.1; `rndc` und DNSSEC-Validierung **nicht** ausgeführt | rndc und Validierung auf der VM prüfen |
| 08 | `apache2ctl`, `htpasswd`, `openssl`, `curl`, `squid`, `nginx -t` | **echt** ausgeführt; Let's Encrypt/Internet **nicht** | Zertifikat mit ACME auf der VM prüfen |
| 09 | `testparm`, `smbpasswd`, `pdbedit`, `smbclient`, `smbstatus`, `exportfs` | **echt** ausgeführt; NFS-Server/-Client, `mount.cifs`, `showmount` **nicht** möglich | Einhängen von CIFS und NFS auf der VM prüfen |
| 10 | `dhcpd -t`, `dhcpd`, `dhclient`, `pamtester`, `slapd`, `slaptest`, `ldapadd`, `ldapsearch`, `ldapmodify`, `ldapwhoami` | **echt** ausgeführt; Anmeldung über LDAP (NSS/PAM/SSSD) **nicht** ausgeführt | SSSD auf der VM prüfen |
| 11 | `postconf`, `postmap`, `postfix check`, `doveconf`, `nft`, `vsftpd`, `sshd`, `openvpn` | **echt** ausgeführt; Postfix/Dovecot **nicht gestartet**, keine Mail verschickt | Mailbetrieb auf der VM prüfen |
| 12 | Zusammenfassung der Module 2 bis 11 | **echt** ausgeführt; keine Prüfungsfragen | – |

**Nachtrag 18.12.2026:** die Befehle liefen als root im Sandkasten `/tmp/lpic2`; die Ausgabe entsprach `beispiele/` bis auf Werte, die sich je Lauf ändern (UUIDs, Kernelnummer, Zeiten, Ports) Nicht ausgeführt: Hyper-V-Labor, echter Start und Herunterfahren, Kernelmodule (`md_mod`, `loop` fehlen im Container), RAID und LVM auf echten Platten, Bonding und VLAN, iSCSI-Anbindung, Schreib- und Planungsaufgaben. Von lpi.org wurden nur die Themenüberschriften gelesen; es gibt keine Prüfungsfragen. Zusätzliche Pakete im Container: siehe `werkzeuge-einrichten.md`. Nicht reproduziert: Modul 10, die DHCP-Adressvergabe im Sandkasten (Lease und Adresse fehlten im erneuten Lauf); Modul 2 (Kapazität) und 3 (Kernel) weichen bei Messwerten, Kernelnummer und Modulmeldungen ab. Es wurde keine externe Quelle gelesen.
