# LPIC-2 (A16)

Übungsreihe zur Vorbereitung auf LPIC-2: Kapazitätsplanung, Kernel und Systemstart, Dateisysteme und Speicher, Netzwerk, Wartung, DNS mit BIND, Web und Proxy, Samba und NFS, DHCP/PAM/LDAP, Mail und Systemsicherheit. 12 Module, 110 Unterrichtseinheiten zu 45 Minuten, davon 1 Modul mit Priorität 3 (nur bei Zeit). Keine Prüfungsfragen. Die Aufgabentexte und Kontrollfragen stammen aus dem Lehrplan A16 (Reihe „Lehrplan-Prompts“, Datei `A16-lpic-2.md`) und sind unverändert; Hinweise, Musterlösungen und Ergänzungen sind Teil der Ausarbeitung und gekennzeichnet.

> **Prüfstand, ehrlich:** **Im Cloud-Container ausgeführt (Ubuntu 24.04.5), nicht in Hyper-V-VMs.** Die Ausgaben in den Ordnern `beispiele/` stammen von echten Läufen; was Kernelmodule, systemd oder Hardware braucht, ist gekennzeichnet. Von lpi.org wurden nur die Themenüberschriften gelesen (Stand 25.11.2026). Offene Punkte: [`befehle-nicht-bestaetigt.md`](befehle-nicht-bestaetigt.md); Anmerkungen zum Lehrplan: [`lehrplan-korrekturen.md`](lehrplan-korrekturen.md).

## Umgebung

Eine **Linux-Server-VM** (Debian oder Ubuntu) und eine **Linux-Client-VM** auf einem privaten Hyper-V-Switch ohne Heimnetz, Snapshots vor jeder Übung. Das Labor wurde **nicht** aufgebaut. Die Skripte arbeiten als root unter `/tmp/lpic2`.

## Module

| Nr. | Modul | Zeit | Prüfstand |
|---|---|---|---|
| 01 | [LPIC-2 Grundlagen und Linux Engineer Operating Model](01-grundlagen-und-arbeitsweise/) | 6 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 02 | [Capacity Planning and Performance Analysis](02-kapazitaet-und-leistung/) | 6,75 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 03 | [Linux Kernel and System Startup](03-kernel-und-systemstart/) | 7,5 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 04 | [Filesystems, Devices and Advanced Storage](04-dateisysteme-und-speicher/) | 7,5 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 05 | [Advanced Networking Configuration](05-netzwerk-konfiguration/) | 7,5 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 06 | [System Maintenance, Source Builds and Backup](06-wartung-und-sicherung/) | 6 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 07 | [DNS Services with BIND](07-dns-mit-bind/) | 6,75 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 08 | [Web and Proxy Services](08-web-und-proxy/) | 6,75 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 09 | [File Sharing with Samba and NFS](09-dateifreigaben-samba-nfs/) | 6,75 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 10 | [Network Client Management and Authentication](10-dhcp-pam-ldap/) | 7,5 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 11 | [E-Mail Services and System Security](11-mail-und-systemsicherheit/) | 7,5 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 12 | [LPIC-2 Exam Readiness und Abschluss-Lab](12-pruefungsvorbereitung-und-abschluss-lab/) (Priorität 3) | 6 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |

Summe 82,5 Stunden.

## Weitere Dateien

- [werkzeuge-einrichten.md](werkzeuge-einrichten.md): benötigte Werkzeuge und Regeln für das Labor.
- [befehle-nicht-bestaetigt.md](befehle-nicht-bestaetigt.md) und [lehrplan-korrekturen.md](lehrplan-korrekturen.md).
- Seit dem 18.12.2026 hat jedes Modul „Hintergrund“ und „Schritt für Schritt“ mit der Kennzeichnung ausgeführt oder nicht ausgeführt je Aufgabe.

## Aufbau eines Moduls

Ordner `NN-kurzname/` mit `README.md`, der Übung `NN.1-….md` (Lernziele, Voraussetzungen, Grundbegriffe, Aufgaben, Hinweise, Kontrollfragen, einklappbare Musterlösung, Erweiterungen, Quellen), den Skripten und Beispieldaten des Moduls und einem Ordner `beispiele/` mit den echten Ausgaben der Läufe. Die Skripte der Module liegen im jeweiligen Modulordner und binden `../lab.sh` ein. Benötigt: Bash, BIND, Apache, nginx, Squid, Samba, ISC dhcpd, OpenLDAP, Postfix, Dovecot, vsftpd, OpenSSH, OpenVPN, nftables, iproute2, sysstat, build-essential, rsync, pamtester (siehe `befehle-nicht-bestaetigt.md`). Nur im Testlabor ausführen.

## Hinweise

- Alle Namen, Adressen und Kennwörter sind erfunden (Laborwerte).
- Die Skripte arbeiten unter `/tmp/lpic2` und räumen am Ende auf; nie auf einem Produktivsystem ausführen.
- Die Ausgaben stammen aus dem Cloud-Container; Kernel, Hardware und Prozessnummern weichen ab.

## Lizenz

- Skripte: MIT, siehe [`LICENSE`](LICENSE)
- Texte: CC BY 4.0, siehe [`LICENSE-DOCS.md`](LICENSE-DOCS.md)

*Lizenz: Text CC BY 4.0, Skripte MIT, siehe `LICENSE-DOCS.md` und `LICENSE` im Kursordner. Alle Personen, Firmen, Zahlen und Termine sind frei erfunden. Windows und Windows Server sind Marken der Microsoft Corporation; dieses Dokument steht in keiner Verbindung zu Microsoft.*
