# LPIC-1 (A15)

Übungsreihe zur Vorbereitung auf LPIC-1: Systemarchitektur, Installation und Paketverwaltung, Befehlszeile, Prozesse und Textverarbeitung, Dateisysteme und Rechte, Skripte, Benutzeroberflächen, Benutzer und Zeitsteuerung, Systemdienste, Netzwerkgrundlagen, Sicherheit. 12 Module, 112 Unterrichtseinheiten zu 45 Minuten, davon 1 Modul mit Priorität 2 (Vertiefung). Keine Prüfungsfragen. Die Aufgabentexte und Kontrollfragen stammen aus dem Lehrplan A15 (Reihe „Lehrplan-Prompts“, Datei `A15-lpic-1.md`) und sind unverändert; Hinweise, Musterlösungen und Ergänzungen sind Teil der Ausarbeitung und gekennzeichnet.

> **Prüfstand, ehrlich:** **Im Cloud-Container ausgeführt (Ubuntu 24.04.5), nicht in Hyper-V-VMs.** Die Ausgaben in den Ordnern `beispiele/` stammen von echten Läufen; was echten Start, Kernelmodule oder systemd braucht, ist gekennzeichnet. Von lpi.org wurden nur die Themenüberschriften gelesen (Stand 25.11.2026). Offene Punkte: [`befehle-nicht-bestaetigt.md`](befehle-nicht-bestaetigt.md); Anmerkungen zum Lehrplan: [`lehrplan-korrekturen.md`](lehrplan-korrekturen.md).

## Umgebung

Eine **Linux-Server-VM** (Debian oder Ubuntu) und eine **Linux-Client-VM** auf einem privaten Hyper-V-Switch ohne Heimnetz, Snapshots vor jeder Übung. Das Labor wurde **nicht** aufgebaut. Die Skripte arbeiten als root unter `/tmp/lpic1`.

## Module

| Nr. | Modul | Zeit | Prüfstand |
|---|---|---|---|
| 01 | [LPIC-1 Grundlagen und Linux System Architecture](01-system-architecture/) | 6 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 02 | [Linux Installation, Partitionierung und Boot Management](02-installation-partitionierung/) | 7,5 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 03 | [Package Management Debian und RPM/YUM](03-paketverwaltung/) | 6,75 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 04 | [GNU/Unix Command Line Essentials](04-befehlszeile/) | 7,5 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 05 | [Processes, Text Processing und Regular Expressions](05-prozesse-und-textverarbeitung/) | 7,5 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 06 | [Filesystems, Permissions und FHS](06-dateisysteme-und-rechte/) | 7,5 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 07 | [Shells, Bash Environment und Scripting](07-bash-und-skripte/) | 6,75 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 08 | [User Interfaces, X11 und Accessibility](08-benutzeroberflaechen-x11/) (Priorität 2) | 5,25 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 09 | [Administrative Tasks und Localisation](09-benutzer-cron-lokalisierung/) | 7,5 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 10 | [Essential System Services](10-systemdienste/) | 6,75 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 11 | [Networking Fundamentals und Client DNS](11-netzwerk-grundlagen/) | 7,5 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |
| 12 | [Security und LPIC-1 Exam Readiness](12-sicherheit-und-pruefungsvorbereitung/) | 7,5 h | Skripte im Container ausgeführt (Ubuntu 24.04.5); Hyper-V-Labor-VM nicht aufgebaut. |

Summe 84 Stunden.

## Weitere Dateien

- [werkzeuge-einrichten.md](werkzeuge-einrichten.md): benötigte Werkzeuge und Regeln für das Labor.
- [befehle-nicht-bestaetigt.md](befehle-nicht-bestaetigt.md) und [lehrplan-korrekturen.md](lehrplan-korrekturen.md).
- Seit dem 18.12.2026 hat jedes Modul „Hintergrund“ und „Schritt für Schritt“ mit der Kennzeichnung ausgeführt oder nicht ausgeführt je Aufgabe.

## Aufbau eines Moduls

Ordner `NN-kurzname/` mit `README.md`, der Übung `NN.1-….md` (Lernziele, Voraussetzungen, Grundbegriffe, Aufgaben, Hinweise, Kontrollfragen, einklappbare Musterlösung, Erweiterungen, Quellen), den Skripten und Beispieldaten des Moduls und einem Ordner `beispiele/` mit den echten Ausgaben der Läufe. Die Skripte der Module liegen im jeweiligen Modulordner und binden `../lab.sh` ein. Benötigt: Bash, Coreutils, util-linux, e2fsprogs, dpkg/apt, rpm, Xvfb, rsyslog, logrotate, Postfix, OpenSSH, GnuPG, iproute2, shellcheck (siehe `befehle-nicht-bestaetigt.md`). Nur im Testlabor ausführen.

## Hinweise

- Alle Namen, Adressen und Kennwörter sind erfunden (Laborwerte).
- Die Skripte arbeiten unter `/tmp/lpic1` und räumen am Ende auf; nie auf einem Produktivsystem ausführen.
- Die Ausgaben stammen aus dem Cloud-Container; Kernel, Hardware und Prozessnummern weichen ab.

## Lizenz

- Skripte: MIT, siehe [`LICENSE`](LICENSE)
- Texte: CC BY 4.0, siehe [`LICENSE-DOCS.md`](LICENSE-DOCS.md)

*Lizenz: Text CC BY 4.0, Skripte MIT, siehe `LICENSE-DOCS.md` und `LICENSE` im Kursordner. Alle Personen, Firmen, Zahlen und Termine sind frei erfunden. Windows und Windows Server sind Marken der Microsoft Corporation; dieses Dokument steht in keiner Verbindung zu Microsoft.*
