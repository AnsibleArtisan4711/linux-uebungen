# RHEL-Familie (A18): Red Hat Enterprise Linux und AlmaLinux

Zwölf Module zum Betrieb von Systemen der RHEL-Familie: Grundlagen und Editionen, Installation und Boot, Subskription und Paketverwaltung, Administration und Dateisystem, systemd, Netzwerk und Firewall, Storage und Sicherung, SELinux und Sicherheit, Serverrollen, Container und Virtualisierung, Monitoring und Automation, Migration und Betrieb. Zu jedem Modul gehört eine Übung mit Hintergrund, Grundbegriffen, Aufgaben und nummerierten Schritten (Oberfläche: Cockpit und Installer, nach Wissensstand; Kommandozeile: im Container ausgeführt, wo möglich). **Wichtig:** Die Übungen liefen auf Ubuntu 24.04, nicht auf RHEL oder AlmaLinux; alle RHEL-spezifischen Befehle sind als nicht ausgeführt gekennzeichnet.

> **Prüfstand, ehrlich:** **Ausgeführt im Cloud-Container (Ubuntu 24.04, kein RHEL):** RPM-Bau und -Installation in ein privates Wurzelverzeichnis, `systemd-analyze` (Unit-Prüfung, Absicherung), `sshd -T`, `nft -c`, XFS und LVM-Metadaten auf Image-Dateien, `rsync`, `nginx` mit selbstsigniertem Zertifikat, Buildah, `qemu-img`, `cloud-init schema`, Ansible lokal, `git`, `fail2ban-regex`, `visudo`, `setfacl`. **Nicht ausgeführt:** `dnf`, `subscription-manager`, `semanage`, `restorecon`, `ausearch`, SELinux im Modus enforcing, `firewalld` und `firewall-cmd`, `nmcli`, Anaconda und Kickstart-Installation, GRUB und Secure Boot, `lvcreate` (device-mapper fehlt im Container), `libvirt`/`virsh`, Registry-Zugriff, `leapp`, Satellite, Ansible Automation Platform, OpenSCAP. Die Übungen wurden mit keinem Lernenden erprobt und nicht von einer Fachperson durchgesehen. Offene Punkte: [befehle-nicht-bestaetigt.md](befehle-nicht-bestaetigt.md) und [lehrplan-korrekturen.md](lehrplan-korrekturen.md).

## Umgebung

Ideal ist eine virtuelle Maschine mit AlmaLinux 9 oder RHEL 9 (Entwicklersubskription) zum Nachvollziehen der nicht ausgeführten Schritte; die Übungen selbst laufen auch unter Ubuntu 24.04 (VM oder WSL) mit den Paketen `rpm`, `nginx`, `openssl`, `ansible-core`, `git`, `xfsprogs`, `lvm2`, `rsync`, `acl`, `sudo`, `podman`, `buildah`, `qemu-utils`, `cloud-init`, `fail2ban`. Einrichtung: [werkzeuge-einrichten.md](werkzeuge-einrichten.md).

## Module

