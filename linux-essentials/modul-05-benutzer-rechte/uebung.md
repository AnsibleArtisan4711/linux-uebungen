# Übung Modul 05: Benutzer, Gruppen und Rechte

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Benutzer und Gruppen anlegen, ändern und entfernen.
- Dateirechte lesen und mit `chmod` und `chown` setzen.
- Die Wirkung von `sudo` und Sonderrechten erklären.

## Voraussetzungen

Linux-System mit `sudo`-Rechten, am besten eine VM oder ein Container. Skript Modul 05.

## Hintergrund

Jeder Prozess läuft unter einem Benutzer und einer Gruppe, jede Datei hat Eigentümer, Gruppe und drei Rechtegruppen (Eigentümer, Gruppe, andere) mit Lesen, Schreiben und Ausführen. Konten stehen in `/etc/passwd`, die Passwort-Hashes in `/etc/shadow`. Administration läuft über `sudo`, damit die Arbeit mit Root-Rechten kurz und nachvollziehbar bleibt.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **UID/GID** | Nummer von Benutzer bzw. Gruppe |
| **Oktalmodus** | Rechte als Zahl, zum Beispiel 640 |
| **umask** | Maske, die Standardrechte neuer Dateien beschränkt |
| **sudo** | Befehl mit anderen (meist Root-)Rechten ausführen |

## Material

Übungsordner `/tmp/uebung05`. Testkonten `ue-anna` und `ue-ben` werden angelegt und am Ende entfernt.

## Aufgabe

### Aufgabe 1: Konten und Gruppe

Lege zwei Testbenutzer und eine Gruppe `ue-team` an und ordne sie zu.

### Aufgabe 2: Rechte lesen

Lies die Rechte von `/etc/passwd`, `/etc/shadow` und `/usr/bin/passwd` und erkläre sie.

### Aufgabe 3: Rechte setzen

Baue einen Teamordner, den nur die Gruppe `ue-team` ändern darf.

### Aufgabe 4: Aufräumen

Entferne alle Testkonten, die Gruppe und den Ordner wieder.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Bash) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut und Zahlen können auf deinem System abweichen. Alle Befehle liefen wie beschrieben (als Root mit `sudo`-Aufruf).*

### Aufgabe 1: Konten und Gruppe

```bash
sudo groupadd ue-team
sudo useradd -m -s /bin/bash -G ue-team ue-anna
sudo useradd -m -s /bin/bash ue-ben
id ue-anna
id ue-ben
getent group ue-team
```
Erwartet: `ue-anna` ist in `ue-team`, `ue-ben` nicht. Kennwörter brauchst du nicht zu setzen; arbeite mit `sudo -u` oder `su`.

### Aufgabe 2: Rechte lesen

```bash
ls -l /etc/passwd /etc/shadow /usr/bin/passwd
stat -c '%A %U:%G %n' /etc/passwd /etc/shadow
```
Lies die Rechte-Spalte. In `/usr/bin/passwd` steht an der Stelle des Eigentümer-Ausführungsrechts ein `s`. Schlage im Skript nach, was das bedeutet.

### Aufgabe 3: Rechte setzen

```bash
sudo mkdir -p /tmp/uebung05/team
sudo chown root:ue-team /tmp/uebung05/team
sudo chmod 2770 /tmp/uebung05/team
ls -ld /tmp/uebung05/team
sudo -u ue-anna touch /tmp/uebung05/team/anna.txt && echo "anna: ok"
sudo -u ue-ben touch /tmp/uebung05/team/ben.txt || echo "ben: verweigert"
ls -l /tmp/uebung05/team
```
Erwartet: `drwxrws---`, Anna darf schreiben, Ben bekommt „Permission denied“. Die Datei von Anna gehört der Gruppe `ue-team` (setgid).

### Aufgabe 4: Aufräumen

```bash
sudo rm -r /tmp/uebung05
sudo userdel -r ue-anna
sudo userdel -r ue-ben
sudo groupdel ue-team
getent passwd ue-anna ue-ben; getent group ue-team; echo "Rest: $?"
```
Erwartet: keine Treffer, am Ende `Rest: 2`.

## Hinweise

- `userdel -r` löscht das Home-Verzeichnis. Nur bei den Testkonten benutzen.
- Rechte nie mit `chmod 777` „reparieren“.
- Die Befehle `useradd` und `adduser` sind verschieden; `useradd` ist das portable Werkzeug.
- `/etc/shadow` nur lesen, nie mit einem Editor ändern.
- Die Warnung „mail spool not found“ von `userdel -r` ist harmlos.

## Kontrollfragen

1. Was bedeutet `2770` in drei Sätzen?
2. Warum liegen Passwort-Hashes nicht in `/etc/passwd`?
3. Wann ist `su -` besser als `sudo`, wann umgekehrt?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 2:** `/etc/passwd` ist für alle lesbar (`-rw-r--r--`), `/etc/shadow` nur für root (und je nach System die Gruppe `shadow`). Das `s` bei `passwd` ist das setuid-Bit: Das Programm läuft mit den Rechten seines Eigentümers (root), damit jeder Benutzer sein eigenes Kennwort ändern kann.

**Aufgabe 3:** `2` ist setgid auf dem Ordner (neue Dateien erben die Gruppe), `7` Eigentümer rwx, `7` Gruppe rwx, `0` andere nichts. Anna ist in der Gruppe, Ben nicht.

**Aufgabe 4:** Die abschließende Abfrage findet nichts.

**Kontrollfragen:** (1) Siehe Aufgabe 3. (2) `/etc/passwd` muss lesbar sein, damit Programme Namen und IDs auflösen. Die Hashes liegen in `/etc/shadow`, die nur Root lesen darf. (3) `sudo` protokolliert und vergibt Rechte für einen Befehl, `su -` wechselt in eine komplette Sitzung des anderen Benutzers.

</details>

## Erweiterungen

- Setze mit `setfacl` eine ACL für `ue-ben` auf Leserechte (falls die ACL-Werkzeuge installiert sind).
- Ermittle mit `find / -perm -4000 -type f 2>/dev/null` alle setuid-Dateien und erkläre drei.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 05.
- Handbuchseiten (`man`) der verwendeten Werkzeuge auf dem Übungssystem.
