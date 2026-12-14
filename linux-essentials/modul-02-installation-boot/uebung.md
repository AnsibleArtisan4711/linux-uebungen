# Übung Modul 02: Installation, Bootprozess und erste Orientierung

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Den Bootprozess in seine Stufen gliedern und am laufenden System nachsehen.
- Systeminformationen mit Standardwerkzeugen erheben.
- Hilfe im System finden (`man`, `--help`, `info`).

## Voraussetzungen

Ein Linux-System mit Terminal. Für die Installationsübung (Aufgabe 4) zusätzlich eine virtuelle Maschine und ein Installationsmedium. Skript Modul 02.

## Hintergrund

Der Start eines Linux-Systems läuft in Stufen: Firmware, Bootloader, Kernel, Init-System (heute meist systemd), Anmeldung. Wer die Stufen kennt, weiß bei einem Fehler, wo er suchen muss. Für die erste Orientierung auf einem fremden System genügen wenige Befehle, die Hardware, Speicher, Laufzeit und Version zeigen. Hilfe ist im System selbst eingebaut.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Bootloader** | lädt den Kernel (zum Beispiel GRUB) |
| **Init-System** | erster Prozess nach dem Kernel, startet die Dienste |
| **TTY** | Terminal-Gerät für Texteingabe |
| **Partition** | Abschnitt eines Datenträgers |

## Material

Terminal. Für Aufgabe 4: eine VM mit mindestens 2 GB RAM und 20 GB Platte (Annahme).

## Aufgabe

### Aufgabe 1: Bootstufen finden

Ermittle, welches Init-System läuft, wie lange der Start dauerte und welche Kernel-Parameter gesetzt waren.

### Aufgabe 2: Inventur

Erhebe CPU, Arbeitsspeicher, Datenträger und Laufzeit des Systems.

### Aufgabe 3: Hilfe finden

Finde ohne Internet heraus, was die Option `-h` bei `ls` und `df` bewirkt.

### Aufgabe 4: Installation planen

Plane eine Installation in einer VM: Partitionsschema, Benutzer, Netzwerk. Führe sie aus, wenn eine VM bereitsteht.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Bash) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut und Zahlen können auf deinem System abweichen. Teilweise: Boot- und Installationsteile sind in einem Container nicht prüfbar; die Installation (Aufgabe 4) wurde nicht ausgeführt.*

### Aufgabe 1: Bootstufen finden

```bash
ps -p 1 -o comm=
cat /proc/cmdline
systemd-analyze 2>/dev/null || echo "systemd-analyze nicht verfügbar"
```
Erwartet: In der ersten Zeile steht der Name des Init-Prozesses (oft `systemd`). In Containern fehlt `systemd-analyze` oder meldet, dass systemd nicht läuft.

### Aufgabe 2: Inventur

```bash
lscpu | head -12
free -h
lsblk
df -h
uptime
```
Notiere Kernzahl, Gesamtspeicher, die Datenträger samt Größe und die Laufzeit.

### Aufgabe 3: Hilfe finden

```bash
ls --help | head -20
man ls | head -30
whatis df
apropos -s 1 disk 2>/dev/null | head
```
`apropos` braucht eine Handbuch-Datenbank; fehlt sie, melde das als Beobachtung und arbeite mit `man`.

### Aufgabe 4: Installation planen

1. Lege auf Papier fest: ein Datenträger, Partitionen für EFI (falls UEFI), Root und Swap oder ohne Swap, Benutzername, Hostname.
2. Starte die VM vom Installationsmedium und folge dem Installer der gewählten Distribution. Die Menünamen sind je Distribution und Version verschieden; notiere deine.
3. Prüfe nach dem ersten Start `lsblk`, `hostnamectl` und `id` und vergleiche mit deinem Plan.

## Hinweise

- Im Container oder unter WSL gibt es keinen eigenen Bootvorgang; Aufgabe 1 zeigt dort nur Teile.
- `whatis` und `apropos` brauchen das Paket `man-db` samt Datenbank; auf minimalen Systemen fehlen sie.
- Die Installation löscht den Datenträger der VM. Nie auf dem Rechner mit den eigenen Daten üben.

## Kontrollfragen

1. In welcher Reihenfolge laufen Firmware, Bootloader, Kernel und Init?
2. Was zeigt `free -h` und was `df -h`?
3. Wann nimmst du `man`, wann `--help`?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Auf einem normalen System steht `systemd` in der ersten Zeile; `/proc/cmdline` zeigt Kernel-Parameter wie `root=...`.

**Aufgabe 2:** Werte systemabhängig. Richtig ist, wenn jede Angabe aus dem passenden Befehl stammt (`lscpu`, `free`, `lsblk`/`df`, `uptime`).

**Aufgabe 3:** `-h` bedeutet bei `ls -l` und `df` „human readable“: Größen in K, M, G. (`ls -h` wirkt nur zusammen mit `-l` oder `-s`.)

**Aufgabe 4:** Kein einheitliches Ergebnis; der Vergleich Plan gegen `lsblk` ist der Nachweis.

**Kontrollfragen:** (1) Firmware, Bootloader, Kernel, Init. (2) `free` zeigt den Arbeitsspeicher, `df` den belegten Platz der eingehängten Dateisysteme. (3) `--help` für die schnelle Syntax, `man` für die vollständige Beschreibung.

</details>

## Erweiterungen

- Ermittle mit `systemd-analyze blame`, welcher Dienst den Start am meisten bremst (nur auf einem echten systemd-System).
- Lies die Handbuchseite von `systemd-analyze`.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 02.
- Handbuchseiten (`man`) der verwendeten Werkzeuge auf dem Übungssystem.