| Nr. | Thema | Dauer | Prio | Prüfstand |
|---|---|---|---|---|
| [01](01-grundlagen-editionen-und-zielbild/) | Grundlagen, Editionen und Zielbild der RHEL-Familie | 6,75 h (9 UE) | 1 | Kommandozeile im Ubuntu-Container ausgeführt; RHEL-Befehle nicht |
| [02](02-installation-boot-und-basiskonfiguration/) | Installation, Bootprozess und Basiskonfiguration | 6,75 h (9 UE) | 1 | Layout im Container; Installation nicht |
| [03](03-subskription-repositories-und-pakete/) | Subskription, Repositories und Paketverwaltung | 6,75 h (9 UE) | 1 | RPM im Container; dnf nicht |
| [04](04-administration-shell-und-dateisystem/) | Systemadministration, Shell und Dateisystem | 6,75 h (9 UE) | 1 | Kommandozeile im Ubuntu-Container ausgeführt; RHEL-Befehle nicht |
| [05](05-systemd-dienste-und-prozesse/) | systemd, Dienste und Prozessverwaltung | 6,75 h (9 UE) | 1 | Kommandozeile im Ubuntu-Container ausgeführt; RHEL-Befehle nicht |
| [06](06-netzwerk-firewall-und-fernzugriff/) | Netzwerk, Firewall und Fernzugriff | 6,75 h (9 UE) | 1 | Kommandozeile im Ubuntu-Container ausgeführt; RHEL-Befehle nicht |
| [07](07-storage-dateisysteme-und-sicherung/) | Storage, Dateisysteme und Sicherung | 6,75 h (9 UE) | 1 | Kommandozeile im Ubuntu-Container ausgeführt; RHEL-Befehle nicht |
| [08](08-sicherheit-selinux-und-compliance/) | Sicherheit, SELinux und Compliance | 6,75 h (9 UE) | 1 | nur Auswertung; SELinux nicht |
| [09](09-serverrollen-web-und-zertifikate/) | Serverrollen: Webserver, Zertifikate und Dienste | 6,75 h (9 UE) | 1 | Kommandozeile im Ubuntu-Container ausgeführt; RHEL-Befehle nicht |
| [10](10-container-virtualisierung-und-cloud/) | Container, Virtualisierung und Cloud-Images | 6,75 h (9 UE) | 2 | Buildah/qemu im Container; Registry und KVM nicht |
| [11](11-monitoring-automation-und-konfigurationsmanagement/) | Monitoring, Automation und Konfigurationsmanagement | 6,75 h (9 UE) | 2 | Kommandozeile im Ubuntu-Container ausgeführt; RHEL-Befehle nicht |
| [12](12-migration-betrieb-kosten-und-roadmap/) | Migration, Betriebsmodell, Kosten und Roadmap | 6,75 h (9 UE) | 2 | Rechenbeispiele; Leapp nicht |

Summe: 108 Unterrichtseinheiten zu 45 Minuten (81 Stunden). Priorität 1 = Pflicht, 2 = Vertiefung, 3 = bei Zeit. 

## Weitere Dateien

- [lehrplan.md](lehrplan.md): der überarbeitete Lehrplan mit zwölf Modulen.
- [werkzeuge-einrichten.md](werkzeuge-einrichten.md): Installation, Regeln, Aufräumen.
- [befehle-nicht-bestaetigt.md](befehle-nicht-bestaetigt.md) und [lehrplan-korrekturen.md](lehrplan-korrekturen.md).

## Aufbau eines Moduls

Ordner `NN-kurzname/` mit `README.md` und der Übung `NN.1-kurzname.md` (Hintergrund, Grundbegriffe, Aufgaben, Schritt für Schritt, Hinweise, Kontrollfragen, Musterlösung eingeklappt, Erweiterungen, Quellen).

## Hinweise

- Alle Namen und Adressen sind erfunden (`rhel-lab01.example.com`, `192.168.10.0/24`, `203.0.113.0/24`).
- Alles, was nur auf RHEL oder AlmaLinux geht, ist aus dem Wissensstand beschrieben und als **nicht ausgeführt** markiert.
- Produktnamen, Preise und Lifecycle-Termine sind Platzhalter oder erfunden; verbindlich ist nur die Herstellerseite.
- Die Übungen schreiben nur in `~/rh-NN`; jede endet mit „Aufräumen“.

## Lizenz

- **Code** (Beispieldateien und Skripte): [MIT-Lizenz](LICENSE)
- **Texte**: [CC BY 4.0](LICENSE-DOCS.md)
- Red Hat, Red Hat Enterprise Linux und OpenShift sind Marken von Red Hat, Inc.; AlmaLinux ist eine Marke der AlmaLinux OS Foundation. Dieses Repository steht in keiner Verbindung zu ihnen.

Autor: AnsibleArtisan4711
