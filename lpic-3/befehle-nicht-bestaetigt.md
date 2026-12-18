# Befehle und Aussagen, die nicht bestätigt sind

Prüfliste für den ersten Durchlauf in den Hyper-V-VMs: Befund und Datum eintragen, danach den Hinweis in der Übung entfernen. Legende: **Q** = gegen Quelle gelesen; **L** = im Labor (Container) ausgeführt; **–** = weder noch.

| Modul | Befehl oder Aussage | Status | Nächster Schritt |
|---|---|---|---|
| alle | Aufbau der Labor-VMs (Linux-Server, Linux-Client, privater Hyper-V-Switch) | – | laut Lehrplan aufbauen und vor jeder Übung einen Snapshot anlegen |
| 01 | `haproxy -c`, Versionsabfragen der Hauptwerkzeuge | **echt** ausgeführt (Ubuntu 24.04.5, Container) | Versionen auf der VM prüfen |
| 02 | `samba-tool domain provision`, `samba-tool user/group/dns/domain`, `samba`, `smbclient`, `net rpc join`, `testparm`, `dig` | **echt** ausgeführt (Domänencontroller und Mitglied in Namensräumen; `samba-tool` mit Python 3.12); `kinit`, `klist`, `net ads join`, `winbind` im Betrieb **nicht** ausgeführt | Kerberos und winbind auf der VM prüfen |
| 03 | `smbpasswd`, `smbclient`, `setfacl`, `exportfs`, `smbcontrol` | **echt** ausgeführt; FreeIPA (`ipa …`), Windows-Clients, `mount.cifs`, NFS-Einhängen, `automount` **nicht** ausgeführt; die `ipa`-Befehle sind Beispiele aus Fachwissen | FreeIPA, CIFS und NFS auf der VM prüfen |
| 04 | `openssl req/ca/x509/verify/s_client/s_server`, `gpg`, `cryptsetup luksFormat`, `dnssec-keygen` | **echt** ausgeführt; `cryptsetup open` scheitert (kein Device-Mapper), ACME **nicht** ausgeführt | LUKS-Öffnen und ACME auf der VM prüfen |
| 05 | `sysctl`, `aide`, `ausearch`, `aureport`, `auditctl -s`, `prlimit`, `chattr`, `setfacl`, `setcap`, `apparmor_parser` | **echt** ausgeführt; Audit-Regeln, cgroup-Grenzen, Secure Boot, IMA, AppArmor/SELinux im Betrieb **nicht** ausgeführt; die Audit-Datei ist selbst geschrieben | Audit und MAC auf der VM prüfen |
| 06 | `nft`, `suricata`, `wg`, `wg-quick strip`, `fail2ban-regex`, `nmap`, `curl` | **echt** ausgeführt in Namensräumen; WireGuard-Tunnel (Gerätetyp fehlt) und IPv6 **nicht** möglich | WireGuard auf der VM prüfen |
| 07 | `virsh -c test:///default`, `virt-xml-validate`, `qemu-img`, `ip tuntap` | **echt** ausgeführt (Testtreiber); Xen (`xl`), `qemu-system-*`, `/dev/kvm`, `qemu:///system` **nicht** vorhanden | KVM mit verschachtelter Virtualisierung auf der VM prüfen |
| 08 | `unshare`, `chroot`, `buildah bud`, `podman run`, `skopeo`, `cloud-init schema`, `ansible-playbook` | **echt** ausgeführt (Speichertreiber `vfs`, `--network=none`); Docker-Dienst, LXC, `kubectl` **nicht** ausgeführt | Docker, LXC und Kubernetes auf der VM prüfen |
| 09 | `corosync -t`, `corosync-keygen`, `crm_verify`, `crm_simulate`, `stonith_admin -I`, OCF-Agenten | **echt** ausgeführt (Konfigurationsprüfung und Simulation); Cluster-Betrieb **nicht** ausgeführt | Cluster auf zwei VMs aufbauen und prüfen |
| 10 | `drbdadm dump`, `tgtadm`, `multipath -t`, `haproxy`, `keepalived` | **echt** ausgeführt; `drbdadm up` (Kernelmodul fehlt), GFS2/OCFS2, `iscsiadm` (Initiator), Multipath im Betrieb **nicht** ausgeführt | DRBD, iSCSI und Multipath auf der VM prüfen |
| 11 | `promtool`, `rsyslogd`, `logrotate`, `ansible-playbook`, `git`, `restic` | **echt** ausgeführt; Prometheus-Server und Alarmversand **nicht** ausgeführt; Prüfskript, Protokolle und Handbuch sind selbst geschrieben | Überwachung auf der VM aufbauen |
| 12 | Zusammenfassung der Module 2 bis 11 | **echt** ausgeführt; keine Prüfungsfragen; Zeitrechnung mit selbst gewählten Werten | – |

**Nachtrag 18.12.2026:** die Befehle liefen als root im Sandkasten `/tmp/lpic3`; die Ausgabe entsprach `beispiele/` bis auf Werte, die sich je Lauf ändern (Schlüssel, UUIDs, Zeiten, Ports) Nicht ausgeführt: Hyper-V-Labor, FreeIPA, echte KVM-/Xen-VMs, ein echter Pacemaker-Cluster, DRBD im Betrieb, SELinux, Schreib- und Planungsaufgaben. Von lpi.org wurden nur die Themenüberschriften gelesen; es gibt keine Prüfungsfragen. Zusätzliche Pakete im Container: siehe `werkzeuge-einrichten.md`. Abweichungen im erneuten Lauf: Modul 5 `sestatus` fehlt (SELinux nicht installiert), Anzahl SUID-Programme 15 statt 14; Modul 8 andere Docker-Version. Es wurde keine externe Quelle gelesen.
