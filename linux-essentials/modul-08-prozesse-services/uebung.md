# Übung Modul 08: Prozesse, Services und Systembetrieb

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Prozesse anzeigen, beobachten und beenden.
- Jobs in der Shell steuern (Vorder- und Hintergrund).
- Services mit `systemctl` verwalten und Logs mit `journalctl` lesen.

## Voraussetzungen

Linux-System mit systemd (VM empfohlen; in Containern ohne systemd entfallen die Service-Teile). Skript Modul 08.

## Hintergrund

Jedes laufende Programm ist ein **Prozess** mit einer Nummer (PID). Man kann Prozesse ansehen, ihnen **Signale** schicken und sie in den Hintergrund legen. Dauerhafte Hintergrunddienste (Services) verwaltet unter den meisten Distributionen **systemd**: Es startet sie beim Boot, überwacht sie und sammelt ihre Logs im **Journal**. Regelmäßige Aufgaben übernehmen `cron` oder systemd-Timer.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **PID** | Prozessnummer |
| **Signal** | Nachricht an einen Prozess, zum Beispiel SIGTERM |
| **Unit** | Konfigurationsobjekt von systemd |
| **Journal** | zentrales Log von systemd |

## Material

Der harmlose Befehl `sleep` als Testprozess.

## Aufgabe

### Aufgabe 1: Prozesse ansehen

Finde den Prozess der eigenen Shell, seinen Elternprozess und die Prozesse mit dem meisten Speicher.

### Aufgabe 2: Steuern

Starte einen Prozess im Hintergrund, bringe ihn in den Vordergrund und beende ihn mit einem Signal.

### Aufgabe 3: Service und Journal

Prüfe den Status eines Dienstes und lies die letzten Logzeilen.

### Aufgabe 4: Geplante Aufgabe

Lege einen Cron-Eintrag für den eigenen Benutzer an und entferne ihn wieder.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Bash) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut und Zahlen können auf deinem System abweichen. Aufgabe 1 und 2 liefen (Exit-Code 143 beobachtet). Nicht ausgeführt: Aufgabe 3 (systemd gibt es im Container nicht) und Aufgabe 4 (Cron).*

### Aufgabe 1: Prozesse ansehen

```bash
echo "Shell-PID: $$"
ps -o pid,ppid,comm -p $$
ps aux --sort=-%mem | head -5
pgrep -a bash | head -3
```
Erwartet: Die Shell hat die PID aus der ersten Zeile; `ppid` zeigt ihren Elternprozess (Terminal oder `sshd`).

### Aufgabe 2: Steuern

```bash
sleep 300 &
jobs
kill %1
sleep 2
jobs
sleep 300 &
pid=$!
kill -TERM "$pid"
wait "$pid" 2>/dev/null; echo "Exit: $?"
```
Erwartet: `jobs` zeigt `sleep 300` als laufend, nach `kill` als beendet. Der Exit-Code nach SIGTERM ist 143 (128 + 15).

### Aufgabe 3: Service und Journal

```bash
systemctl status ssh --no-pager 2>/dev/null || systemctl status sshd --no-pager
systemctl is-enabled ssh 2>/dev/null
journalctl -u ssh -n 10 --no-pager 2>/dev/null
journalctl -p err -b --no-pager | tail -5
```
Je nach Distribution heißt der Dienst `ssh` oder `sshd`. Ohne systemd (Container) bleibt die Ausgabe leer oder meldet einen Fehler; halte das fest.

### Aufgabe 4: Geplante Aufgabe

```bash
( crontab -l 2>/dev/null; echo '*/5 * * * * date >> $HOME/cron-test.log' ) | crontab -
crontab -l
crontab -l | grep -v 'cron-test.log' | crontab -
crontab -l
```
Der Eintrag läuft alle fünf Minuten. Ohne Cron-Dienst passiert nichts, der Eintrag wird trotzdem gespeichert. Wichtig ist, dass du ihn am Ende wieder entfernst.

## Hinweise

- `kill -9` ist das letzte Mittel; zuerst `kill` (SIGTERM) versuchen, damit das Programm aufräumen kann.
- Dienste nicht ohne Not auf einem produktiven System stoppen; in der VM üben.
- `crontab -` ersetzt die ganze Tabelle. Das Muster oben hängt an und nimmt gezielt wieder weg.

## Kontrollfragen

1. Warum hat ein nach SIGTERM beendeter Prozess den Exit-Code 143?
2. Was ist der Unterschied zwischen `systemctl stop` und `systemctl disable`?
3. Wie liest du nur die Fehlermeldungen des aktuellen Starts?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 2:** Siehe Erwartung; Exit-Code 143 (128 + Signalnummer 15).

**Aufgabe 3:** Typische Befunde: `active (running)` und `enabled`; Logzeilen mit Startmeldungen von `sshd`.

**Aufgabe 4:** `crontab -l` zeigt den Eintrag, danach wieder den Stand von vorher.

**Kontrollfragen:** (1) 128 plus die Signalnummer 15. (2) `stop` beendet den Dienst jetzt, `disable` verhindert den Start beim Boot. (3) `journalctl -b -p err`.

</details>

## Erweiterungen

- Erzeuge mit `systemd-run --user --on-active=1m date` eine einmalige Aufgabe und lies die Ausgabe im Journal.
- Beobachte mit `top` oder `htop` einen Prozess unter Last.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 08.
- Handbuchseiten (`man`) der verwendeten Werkzeuge auf dem Übungssystem.
