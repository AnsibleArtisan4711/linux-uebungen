# Nicht bestätigte Befehle und Wege

Stand 14.12.2026.

- **Ausgeführt** (Ubuntu 24.04 im Container, als Root, Bash): alle Befehle der Module 03, 04, 05, 06, 11 und 12; in Modul 01, 02, 08 und 09 die Teile, die im Kopf der Übung genannt sind. Die Ausgaben stimmten mit den Erwartungen überein. Folgende Anpassungen ergaben sich aus dem Lauf: Hinweis zu Aliasen in Modul 03, Warnung von `userdel -r` in Modul 05, nachinstallierte Pakete in Modul 09 und 12, Root-Einschränkung in Modul 12.
- **Nicht ausgeführt:** Modul 07 (Paketverwaltung) und Modul 10 (Härtung, SSH, Firewall) bis auf die Konten-Abfrage; in Modul 02 die Installation; in Modul 08 die Service- und Cron-Teile (kein systemd im Container); in Modul 09 die SSH-Schlüsselverteilung; die `dnf`- und `rpm`-Aufrufe für Fedora/RHEL in allen Modulen.
- **Nicht bestätigt:** Menütexte von Installern, Namen von Diensten (`ssh` oder `sshd`), Ausgabeformate anderer Distributionen und Versionen, Supportzeiträume (Modul 01, immer aktuelle Herstellerseite verwenden).
- Die Aufgabe „Distributionsvergleich“ in Modul 01 ist eine Rechercheaufgabe und hat keine feste Lösung.
- Zeitangaben der Übungen sind Schätzungen.
