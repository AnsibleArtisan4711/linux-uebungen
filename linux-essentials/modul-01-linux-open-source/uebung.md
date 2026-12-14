# Übung Modul 01: Linux und Open-Source-Grundlagen

| | |
|---|---|
| **Geschätzte Zeit** | 2 bis 3 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Kernel, Userspace und Distribution unterscheiden und am laufenden System nachweisen.
- Zwei Distributionen anhand von Paketformat, Release-Zyklus und Einsatz vergleichen.
- Die Lizenz eines installierten Pakets herausfinden und einordnen.

## Voraussetzungen

Ein Linux-System mit Terminal (virtuelle Maschine, WSL oder Container). Skript Modul 01.

## Hintergrund

Linux ist streng genommen nur der **Kernel**. Erst zusammen mit den Werkzeugen des Userspace (Shell, GNU-Tools, Bibliotheken) und einer Paketverwaltung entsteht eine **Distribution**. Offene Lizenzen erlauben Nutzung, Weitergabe und Änderung, knüpfen sie aber unterschiedlich an Bedingungen. Wer ein System betreut, muss wissen, woraus es besteht, wie lange es Updates bekommt und unter welchen Bedingungen die Software steht.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Kernel** | Kern des Systems, spricht mit der Hardware |
| **Userspace** | Programme und Bibliotheken außerhalb des Kernels |
| **Distribution** | Zusammenstellung aus Kernel, Software und Paketverwaltung |
| **Lizenz** | Bedingungen für Nutzung und Weitergabe |

## Material

Ein Terminal. Keine Dateien nötig.

## Aufgabe

### Aufgabe 1: Das eigene System beschreiben

Stelle fest, welche Distribution und Version läuft, welche Kernelversion aktiv ist und welche Architektur das System hat.

### Aufgabe 2: Kernel und Userspace trennen

Weise nach, welche Programme zum Userspace gehören und welcher Dienst die Verbindung zum Kernel herstellt (Systemaufrufe).

### Aufgabe 3: Lizenz prüfen

Finde die Lizenz von `bash` und `coreutils` auf deinem System.

### Aufgabe 4: Vergleich

Fülle eine Tabelle zu zwei Distributionen deiner Wahl aus: Paketformat, Paketwerkzeug, Release-Modell, typischer Einsatz. Nutze die Dokumentation der Distributionen, nicht dein Gedächtnis.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Bash) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut und Zahlen können auf deinem System abweichen. Teilweise: `strace` ist je nach System nicht installiert; der Distributionsvergleich ist eine Rechercheaufgabe.*

### Aufgabe 1: Das eigene System beschreiben

```bash
cat /etc/os-release
uname -r
uname -m
```
Erwartet: `os-release` nennt `NAME` und `VERSION_ID`; `uname -r` die Kernelversion; `uname -m` die Architektur (zum Beispiel `x86_64`). Notiere alle drei Werte.

### Aufgabe 2: Kernel und Userspace trennen

```bash
command -v bash ls cp
ls -l /bin/bash
strace -c ls / 2>&1 | tail -5
```
`strace` ist oft nicht vorinstalliert. Fehlt es, überspringe diesen Befehl und lies stattdessen im Skript nach, was Systemaufrufe sind. Der Test soll nur zeigen, dass schon `ls` viele Aufrufe an den Kernel stellt.

### Aufgabe 3: Lizenz prüfen

Auf Debian und Ubuntu:

```bash
ls /usr/share/doc/bash/
less /usr/share/doc/bash/copyright
dpkg -s coreutils | head -5
```
Auf Fedora und RHEL: `rpm -q --qf '%{LICENSE}\n' bash coreutils`. Lies die Lizenzangabe und suche den Namen der Lizenz im Skript.

### Aufgabe 4: Vergleich

1. Rufe die Download- oder Dokumentationsseiten zweier Distributionen auf.
2. Trage je Distribution ein: Paketformat (`.deb` oder `.rpm`), Werkzeug (`apt` oder `dnf`), Release-Modell (feste Versionen oder rollierend) und Supportdauer.
3. Notiere neben jeden Wert die Quelle und das Abrufdatum. Versionen und Zeiträume ändern sich.

## Hinweise

- `/etc/os-release` ist der zuverlässige Ort für Distributionsangaben, nicht `/etc/issue`.
- Die Kernelversion sagt nichts über die Distributionsversion.
- Supportzeiträume nie aus dem Gedächtnis eintragen, sondern aus der aktuellen Herstellerseite.

## Kontrollfragen

1. Warum heißt das System „GNU/Linux“, wenn man es genau nimmt?
2. Was unterscheidet eine Distribution vom Kernel?
3. Nenne einen Unterschied zwischen einer permissiven und einer Copyleft-Lizenz.

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Die Werte sind systemabhängig. Das Ergebnis ist richtig, wenn alle drei Angaben notiert sind und `VERSION_ID` zur Distributionsseite passt.

**Aufgabe 2:** `bash`, `ls` und `cp` liegen als Dateien im Dateisystem (Userspace). Der Kernel ist keine Datei, die du startest; er läuft schon und wird über Systemaufrufe angesprochen.

**Aufgabe 3:** `bash` steht unter der GPL, `coreutils` ebenfalls (die genaue Version der GPL steht in der Datei).

**Aufgabe 4:** Es gibt keine eine richtige Tabelle; geprüft wird, dass jede Zelle eine Quelle mit Datum hat.

**Kontrollfragen:** (1) Weil der Kernel Linux heißt und die meisten Werkzeuge des Userspace aus dem GNU-Projekt stammen. (2) Eine Distribution bringt Kernel, Userspace, Paketverwaltung und Konfiguration zusammen. (3) Permissive Lizenzen erlauben Weitergabe auch ohne Offenlegung des Quelltextes, Copyleft verlangt, dass Weitergaben unter denselben Bedingungen bleiben.

</details>

## Erweiterungen

- Vergleiche `uname -a` auf einem Container und auf einer virtuellen Maschine und erkläre, was sich ändert.
- Lies die Lizenz eines Pakets, das nicht GPL ist.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 01.
- Handbuchseiten (`man`) der verwendeten Werkzeuge auf dem Übungssystem.
