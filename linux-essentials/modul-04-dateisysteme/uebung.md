# Übung Modul 04: Dateisysteme, Dateien und Verzeichnisse

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Wichtige Verzeichnisse des Dateisystems (FHS) und ihren Zweck nennen.
- Dateien kopieren, verschieben, verlinken und archivieren.
- Speicherverbrauch mit `df` und `du` analysieren.

## Voraussetzungen

Linux-Terminal. Skript Modul 04.

## Hintergrund

Unter Linux gibt es einen einzigen Verzeichnisbaum, der bei `/` beginnt. Weitere Datenträger werden an einer Stelle des Baums **eingehängt** (gemountet). Der Filesystem Hierarchy Standard legt fest, wofür Verzeichnisse wie `/etc`, `/var` und `/home` gedacht sind. **Links** machen eine Datei unter einem zweiten Namen erreichbar, **Archive** bündeln viele Dateien in eine.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **FHS** | Standard für die Verzeichnisstruktur |
| **Hard Link** | zweiter Name für dieselben Daten (Inode) |
| **Symbolischer Link** | Verweis auf einen Pfad |
| **Mount** | Einhängen eines Dateisystems in den Baum |

## Material

Ein Übungsordner `~/uebung04`, den du anlegst.

## Aufgabe

### Aufgabe 1: Verzeichnisse erkunden

Finde heraus, wofür `/etc`, `/var/log`, `/tmp` und `/home` gedacht sind, und prüfe es am System.

### Aufgabe 2: Dateien verwalten

Lege Dateien an, kopiere, benenne um und lösche sie.

### Aufgabe 3: Links

Erzeuge einen Hard Link und einen symbolischen Link und beobachte, was nach dem Löschen des Originals passiert.

### Aufgabe 4: Speicher und Archiv

Miss den Platz eines Verzeichnisses und packe es in ein komprimiertes Archiv.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Bash) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut und Zahlen können auf deinem System abweichen. Alle Befehle liefen wie beschrieben.*

### Aufgabe 1: Verzeichnisse erkunden

```bash
ls /
ls /etc | head
ls /var/log | head
df -h /tmp /home 2>/dev/null
findmnt / 2>/dev/null
```
Ordne jeder Ausgabe den Zweck des Verzeichnisses zu (Konfiguration, Logs, temporär, Benutzerdaten). Fehlt `/home` als eigener Mount, ist das normal.

### Aufgabe 2: Dateien verwalten

```bash
mkdir -p ~/uebung04/quelle ~/uebung04/ziel
cd ~/uebung04
echo "Inhalt A" > quelle/a.txt
cp quelle/a.txt ziel/
mv ziel/a.txt ziel/b.txt
cp -r quelle ziel/quelle-kopie
ls -R
rm ziel/b.txt
```
Erwartet: Nach `ls -R` stehen `quelle/a.txt`, `ziel/b.txt` und `ziel/quelle-kopie/a.txt`.

### Aufgabe 3: Links

```bash
cd ~/uebung04
echo "Original" > orig.txt
ln orig.txt hart.txt
ln -s orig.txt weich.txt
ls -li orig.txt hart.txt weich.txt
rm orig.txt
cat hart.txt
cat weich.txt
```
Erwartet: `orig.txt` und `hart.txt` haben dieselbe Inode-Nummer. Nach dem Löschen liest `hart.txt` weiter „Original“; `weich.txt` meldet „No such file or directory“.

### Aufgabe 4: Speicher und Archiv

```bash
cd ~/uebung04
du -sh quelle ziel
du -h --max-depth=1 .
tar -czf sicherung.tar.gz quelle ziel
tar -tzf sicherung.tar.gz
mkdir pruef && tar -xzf sicherung.tar.gz -C pruef
diff -r quelle pruef/quelle && echo "gleich"
```
Erwartet: `tar -t` listet die Dateien, `diff` meldet keine Unterschiede und `gleich` erscheint.

## Hinweise

- `rm -r` und `rm -f` nie mit einem Pfad aus einer Variablen ausführen, die leer sein kann.
- `tar` ohne `-f` liest vom Terminal; die Option `-f` gibt den Dateinamen an.
- Hard Links gibt es nur innerhalb eines Dateisystems und nicht für Verzeichnisse.

## Kontrollfragen

1. Worin unterscheidet sich ein Hard Link von einem symbolischen Link?
2. Was zeigt `du` und was `df`?
3. Warum liegen Logdateien in `/var` und nicht in `/etc`?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** `/etc` Konfiguration, `/var/log` Logdateien, `/tmp` temporäre Dateien, `/home` Benutzerdaten.

**Aufgabe 2:** Erwartete Struktur siehe oben.

**Aufgabe 3:** Hard Link teilt die Inode, überlebt das Löschen des Originalnamens; der symbolische Link zeigt auf den Pfad und ist danach „kaputt“.

**Aufgabe 4:** `diff -r` ohne Ausgabe und `gleich`.

**Kontrollfragen:** (1) Siehe Aufgabe 3. (2) `du` summiert den Platz von Dateien und Ordnern, `df` zeigt Belegung der Dateisysteme. (3) `/etc` ist für Konfiguration, `/var` für veränderliche Daten.

</details>

## Erweiterungen

- Vergleiche `tar -czf` mit `tar -cJf` (xz) in Größe und Zeit.
- Finde mit `find ~ -type l` alle symbolischen Links in deinem Home.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 04.
- Handbuchseiten (`man`) der verwendeten Werkzeuge auf dem Übungssystem.
