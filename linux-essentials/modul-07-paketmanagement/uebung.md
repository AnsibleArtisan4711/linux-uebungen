# Übung Modul 07: Softwareverwaltung und Paketmanagement

| | |
|---|---|
| **Geschätzte Zeit** | 2 bis 3 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Pakete suchen, installieren, aktualisieren und entfernen (apt oder dnf).
- Repositories und Paketquellen einordnen.
- Ein Paket auf seine Dateien und Abhängigkeiten untersuchen.

## Voraussetzungen

Ein Debian-/Ubuntu-System (oder Fedora/RHEL) mit `sudo` und Netzzugang zu den Paketquellen. Skript Modul 07.

## Hintergrund

Eine Paketverwaltung installiert Software samt Abhängigkeiten aus **Repositories** und führt Buch darüber, welche Datei zu welchem Paket gehört. Dadurch lassen sich Programme sauber aktualisieren und wieder entfernen. Pakete sind signiert, damit manipulierte Quellen auffallen. Auf Debian-Systemen sind `apt` und `dpkg` zuständig, auf Fedora und RHEL `dnf` und `rpm`.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Repository** | Server mit Paketen und Index |
| **Abhängigkeit** | anderes Paket, das benötigt wird |
| **Paketindex** | lokale Liste der verfügbaren Pakete |
| **Signatur** | Echtheitsnachweis der Pakete |

## Material

Ein kleines Testpaket (hier `tree`), das du später wieder entfernst.

## Aufgabe

### Aufgabe 1: Index und Suche

Aktualisiere den Paketindex und suche ein Paket.

### Aufgabe 2: Installieren und Untersuchen

Installiere `tree`, liste seine Dateien und finde heraus, zu welchem Paket `/usr/bin/tree` gehört.

### Aufgabe 3: Updates lesen

Zeige, welche Updates anstehen, ohne sie einzuspielen.

### Aufgabe 4: Entfernen

Entferne das Paket wieder und prüfe, dass nichts zurückbleibt.

## Schritt für Schritt

*Erstellt am 14.12.2026. Nicht ausgeführt. Die Befehle sind Standard-Aufrufe von `apt`/`dpkg`/`dnf`/`rpm`; Ausgaben und Paketnamen sind nicht beobachtet. Apt-Teil: Ubuntu/Debian, dnf-Teil: Fedora/RHEL.*

### Aufgabe 1: Index und Suche

Debian/Ubuntu:

```bash
sudo apt update
apt search '^tree$' 2>/dev/null
apt policy tree
```
Fedora/RHEL: `sudo dnf makecache`, `dnf search tree`, `dnf info tree`. Notiere, aus welchem Repository das Paket kommt.

### Aufgabe 2: Installieren und Untersuchen

```bash
sudo apt install -y tree
dpkg -L tree
dpkg -S /usr/bin/tree
tree --version
```
Fedora/RHEL: `sudo dnf install -y tree`, `rpm -ql tree`, `rpm -qf /usr/bin/tree`. Erwartet: `dpkg -S` nennt `tree` als Paket.

### Aufgabe 3: Updates lesen

```bash
apt list --upgradable 2>/dev/null | head
apt-get -s upgrade | tail -3
```
Das `-s` simuliert nur. Fedora/RHEL: `dnf check-update`. Notiere, wie viele Pakete anstehen.

### Aufgabe 4: Entfernen

```bash
sudo apt remove -y tree
command -v tree || echo "tree entfernt"
dpkg -l tree | tail -1
sudo apt autoremove --dry-run | head
```
Erwartet: `tree entfernt`. Die `dpkg`-Zeile zeigt den Status `rc` (Konfiguration blieb) oder das Paket fehlt. `autoremove --dry-run` listet nur, was entfernt würde.

## Hinweise

- Nie ein Paket mit `dpkg -i` oder `rpm -i` ohne Abhängigkeitsauflösung auf einem produktiven System einspielen.
- `apt` hat ein stabiles Skript-Interface nur über `apt-get`; `apt` selbst warnt in Skripten.
- Fremde Repositories nur mit geprüftem Schlüssel hinzufügen.

## Kontrollfragen

1. Was ist der Unterschied zwischen `apt remove` und `apt purge`?
2. Wozu dient `apt update`, wenn es nichts installiert?
3. Warum signieren Repositories ihre Pakete?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 2:** `dpkg -L` listet die Dateien, darunter `/usr/bin/tree`; `dpkg -S` ordnet die Datei dem Paket `tree` zu.

**Aufgabe 4:** Nach `remove` fehlt der Befehl; Konfigurationsdateien bleiben, `purge` entfernt sie ebenfalls.

**Kontrollfragen:** (1) `remove` lässt Konfiguration stehen, `purge` löscht sie. (2) Es lädt die aktuelle Paketliste, ohne Software zu ändern. (3) Damit der Client prüfen kann, ob die Pakete unverändert vom erwarteten Herausgeber stammen.

</details>

## Erweiterungen

- Lies mit `apt-cache depends tree` bzw. `dnf repoquery --requires tree` die Abhängigkeiten.
- Baue aus einem Quellarchiv (`./configure`, `make`) ein kleines Programm in dein Home-Verzeichnis, ohne Root-Rechte.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 07.
- Handbuchseiten (`man`) der verwendeten Werkzeuge auf dem Übungssystem.
