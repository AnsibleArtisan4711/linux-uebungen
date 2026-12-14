# Übung Modul 03: Command Line Grundlagen

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Befehle mit Optionen und Argumenten sicher aufbauen.
- Wildcards, Quoting und Exit Codes anwenden und unterscheiden.
- History und Aliase nutzen.

## Voraussetzungen

Ein Linux-Terminal mit Bash. Skript Modul 03.

## Hintergrund

Die Shell zerlegt jede Zeile in Wörter, ersetzt Platzhalter und Variablen und startet erst dann den Befehl. Wer diese Reihenfolge kennt, versteht, warum `*` vor dem Programm aufgelöst wird und warum Anführungszeichen den Unterschied machen. Jeder Befehl meldet mit einem **Exit Code**, ob er geklappt hat (0 heißt Erfolg).

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Globbing** | Dateinamen-Ersetzung durch die Shell (`*`, `?`, `[ ]`) |
| **Quoting** | Schutz von Zeichen vor der Shell (`'…'`, `"…"`, `\`) |
| **Exit Code** | Rückgabewert eines Befehls, in `$?` |
| **Alias** | Kurzname für einen Befehl |

## Material

Ein leeres Übungsverzeichnis, das du in Schritt 1 anlegst.

## Aufgabe

### Aufgabe 1: Übungsordner und Navigation

Lege einen Übungsordner mit Unterordnern an und bewege dich darin.

### Aufgabe 2: Wildcards

Wähle mit einem einzigen Muster nur bestimmte Dateien aus.

### Aufgabe 3: Quoting

Lege Dateien mit Leerzeichen im Namen an und lösche gezielt eine davon.

### Aufgabe 4: Exit Codes und Alias

Lies die Exit Codes erfolgreicher und fehlgeschlagener Befehle und lege einen Alias an.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Bash) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut und Zahlen können auf deinem System abweichen. Alle Befehle liefen wie beschrieben; der Alias nur interaktiv (siehe Hinweise).*

### Aufgabe 1: Übungsordner und Navigation

```bash
mkdir -p ~/uebung03/daten/alt
cd ~/uebung03
pwd
ls -la
cd daten/alt && pwd && cd ../.. && pwd
cd -
```
Erwartet: `pwd` zeigt der Reihe nach `~/uebung03`, `.../daten/alt`, `.../uebung03`; `cd -` springt zurück in den vorherigen Ordner und gibt ihn aus.

### Aufgabe 2: Wildcards

```bash
cd ~/uebung03/daten
touch bericht1.txt bericht2.txt bericht10.txt notiz.md log.old
ls bericht?.txt
ls bericht*.txt
ls *.{txt,md}
ls [bn]*
```
Vergleiche, welche Dateien jedes Muster trifft. `?` steht für genau ein Zeichen, `*` für beliebig viele.

### Aufgabe 3: Quoting

```bash
cd ~/uebung03/daten
touch "mein Bericht.txt" "mein Entwurf.txt"
ls
rm mein Bericht.txt
rm "mein Bericht.txt"
ls
```
Der erste `rm` ohne Anführungszeichen sieht zwei Wörter, `mein` und `Bericht.txt`, und meldet Fehler, weil beide nicht existieren. Der zweite mit Anführungszeichen löscht die Datei.

### Aufgabe 4: Exit Codes und Alias

```bash
ls ~/uebung03; echo "Exit: $?"
ls /gibt/es/nicht; echo "Exit: $?"
grep -q notiz ~/uebung03/daten/notiz.md; echo "Exit: $?"
alias ll='ls -lah'
ll ~/uebung03
type ll
unalias ll
```
Erwartet: 0 beim erfolgreichen `ls`, ein Wert ungleich 0 beim Fehler (bei GNU `ls` ist es 2). Der Alias gilt nur in dieser Sitzung.

## Hinweise

- `rm` mit Wildcards immer zuerst mit `ls` und demselben Muster prüfen.
- Einfache Anführungszeichen schützen alles, doppelte lassen `$` und Backticks wirken.
- Aliase wirken nur in der **interaktiven** Shell. Prüfst du die Befehle mit einem Skript, bleibt `ll` unbekannt; tippe sie dann von Hand ins Terminal. Ein Alias in `~/.bashrc` macht ihn dauerhaft.

## Kontrollfragen

1. Wer löst `*` auf, die Shell oder `ls`?
2. Was liefert `echo "$?"` direkt nach einem erfolgreichen Befehl?
3. Warum braucht `rm mein Bericht.txt` Anführungszeichen?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 2:** `bericht?.txt` trifft `bericht1.txt` und `bericht2.txt` (nicht `bericht10.txt`). `bericht*.txt` trifft alle drei. `*.{txt,md}` trifft alle `.txt`-Dateien und `notiz.md`. `[bn]*` trifft alle Dateien, die mit `b` oder `n` beginnen.

**Aufgabe 3:** Nach dem zweiten `rm` fehlt nur `mein Bericht.txt`; `mein Entwurf.txt` bleibt.

**Aufgabe 4:** Exit-Codes 0, ungleich 0 (2 bei GNU `ls`), 0. `type ll` meldet, dass `ll` ein Alias ist.

**Kontrollfragen:** (1) Die Shell, vor dem Start des Programms. (2) `0`. (3) Ohne Anführungszeichen zerlegt die Shell den Namen an den Leerzeichen in zwei Argumente.

</details>

## Erweiterungen

- Rufe mit `!!` und `!$` frühere Befehle bzw. Argumente aus der History ab.
- Setze eine Variable in einfachen und doppelten Anführungszeichen und vergleiche die Ausgabe.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 03.
- Handbuchseiten (`man`) der verwendeten Werkzeuge auf dem Übungssystem.
