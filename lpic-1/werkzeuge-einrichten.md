# Werkzeuge einrichten (A15)

*Erstellt am 18.12.2026.*

## Was du brauchst

| Was | Wofür |
|---|---|
| Ubuntu 24.04 oder Debian (VM, Container oder WSL), `bash`, `python3` und die in `werkzeuge-einrichten.md` genannten Pakete | alle Skripte, sie arbeiten als root im Sandkasten `/tmp/lpic1` |
| apt-Pakete (Ubuntu 24.04), im Container für diese Läufe installiert: rpm, x11-utils, xvfb, chrony, traceroute, at, sysstat, nfs-kernel-server, nfs-common, wireguard-tools, libvirt-clients, ldap-utils, slapd, bind9, bind9utils, dnsutils, apache2, apache2-utils, squid, vsftpd, isc-dhcp-server, pamtester, pacemaker, corosync, crmsh, drbd-utils, open-iscsi, apparmor, apparmor-utils, selinux-utils, haproxy, nginx, samba, smbclient, samba-ad-dc, krb5-user, winbind, aide, auditd (dazu die schon vorhandenen Werkzeuge wie OpenSSL, nftables, Podman, qemu-img) | je nach Modul; Dienste werden nicht gestartet, die Skripte prüfen Konfigurationen und starten nur Wegwerf-Instanzen im Sandkasten |
| optional: Hyper-V-Testlabor mit `vm01` (Linux-Server) und `vm02` (Client) am privaten Switch ohne Heimnetz, Snapshot vor jeder Übung | Schritte „Auf einem echten System“, nicht ausgeführt |

## Regeln

Nur in einer eigenen Test-VM oder einem Container ausführen, nie auf einem produktiven Rechner. Die Skripte arbeiten als root im Sandkasten `/tmp/lpic1`; Befehle, die das System verändern, laufen dort nur gegen Kopien oder Loop-Geräte.

## Aufräumen

Der Sandkasten `/tmp/lpic1` darf nach der Übung gelöscht werden; die Skripte legen keine Dateien außerhalb davon an.
