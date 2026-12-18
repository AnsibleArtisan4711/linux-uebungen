# LPIC-3 (A17)

Übungsreihe zur Vorbereitung auf LPIC-3: Mixed Environments (Samba, Active Directory, FreeIPA, NFS), Security (Kryptografie, Host- und Netzwerksicherheit), Virtualization and Containerization sowie High Availability and Storage Clusters, dazu Betrieb und Dokumentation. 12 Module, 114 Unterrichtseinheiten zu 45 Minuten, davon 1 Modul mit Priorität 3 (nur bei Zeit). Keine Prüfungsfragen. Die Aufgabentexte und Kontrollfragen stammen aus dem Lehrplan A17 (Reihe „Lehrplan-Prompts“, Datei `A17-lpic-3.md`) und sind unverändert; Hinweise, Musterlösungen und Ergänzungen sind Teil der Ausarbeitung und gekennzeichnet.

> **Prüfstand, ehrlich:** **Im Cloud-Container ausgeführt (Ubuntu 24.04.5), nicht in Hyper-V-VMs.** Die Ausgaben in den Ordnern `beispiele/` stammen von echten Läufen; was Kernelmodule, systemd, Hardware oder fremde Systeme braucht, ist gekennzeichnet. Von lpi.org wurden die Spezialisierungen (Version 3.0, Stand 25.11.2026) und für 300-300 die Gliederung der Ziele gelesen; die Module 2 und 3 folgen 300-300 und nicht dem Excel-Blatt. Offene Punkte: [`befehle-nicht-bestaetigt.md`](befehle-nicht-bestaetigt.md); Anmerkungen zum Lehrplan: [`lehrplan-korrekturen.md`](lehrplan-korrekturen.md).

## Umgebung

Eine **Linux-Server-VM** (Debian oder Ubuntu) und eine **Linux-Client-VM** auf einem privaten Hyper-V-Switch ohne Heimnetz, Snapshots vor jeder Übung. Das Labor wurde **nicht** aufgebaut. Die Skripte arbeiten als root unter `/tmp/lpic3`.

## Module

| Nr. | Modul | Zeit | Prüfstand |
|---|---|---|---|
| 01 | [LPIC-3 Grundlagen und Enterprise Linux Professional Roadmap](01-grundlagen-und-roadmap/) | 6 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 02 | [LPIC-3 Mixed Environment – Samba Basics und Active Directory Domains](02-samba-active-directory/) | 7,5 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 03 | [LPIC-3 Mixed Environment – Samba-Freigaben, Clients und Identity Management (FreeIPA, NFS)](03-samba-freigaben-und-identity/) | 7,5 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 04 | [LPIC-3 Security – Cryptography and PKI](04-kryptografie-und-pki/) | 7,5 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 05 | [LPIC-3 Security – Host Security and Access Control](05-host-sicherheit/) | 7,5 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 06 | [LPIC-3 Security – Network Security and Vulnerability Assessment](06-netzwerk-sicherheit/) | 7,5 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 07 | [LPIC-3 Virtualization – Full Virtualization](07-vollvirtualisierung/) | 7,5 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 08 | [LPIC-3 Containerization and VM Provisioning](08-container-und-provisionierung/) | 7,5 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 09 | [LPIC-3 High Availability – Cluster Architecture](09-ha-cluster-architektur/) | 7,5 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 10 | [LPIC-3 High Availability – Storage and Load Balancing](10-ha-speicher-und-lastverteilung/) | 7,5 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 11 | [Enterprise Operations, Troubleshooting and Documentation](11-betrieb-und-dokumentation/) | 6 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 12 | [LPIC-3 Exam Readiness und Abschluss-Lab](12-pruefungsvorbereitung-und-abschluss/) (Priorität 3) | 6 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |

Summe 85,5 Stunden.

## Weitere Dateien

- [werkzeuge-einrichten.md](werkzeuge-einrichten.md): benötigte Werkzeuge und Regeln für das Labor.
- [befehle-nicht-bestaetigt.md](befehle-nicht-bestaetigt.md) und [lehrplan-korrekturen.md](lehrplan-korrekturen.md).
- Seit dem 18.12.2026 hat jedes Modul „Hintergrund“ und „Schritt für Schritt“ mit der Kennzeichnung ausgeführt oder nicht ausgeführt je Aufgabe.

## Aufbau eines Moduls

Ordner `NN-kurzname/` mit `README.md`, der Übung `NN.1-….md` (Lernziele, Voraussetzungen, Grundbegriffe, Aufgaben, Hinweise, Kontrollfragen, einklappbare Musterlösung, Erweiterungen, Quellen), den Skripten und Beispieldaten des Moduls und einem Ordner `beispiele/` mit den echten Ausgaben der Läufe. Die Skripte der Module liegen im jeweiligen Modulordner und binden `../lab.sh` ein. Benötigt: Bash, Samba (mit `samba-tool`, Python 3.12), OpenSSL, GnuPG, AIDE, cryptsetup, nftables, Suricata, wireguard-tools, OpenVPN, nmap, fail2ban, QEMU-Werkzeuge, libvirt-clients, Podman, Buildah, skopeo, cloud-init, Ansible, Corosync, Pacemaker, DRBD-Werkzeuge, tgt, multipath-tools, HAProxy, Keepalived, restic, Prometheus (promtool), rsyslog, Git (siehe `befehle-nicht-bestaetigt.md`). Nur im Testlabor ausführen.

## Hinweise

- Alle Namen, Adressen und Kennwörter sind erfunden (Laborwerte).
- Die Skripte arbeiten unter `/tmp/lpic3` und räumen am Ende auf; nie auf einem Produktivsystem ausführen. Portscans nur gegen eigene Laboradressen.
- Die Ausgaben stammen aus dem Cloud-Container; Kernel, Hardware und Prozessnummern weichen ab.

## Lizenz

- Skripte: MIT, siehe [`LICENSE`](LICENSE)
- Texte: CC BY 4.0, siehe [`LICENSE-DOCS.md`](LICENSE-DOCS.md)

*Lizenz: Text CC BY 4.0, Skripte MIT, siehe `LICENSE-DOCS.md` und `LICENSE` im Kursordner. Alle Personen, Firmen, Zahlen und Termine sind frei erfunden. Windows und Windows Server sind Marken der Microsoft Corporation; dieses Dokument steht in keiner Verbindung zu Microsoft.*
