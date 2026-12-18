# Befehle und Aussagen, die nicht bestätigt sind

Prüfliste für den ersten Durchlauf in einer eigenen Umgebung: Befund und Datum eintragen, danach den Hinweis in der Übung entfernen. Legende: **L** = im Labor (Cloud-Container) ausgeführt; **–** = nicht ausgeführt.

| Modul | Befehl oder Aussage | Status | Nächster Schritt |
|---|---|---|---|
| alle | RHEL-Befehle (`dnf`, `subscription-manager`, `semanage`, `restorecon`, `firewall-cmd`, `nmcli`, `leapp`) | – | auf einem AlmaLinux- oder RHEL-System prüfen |
| 02 | Anaconda-Installation, Kickstart-Datei, GRUB, Secure Boot | – (Layout nur auf Image-Datei) | mit einer VM und dem Kickstart-Prüfwerkzeug nachbauen |
| 03 | `dnf`, Repositories, Module, Subskription | – | gegen AlmaLinux-Repositories prüfen |
| 03 | RPM bauen und in ein privates Wurzelverzeichnis installieren | L | auf RHEL mit `rpmdev-setuptree` wiederholen |
| 05 | `systemctl`, `journalctl` | – | auf einem System mit systemd als Init prüfen |
| 05 | `systemd-analyze verify/security/calendar` | L (systemd 255) | auf RHEL 9 prüfen, die Version ist älter |
| 06 | `firewall-cmd`, `nmcli`, Keyfile-Aufbau, Zonendatei | – | auf RHEL-System prüfen |
| 07 | LVM: `lvcreate`, `lvextend` | – (device-mapper fehlt im Container) | in einer VM mit echten Platten prüfen |
| 08 | SELinux (`getenforce`, `semanage`, `restorecon`, `ausearch`, Booleans) | – | auf RHEL mit enforcing prüfen |
| 08 | OpenSCAP | – | Profil auf RHEL ausführen |
| 09 | `httpd`, `mod_ssl`, `apachectl` | – (nginx als Stellvertreter) | auf RHEL mit `httpd` wiederholen |
| 10 | Podman-Registry-Zugriff, KVM, `virsh` | – | in einer VM mit Virtualisierung prüfen |
| 11 | Satellite, Ansible Automation Platform, PCP | – | mit Testsystemen aufbauen |
| 12 | Leapp-Upgrade, Konvertierung zwischen Derivaten | – | an einer Kopie einer VM prüfen |
| 01, 12 | Lifecycle-Termine und Preise | – (Platzhalter bzw. erfunden) | von der Herstellerseite ablesen |
