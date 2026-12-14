# Labor und Werkzeuge einrichten

*Erstellt am 14.12.2026.*

## Übungssystem

- Eine **virtuelle Maschine** mit Ubuntu 24.04 LTS oder einer anderen gängigen Distribution (Annahme: 2 CPU-Kerne, 2 GB RAM, 20 GB Platte). Ein Container oder WSL genügt für die Module 03 bis 06, 11 und 12; für Boot, Services, Installation und Firewall braucht man eine VM.
- Ein **normaler Benutzer mit `sudo`-Rechten**. Die Übungen legen Testkonten mit dem Präfix `ue-` an und entfernen sie wieder.
- Für Modul 09, Aufgabe 4: ein zweites System im selben Übungsnetz mit `sshd`. Adressen im Text (`192.0.2.20`) sind Dokumentationsadressen und müssen durch deine ersetzt werden.

## Pakete

Auf minimalen Systemen können diese Pakete fehlen: `rsync` (Modul 12), `iproute2`, `iputils-ping`, `dnsutils` (Modul 09), `man-db` (Modul 02), `strace` (Modul 01). Auf Debian und Ubuntu: `sudo apt install rsync iproute2 iputils-ping dnsutils man-db strace`.

## Vorgehen

1. VM anlegen, **Snapshot** nach der Installation (vor den Übungen).
2. Jede Übung legt ihre Dateien in einem eigenen Ordner im Home-Verzeichnis an (`~/uebungNN`) oder unter `/tmp`.
3. Vor Modul 05, 10 und 12 einen neuen Snapshot anlegen; sie ändern Konten, SSH, Firewall und Rechte.

## Testdaten

Alle Namen, Adressen und Dateiinhalte sind erfunden. Echte Kennwörter, Schlüssel oder Kundendaten gehören nicht in die Übungen.

## Aufräumen

Testkonten (`ue-anna`, `ue-ben`), Gruppe `ue-team` und die Übungsordner löschen die Übungen selbst (Modul 05). Sonst die VM auf den Snapshot zurücksetzen.
