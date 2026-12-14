# Übung Modul 11: Shell-Scripting und Automation Grundlagen

| | |
|---|---|
| **Geschätzte Zeit** | 4 bis 5 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Ein Bash-Skript mit Shebang, Variablen, Parametern und Bedingungen schreiben.
- Schleifen und Funktionen verwenden.
- Exit Codes im Skript setzen und auswerten.

## Voraussetzungen

Bash und ein Texteditor. Skript Modul 11.

## Hintergrund

Ein Shell-Skript ist eine Textdatei mit Befehlen, die wie ein Programm läuft. Es erspart wiederkehrende Handarbeit und macht Abläufe nachvollziehbar. Gute Skripte prüfen ihre Eingaben, melden Fehler über Exit Codes und arbeiten mit Anführungszeichen um Variablen, damit Leerzeichen keinen Schaden anrichten.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Shebang** | erste Zeile `#!/bin/bash` legt den Interpreter fest |
| **Parameter** | Argumente `$1`, `$2`, `$#`, `$@` |
| **Exit Code** | Rückgabewert über `exit` und `$?` |
| **Funktion** | benannter Codeblock |

## Material

Übungsordner `~/uebung11`.

## Aufgabe

### Aufgabe 1: Erstes Skript

Schreibe ein Skript, das einen Namen als Parameter nimmt und begrüßt; ohne Parameter soll es einen Fehler melden.

### Aufgabe 2: Bedingung und Schleife

Prüfe für eine Liste von Dateien, ob sie existieren.

### Aufgabe 3: Funktion und Exit Code

Baue eine Funktion, die Dateigrößen ausgibt, und gib dem Skript sinnvolle Exit Codes.

### Aufgabe 4: Mini-Automation

Sichere ein Verzeichnis in ein Archiv mit Datum im Namen.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Bash) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut und Zahlen können auf deinem System abweichen. Alle Skripte liefen mit den beschriebenen Exit-Codes.*

### Aufgabe 1: Erstes Skript

```bash
mkdir -p ~/uebung11 && cd ~/uebung11
cat > gruss.sh <<'EOF'
#!/bin/bash
if [ $# -lt 1 ]; then
  echo "Aufruf: $0 NAME" >&2
  exit 2
fi
echo "Hallo, $1!"
EOF
chmod +x gruss.sh
./gruss.sh; echo "Exit: $?"
./gruss.sh Anna; echo "Exit: $?"
```
Erwartet: Ohne Parameter die Meldung auf stderr und Exit 2, mit Parameter `Hallo, Anna!` und Exit 0.

### Aufgabe 2: Bedingung und Schleife

```bash
cd ~/uebung11
cat > pruefe.sh <<'EOF'
#!/bin/bash
fehlt=0
for datei in "$@"; do
  if [ -e "$datei" ]; then
    echo "vorhanden: $datei"
  else
    echo "fehlt:     $datei"
    fehlt=$((fehlt + 1))
  fi
done
exit "$fehlt"
EOF
chmod +x pruefe.sh
touch a.txt "b c.txt"
./pruefe.sh a.txt "b c.txt" nicht.txt; echo "Exit: $?"
```
Erwartet: zwei Zeilen `vorhanden`, eine `fehlt`, Exit 1. Die Anführungszeichen um `"$@"` und `"$datei"` halten `b c.txt` zusammen.

### Aufgabe 3: Funktion und Exit Code

```bash
cd ~/uebung11
cat > groessen.sh <<'EOF'
#!/bin/bash
set -u
zeige() {
  local datei="$1"
  if [ ! -f "$datei" ]; then
    echo "keine Datei: $datei" >&2
    return 1
  fi
  printf '%s\t%s Bytes\n' "$datei" "$(stat -c %s "$datei")"
}
status=0
for d in "$@"; do
  zeige "$d" || status=1
done
exit "$status"
EOF
chmod +x groessen.sh
echo "abc" > klein.txt
./groessen.sh klein.txt gibtsnicht; echo "Exit: $?"
```
Erwartet: `klein.txt   4 Bytes` und die Fehlermeldung für die zweite Datei, Exit 1.

### Aufgabe 4: Mini-Automation

```bash
cd ~/uebung11
mkdir -p quelle sicherung
echo "Daten" > quelle/info.txt
cat > sichern.sh <<'EOF'
#!/bin/bash
set -eu
quelle="${1:?Aufruf: sichern.sh QUELLE ZIEL}"
ziel="${2:?Aufruf: sichern.sh QUELLE ZIEL}"
name="$ziel/$(basename "$quelle")-$(date +%Y%m%d-%H%M%S).tar.gz"
tar -czf "$name" -C "$(dirname "$quelle")" "$(basename "$quelle")"
echo "Archiv: $name"
EOF
chmod +x sichern.sh
./sichern.sh quelle sicherung
tar -tzf sicherung/quelle-*.tar.gz
./sichern.sh; echo "Exit: $?"
```
Erwartet: ein Archiv mit Datum im Namen; ohne Parameter bricht das Skript mit der Aufrufmeldung ab (Exit ungleich 0).

## Hinweise

- Variablen immer in doppelte Anführungszeichen setzen: `"$var"`.
- `set -eu` bricht bei Fehlern und nicht gesetzten Variablen ab; es ist eine Hilfe, kein Ersatz für Prüfungen.
- Mit `shellcheck skript.sh` (falls installiert) findest du typische Fehler.

## Kontrollfragen

1. Wofür steht `$#`, wofür `$@`?
2. Was bewirkt `${1:?Meldung}`?
3. Warum gibt eine Funktion mit `return` und nicht mit `exit` einen Wert zurück?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Exit 2 ohne Parameter (Aufrufmeldung auf stderr), Exit 0 mit Parameter.

**Aufgabe 2:** Zwei vorhanden, eine fehlt, Exit 1 (Zahl der fehlenden Dateien).

**Aufgabe 3:** Ausgabe `klein.txt` mit 4 Bytes (drei Zeichen plus Zeilenumbruch), Meldung zu `gibtsnicht`, Exit 1.

**Aufgabe 4:** Archiv `quelle-JJJJMMTT-HHMMSS.tar.gz` mit `quelle/info.txt`; der Aufruf ohne Parameter scheitert.

**Kontrollfragen:** (1) `$#` ist die Anzahl der Argumente, `$@` alle Argumente einzeln. (2) Bricht mit der Meldung ab, wenn der Parameter fehlt oder leer ist. (3) `exit` beendet das ganze Skript, `return` nur die Funktion.

</details>

## Erweiterungen

- Lies mit `getopts` Optionen wie `-v` ein.
- Rufe `sichern.sh` per Cron auf (nicht produktiv) und prüfe das Ergebnis.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 11.
- Handbuchseiten (`man`) der verwendeten Werkzeuge auf dem Übungssystem.
