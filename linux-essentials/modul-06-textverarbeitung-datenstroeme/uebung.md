# Übung Modul 06: Textverarbeitung und Datenströme

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Standard-Streams umleiten und Pipes bauen.
- Mit `grep`, `sort`, `uniq`, `cut`, `awk` und `sed` Text filtern und umformen.
- Einfache reguläre Ausdrücke lesen und schreiben.

## Voraussetzungen

Linux-Terminal. Skript Modul 06.

## Hintergrund

Jedes Programm hat drei Datenströme: Standardeingabe (0), Standardausgabe (1) und Standardfehler (2). Mit Umleitungen lenkt man sie in Dateien, mit **Pipes** verbindet man die Ausgabe des einen mit der Eingabe des nächsten Programms. So entstehen aus kleinen Werkzeugen Auswertungen. Reguläre Ausdrücke beschreiben Textmuster.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **stdout / stderr** | Ausgabe bzw. Fehlerausgabe |
| **Pipe** | `|` verbindet Ausgabe mit Eingabe |
| **Regex** | Muster zur Textsuche |
| **Filter** | Programm, das Text liest und verändert |

## Material

Eine Beispiel-Logdatei, die du in Schritt 1 selbst erzeugst (erfundene Daten).

## Aufgabe

### Aufgabe 1: Testdaten und Umleitung

Erzeuge eine Datei mit Logzeilen und leite Ausgabe und Fehler getrennt um.

### Aufgabe 2: Filter und Pipes

Zähle, wie oft jede Meldungsart vorkommt.

### Aufgabe 3: Spalten und Muster

Ziehe aus den Zeilen die IP-Adressen heraus und finde die häufigste.

### Aufgabe 4: Ersetzen und Vergleichen

Ersetze Text mit `sed` und vergleiche zwei Dateien mit `diff`.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Bash) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut und Zahlen können auf deinem System abweichen. Alle Befehle liefen wie beschrieben.*

### Aufgabe 1: Testdaten und Umleitung

```bash
mkdir -p ~/uebung06 && cd ~/uebung06
cat > zugriff.log <<'EOF'
10.0.0.5 GET /index.html 200
10.0.0.7 GET /login 200
10.0.0.5 POST /login 401
10.0.0.9 GET /admin 403
10.0.0.5 POST /login 401
10.0.0.7 GET /index.html 200
EOF
ls zugriff.log fehlt.log > ok.txt 2> fehler.txt
cat ok.txt
cat fehler.txt
ls zugriff.log fehlt.log > beides.txt 2>&1
```
Erwartet: `ok.txt` enthält `zugriff.log`, `fehler.txt` die Fehlermeldung zu `fehlt.log`.

### Aufgabe 2: Filter und Pipes

```bash
cd ~/uebung06
awk '{print $4}' zugriff.log | sort | uniq -c | sort -rn
grep -c ' 401$' zugriff.log
grep -v ' 200$' zugriff.log | wc -l
```
Erwartet: `200` kommt 3-mal vor, `401` 2-mal, `403` 1-mal; 2 Zeilen mit 401; 3 Zeilen sind nicht 200.

### Aufgabe 3: Spalten und Muster

```bash
cd ~/uebung06
cut -d' ' -f1 zugriff.log | sort | uniq -c | sort -rn | head -1
grep -Eo '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+' zugriff.log | sort -u
grep -E 'POST|admin' zugriff.log
```
Erwartet: `10.0.0.5` ist die häufigste Adresse (3 Zeilen), `sort -u` listet drei verschiedene Adressen.

### Aufgabe 4: Ersetzen und Vergleichen

```bash
cd ~/uebung06
sed 's/10\.0\.0\./192.168.1./' zugriff.log > neu.log
head -2 neu.log
diff zugriff.log neu.log | head -4
sed -n '2,3p' zugriff.log
```
Erwartet: In `neu.log` beginnen die Zeilen mit `192.168.1.`. `diff` zeigt die geänderten Zeilen mit `<` und `>`.

## Hinweise

- `>` überschreibt, `>>` hängt an. Prüfe vor `>` den Zieldateinamen.
- `sed -i` ändert die Datei selbst; zum Üben die Ausgabe in eine neue Datei leiten.
- `sort | uniq`: `uniq` erkennt nur direkt aufeinanderfolgende Zeilen, daher vorher sortieren.

## Kontrollfragen

1. Was bewirkt `2>&1`?
2. Warum steht vor `uniq -c` fast immer `sort`?
3. Was ist der Unterschied zwischen `grep -E` und `grep`?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 2:** `awk` gibt Spalte 4 aus; die Zählung ergibt 3×200, 2×401, 1×403. `grep -c ' 401$'` liefert 2, `grep -v ' 200$' | wc -l` liefert 3.

**Aufgabe 3:** Häufigste Adresse `10.0.0.5` (3). Drei verschiedene Adressen: `10.0.0.5`, `10.0.0.7`, `10.0.0.9`. `grep -E 'POST|admin'` liefert drei Zeilen (zwei POST, eine admin).

**Kontrollfragen:** (1) Die Fehlerausgabe wird zur Standardausgabe umgeleitet. (2) Weil `uniq` nur benachbarte gleiche Zeilen zusammenfasst. (3) `-E` aktiviert erweiterte reguläre Ausdrücke (`|`, `+`, `?` ohne Backslash).

</details>

## Erweiterungen

- Gib mit `awk` die Summe aller Zeilen mit Status 200 aus.
- Verwende `tee`, um eine Ausgabe zugleich anzuzeigen und zu speichern.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 06.
- Handbuchseiten (`man`) der verwendeten Werkzeuge auf dem Übungssystem.
