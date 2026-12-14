# Übung Modul 12: Troubleshooting, Backup, Migration und Prüfungsvorbereitung

| | |
|---|---|
| **Geschätzte Zeit** | 4 bis 5 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Eine Störung systematisch eingrenzen (Symptom, Hypothese, Test, Maßnahme).
- Ein Backup erstellen, prüfen und testweise wiederherstellen.
- Backup, Migration und Wiederanlauf unterscheiden und eine Notfallliste anlegen.

## Voraussetzungen

Test-VM mit `sudo`, Platz für Sicherungen, `rsync` installiert (falls nicht: `sudo apt install rsync`). Skript Modul 12; die übrigen Module als Wissensbasis.

## Hintergrund

Bei Störungen hilft eine feste Reihenfolge: Symptom genau beschreiben, eingrenzen, eine Ursache vermuten, mit einem Test prüfen, erst dann eine Änderung vornehmen und das Ergebnis kontrollieren. Ein **Backup** ist erst dann ein Backup, wenn die Wiederherstellung geprüft ist. Migration und Notfallplanung (BCDR) bauen darauf auf: Man muss wissen, was gesichert wird, wie lange die Wiederherstellung dauert und wer sie auslöst.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **RPO** | Wie viel Datenverlust ist tragbar (Zeit) |
| **RTO** | Wie lange darf die Wiederherstellung dauern |
| **Wiederherstellungstest** | Nachweis, dass ein Backup funktioniert |
| **3-2-1** | drei Kopien, zwei Medien, eine außer Haus |

## Material

Ein Übungsordner mit erfundenen Daten.

## Aufgabe

### Aufgabe 1: Störung eingrenzen

Löse in der VM absichtlich eine harmlose Störung aus (Rechtefehler) und grenze sie mit Befehlen ein.

### Aufgabe 2: Backup erstellen

Sichere einen Ordner mit `rsync` und prüfe die Sicherung.

### Aufgabe 3: Wiederherstellen

Zerstöre absichtlich eine Datei im Original und hole sie aus dem Backup zurück.

### Aufgabe 4: Notfallliste

Schreibe eine Notfallliste für ein kleines System mit RPO und RTO.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Bash) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut und Zahlen können auf deinem System abweichen. Alle Befehle liefen wie beschrieben (Aufgabe 1 als Root nur eingeschränkt, siehe Hinweise; `rsync` nachinstalliert).*

### Aufgabe 1: Störung eingrenzen

```bash
mkdir -p ~/uebung12/web && cd ~/uebung12
echo "Willkommen" > web/index.html
chmod 000 web/index.html
cat web/index.html
ls -l web/
id
stat -c '%A %U:%G' web/index.html
chmod 644 web/index.html
cat web/index.html
```
Das Symptom ist „Permission denied“. Die Befehle grenzen es ein: Datei existiert, Rechte `----------`. Hypothese: fehlendes Leserecht. Maßnahme: `chmod 644`. Kontrolle: Lesen klappt.

### Aufgabe 2: Backup erstellen

```bash
cd ~/uebung12
mkdir -p daten backup
for i in 1 2 3; do echo "Datensatz $i" > daten/d$i.txt; done
rsync -a --delete daten/ backup/daten/
diff -r daten backup/daten && echo "Backup gleich"
find backup -type f | sort
```
Erwartet: `Backup gleich` und drei Dateien im Backup. `--delete` spiegelt auch Löschungen; das ist ein Spiegel, keine Versionssicherung.

### Aufgabe 3: Wiederherstellen

```bash
cd ~/uebung12
cp -a backup/daten backup-bleibt
rm daten/d2.txt
ls daten
rsync -a backup-bleibt/ daten/
ls daten
cat daten/d2.txt
```
Erwartet: Nach dem Löschen fehlt `d2.txt`, nach `rsync` ist sie wieder da. Der Zwischenschritt `backup-bleibt` zeigt: Mit `--delete` im Spiegel wäre die Löschung beim nächsten Lauf auch im Backup gelandet, deshalb braucht man mehrere Generationen.

### Aufgabe 4: Notfallliste

Lege die Datei `notfall.md` an und beantworte für dein Übungssystem:

1. Was muss gesichert werden (Pfade)?
2. RPO: Wie viel Datenverlust ist akzeptabel?
3. RTO: Wie schnell muss es wieder laufen?
4. Wo liegt das Backup, und wo die Kopie außer Haus?
5. Wer löst die Wiederherstellung aus, und wann wurde sie zuletzt geprüft?
6. Die ersten fünf Befehle bei einem Totalausfall.

## Hinweise

- Aufgabe 1 funktioniert nur als normaler Benutzer: Root darf eine Datei mit Rechten `000` trotzdem lesen und sieht den Fehler nicht.
- Nie `chmod -R 777` als Fehlerbehebung benutzen.
- `rsync` mit `--delete` immer erst mit `--dry-run` ausprobieren.
- Ein Backup, das nie zurückgespielt wurde, ist nur eine Annahme.

## Kontrollfragen

1. Was ist der Unterschied zwischen RPO und RTO?
2. Warum reicht ein `rsync`-Spiegel nicht als Versionssicherung?
3. Welche Schritte gehören zu einer Wiederherstellungsprobe?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Symptom `Permission denied`; `ls -l` zeigt `----------`; nach `chmod 644` lesbar.

**Aufgabe 2:** `diff -r` ohne Unterschied, drei Dateien im Backup.

**Aufgabe 3:** `d2.txt` ist nach `rsync` wieder da, Inhalt `Datensatz 2`.

**Aufgabe 4:** Keine feste Lösung; geprüft werden Vollständigkeit und eine konkrete Aussage zu RPO und RTO.

**Kontrollfragen:** (1) RPO = tragbarer Datenverlust (Zeit), RTO = tragbare Wiederherstellungsdauer. (2) Der Spiegel überträgt auch Löschungen und Beschädigungen. (3) Zurückspielen in eine Testumgebung, Inhalt prüfen, Dauer messen, Ergebnis festhalten.

</details>

## Erweiterungen

- Baue die Sicherung mit `tar` und Datum im Namen und lösche Archive, die älter als sieben Tage sind (zuerst mit `find ... -print`).
- Sichere ein Verzeichnis mit `borg` oder `restic` (falls installiert) und vergleiche.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 12.
- Handbuchseiten (`man`) der verwendeten Werkzeuge auf dem Übungssystem.
