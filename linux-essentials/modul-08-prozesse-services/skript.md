# Modul 08 - Prozesse, Services und Systembetrieb

> **Hinweis zu diesem Kapitel:** Das ist das Kapitel des Skripts „Linux Essentials – Lernmodule“, aus der LaTeX-Quelle in Markdown umgewandelt (Text und Listings unverändert, farbige Boxen als Zitatblöcke mit fettem Titel, Aufgaben und Lösungen als fortlaufend nummerierte Absätze). Laut Skript wurden die Beispiele, soweit es in einer Testumgebung möglich war, auf einem Ubuntu-24.04-System mit Bash ausprobiert; systemabhängige Ausgaben (Datum, Benutzernamen, Kernelversionen) sind Beispielausgaben. Für dieses Repository wurden die Listings **nicht erneut ausgeführt**. Befehle, die Daten löschen oder Systembereiche verändern, sind im Text gekennzeichnet; führen Sie sie nur in einer Übungsumgebung (zum Beispiel einer virtuellen Maschine) aus. Übersicht zum Modul: [README](README.md).

**Geplante Dauer:** 8 Stunden, **Priorität:** 2 (1 = höchste)

Ein laufendes Linux-System ist zu jedem Zeitpunkt eine Ansammlung von Prozessen: der Kernel startet einen ersten Prozess, dieser startet Dienste, die Dienste starten weitere Prozesse, und jede Benutzersitzung bringt neue hervor. Wer ein System betreibt, muss diese Prozesse sehen, steuern, beobachten und ihr Verhalten über die Zeit verstehen. Dieses Modul behandelt deshalb das Anzeigen und Beenden von Prozessen, die Jobsteuerung in der Shell, den Umgang mit Diensten über `systemd`, die Auswertung von Protokollen mit `journalctl`, die Beobachtung der Ressourcen und das zeitgesteuerte Ausführen von Aufgaben mit `cron`.

## Lerneinheiten dieses Moduls

| **Nr.** | **Lerneinheit**                            | **Dauer (h)** | **Prio** |
|--------:|:-------------------------------------------|--------------:|---------:|
|     8.1 | Prozesse anzeigen                          |           1,0 |        2 |
|     8.2 | Prozesse steuern                           |           1,0 |        2 |
|     8.3 | Jobs in der Shell                          |           1,0 |        2 |
|     8.4 | Services mit systemd                       |           1,0 |        2 |
|     8.5 | Autostart verstehen                        |           1,0 |        2 |
|     8.6 | Logs mit journalctl                        |           1,0 |        2 |
|     8.7 | Ressourcen beobachten                      |           1,0 |        2 |
|     8.8 | Geplante Tasks                             |           1,0 |        2 |
|         | **Summe der Lerneinheiten**                |       **8,0** |          |
|         | **Dauer laut Blatt „Lehrplan in Modulen“** |       **8,0** |          |

**Zur Testgrundlage:** Die Befehle für Prozesse, Signale, Jobs, `free`, `vmstat` und `crontab` wurden auf einem Ubuntu-24.04-System ausgeführt. Die Testumgebung lief nicht unter `systemd` als Init-Prozess, deshalb konnten `systemctl`-Befehle und das Journal dort *nicht* ausprobiert werden. Alle Ausgaben dazu sind als „Beispielausgabe“ gekennzeichnet und aus der dokumentierten Funktionsweise abgeleitet. Üben Sie sie in einer eigenen virtuellen Maschine.

## 8.1 Prozesse anzeigen

Ein *Programm* ist eine Datei auf dem Datenträger; ein *Prozess* ist ein Programm, das gerade ausgeführt wird, samt seinem Speicher, seinen geöffneten Dateien und seinem Zustand. Jeder Prozess hat eine *Prozess-ID* (*PID*), eine eindeutige Nummer, mit der man ihn anspricht. Außerdem hat er eine *Eltern-Prozess-ID* (*PPID*): Prozesse entstehen immer durch Abspaltung eines bestehenden Prozesses, sodass ein Baum entsteht, dessen Wurzel der Init-Prozess mit der PID 1 ist (heute meist `systemd`, Abschnitt 2.3). Ein Prozess gehört außerdem einem Benutzer, dessen Rechte er hat (Abschnitt 5.1).

Das Standardwerkzeug zur Anzeige ist `ps` (*process status*), das eine Momentaufnahme liefert. Zwei Schreibweisen sind verbreitet: `ps aux` (BSD-Stil, alle Prozesse mit Benutzer, CPU- und Speicheranteil) und `ps -ef` (Unix-Stil, mit PPID). Flexibler ist `ps -eo` mit einer selbst gewählten Spaltenliste und `--sort` zur Sortierung. Für eine *laufende* Anzeige gibt es `top`, das die Prozesse nach CPU-Last geordnet jede paar Sekunden neu darstellt, und `htop`, eine komfortablere Variante mit Farben, Baumansicht, Mausbedienung und direktem Beenden (muss meist nachinstalliert werden). Die Kopfzeilen von `top` nennen Laufzeit, Benutzerzahl, die *Lastdurchschnitte* und die Speicherbelegung.

```bash
$ ps -eo pid,ppid,stat,%cpu,%mem,etime,comm --sort=-%mem | head -4
  PID  PPID STAT %CPU %MEM     ELAPSED COMMAND
   72     1 Ssl   2.6  4.4       43:00 claude
  168    92 Sl    0.0  0.5       42:21 environment-man
   80     1 Sl    0.0  0.4       42:22 rclone-filestor
$ ps -o pid,stat,comm -p $$              # den eigenen Shell-Prozess
$ ps -ef --forest | head                 # Baumansicht mit Eltern und Kindern
$ pgrep -a sshd                          # Prozesse nach Namen suchen
$ top -b -n 1 | head -12                 # einmalige, skriptfaehige Ausgabe
```

Der erste Befehl wählt mit `-e` alle Prozesse und mit `-o` die Spalten aus: PID, PPID, Zustand, CPU-Anteil, Speicheranteil, Laufzeit seit dem Start und Befehlsname. `--sort=-%mem` ordnet absteigend nach Speicheranteil; das Minuszeichen kehrt die Reihenfolge um. Die Ausgabe stammt von einem echten Test, Ihre Werte und Prozesse sehen anders aus. `pgrep` sucht Prozesse nach Namen und liefert PIDs; mit `-a` zeigt es zusätzlich die Befehlszeile. `top -b -n 1` gibt eine einzelne Ausgabe im Stapelmodus aus, die man in Skripten oder Protokollen verwenden kann.

Die Spalte `STAT` (Zustand) verdient besondere Aufmerksamkeit. Der erste Buchstabe bezeichnet den Grundzustand: `R` läuft oder ist rechenbereit, `S` schläft und wartet auf ein Ereignis (der Normalfall), `D` wartet ununterbrechbar, meist auf Ein-/Ausgabe (viele Prozesse in diesem Zustand deuten auf Probleme mit Datenträgern oder Netzlaufwerken), `T` ist angehalten (gestoppt), `Z` ist ein *Zombie*. Ein Zombie ist ein bereits beendeter Prozess, dessen Eltern-Prozess das Ende noch nicht zur Kenntnis genommen hat; er belegt keinen Speicher mehr, nur einen Eintrag in der Prozesstabelle, und lässt sich nicht „abschießen“. Man behebt ihn, indem man den Elternprozess korrigiert oder beendet. Weitere Zeichen hinter dem ersten Buchstaben geben Details an, etwa `s` für Sitzungsführer, `l` für mehrere Threads oder `+` für Vordergrund.

Die Spalten `%CPU` und `%MEM` sind Anteile an der gesamten Rechenzeit beziehungsweise am Arbeitsspeicher; bei Mehrkernprozessoren kann `%CPU` über 100 liegen. Wichtiger als einzelne Spitzen ist die Frage, was *dauerhaft* Last erzeugt. Wo die Auslastung liegt, erkennt man in `top` an den Zeilen `%Cpu(s)` und der Verteilung auf `us` (Benutzerprogramme), `sy` (Kernel), `wa` (Warten auf Ein-/Ausgabe) und `id` (Leerlauf). Zahlen zu Speicher und Last bespricht Abschnitt 8.7.

Die Prozesse selbst und ihre Eigenschaften finden sich als Dateien im virtuellen Verzeichnis `/proc` (Abschnitt 4.1): Unter `/proc/PID/` liegen Befehlszeile, Umgebung, geöffnete Dateien und Status. Werkzeuge wie `ps` lesen genau diese Daten. Das erklärt auch, warum `/proc/loadavg` die Lastwerte enthält, die `uptime` anzeigt.

### Typische Fehler und Stolperfallen.

Falsch: `ps aux | grep nginx` und dann die Trefferzeile des `grep` selbst für einen Dienstprozess zu halten. Besser: `pgrep -a nginx` oder `ps -C nginx`. Falsch: die Anzeige `%CPU` von `ps` als aktuelle Last zu deuten; `ps` bildet den Durchschnitt über die gesamte Laufzeit, `top` die aktuelle Auslastung. Falsch: einen Zombie mit `kill -9` zu bekämpfen; er ist schon tot. Falsch: abgeschnittene Befehlsnamen zu übersehen (`comm` zeigt höchstens 15 Zeichen); für die volle Befehlszeile verwendet man `args` oder `ps -ef`.

### Praxisbezug.

Bei einer Störung beginnt man oft mit „Wer verbraucht Rechenzeit oder Speicher?“. Ein `top` oder `ps --sort` liefert die Antwort in Sekunden und führt zur Frage, ob der Prozess legitim, fehlerhaft oder bösartig ist. Auffällige, unbekannte Prozesse mit hoher CPU-Last sind ein typisches Anzeichen für unerwünschte Software (Abschnitt 10.6).

> **Merke**
>
> PID = Prozessnummer, PPID = Elternprozess, PID 1 = Init. Zustände: R läuft, S schläft, D wartet auf Ein-/Ausgabe, T gestoppt, Z Zombie. `ps` ist eine Momentaufnahme, `top`/`htop` zeigen laufend.

## 8.2 Prozesse steuern

Prozesse kommunizieren mit dem Kernel und untereinander über *Signale*: kurze Nachrichten, die einem Prozess ein Ereignis melden. Jedes Signal hat eine Nummer und einen Namen. Beim Empfang führt der Prozess eine vorgesehene Standardaktion aus (meist: beenden) oder eine eigene Behandlungsroutine, die das Programm festgelegt hat. Eine Liste liefert `kill -l`. Für den Alltag genügen wenige Signale. `SIGTERM` (15) bittet einen Prozess höflich, sich zu beenden; er kann aufräumen, Dateien schließen und Verbindungen sauber trennen. `SIGINT` (2) entsteht, wenn man im Terminal `Strg+C` drückt. `SIGHUP` (1) bedeutet ursprünglich „Terminal aufgelegt“; viele Dienste lesen darauf ihre Konfiguration neu ein. `SIGKILL` (9) beendet einen Prozess *sofort* und unabdingbar; der Prozess kann es weder abfangen noch ignorieren und hat keine Chance aufzuräumen. `SIGSTOP` (19) hält einen Prozess an, `SIGCONT` (18) setzt ihn fort.

Der Befehl `kill` sendet ein Signal an einen Prozess, den man mit seiner PID nennt; trotz des Namens beendet er nur, wenn das Signal das vorsieht. Ohne Angabe sendet er `SIGTERM`. `pkill` wählt Prozesse über den Namen aus, `killall` tut Ähnliches. Das Vorgehen bei einem hängenden Prozess folgt einer festen Eskalation: erst `SIGTERM`, einige Sekunden warten, prüfen, ob er beendet ist, und nur wenn er nicht reagiert, `SIGKILL`. Der Grundsatz „erst höflich, dann hart“ schützt vor Datenverlust: Ein Prozess, der mit `SIGKILL` beendet wird, kann Zwischenspeicher nicht mehr schreiben, Sperrdateien nicht löschen und Kindprozesse nicht beenden.

```bash
$ sleep 300 &                          # Testprozess im Hintergrund
[1] 2544
$ kill -STOP 2544                      # anhalten
$ ps -o stat= -p 2544
T
$ kill -CONT 2544                      # fortsetzen
$ ps -o stat= -p 2544
S
$ kill 2544                            # SIGTERM (Standard)
$ wait 2544; echo $?
143
$ sleep 200 & kill -9 $!               # sofort beenden
$ wait $!; echo $?
137
$ pgrep -a sleep                       # Prozesse nach Namen
$ pkill sleep                          # alle Prozesse mit diesem Namen beenden
```

Der Ablauf zeigt die Zustände: Nach `SIGSTOP` steht in der Spalte `T` (angehalten), nach `SIGCONT` wieder `S`. Aufschlussreich sind die Rückgabewerte: Wird ein Prozess durch ein Signal beendet, meldet die Shell als Exit Code `128 + Signalnummer`, hier 143 für `SIGTERM` (128 + 15) und 137 für `SIGKILL` (128 + 9); so erkennt man in Skripten und Protokollen, dass ein Signal die Ursache war. `$!` ist die PID des zuletzt im Hintergrund gestarteten Prozesses.

Ein Programm kann Signale abfangen, wie das nächste Beispiel zeigt. Es richtet mit `trap` eine Behandlung für `SIGTERM` ein, die eine Meldung ausgibt und sich sauber beendet. Genau so verhalten sich Dienste, die beim Beenden erst Daten sichern.

```bash
#!/bin/bash
# aufraeumen.sh - zeigt sauberes Beenden bei SIGTERM
tmp=$(mktemp)
aufraeumen() { echo "SIGTERM erhalten, raeume auf"; rm -f "$tmp"; exit 0; }
trap aufraeumen TERM INT
echo "Laeuft mit PID $$, Arbeitsdatei $tmp"
while true; do sleep 1; done
```

Das Skript legt eine temporäre Datei an und installiert mit `trap` die Funktion `aufraeumen` für die Signale `TERM` und `INT`. Die Endlosschleife hält es am Laufen. Sendet man `kill PID`, läuft die Funktion, löscht die Datei und beendet das Skript mit Exit Code 0; bei `kill -9` geschähe das *nicht*, die Datei bliebe liegen. (Auf dem Testsystem wurde die Signalbehandlung mit einem kurzen Skript gleicher Art geprüft: Es gab „SIGTERM erhalten“ aus und beendete mit 0.) Zu beachten ist, dass das Beenden eines Elternprozesses nicht automatisch seine Kinder beendet: Im Test blieb der von einem Skript gestartete `sleep`-Prozess nach dem Beenden des Skripts bestehen.

Mit der *Priorität* lässt sich die Zuteilung der Rechenzeit beeinflussen. Der *Nice-Wert* reicht von $-20$ (hohe Priorität) bis $19$ (niedrig). `nice -n 10 befehl` startet ein Programm mit geringerer Priorität, `renice` ändert sie für einen laufenden Prozess; negative Werte darf nur `root` setzen. Rechenintensive Hintergrundarbeiten wie Backups startet man daher gern mit `nice`, damit sie interaktive Dienste nicht verlangsamen.

### Typische Fehler und Stolperfallen.

Falsch: sofort `kill -9` zu verwenden. Das ist der letzte Ausweg, denn der Prozess kann nicht aufräumen. Falsch: `pkill` mit zu allgemeinem Muster, das unbeabsichtigt andere Prozesse trifft (`pkill python` beendet *alle* Python-Prozesse; vorher mit `pgrep -a` prüfen). Falsch: nicht berechtigte Prozesse anderer Benutzer beenden zu wollen: ohne `sudo` meldet `kill` „Operation not permitted“. Falsch: den Elternprozess nicht zu bedenken: Ein neu startender Überwacher startet den beendeten Prozess sofort wieder; man muss den Dienst über `systemctl` stoppen (Abschnitt 8.4).

### Praxisbezug.

Dienste reagieren auf Signale oft standardisiert: `SIGHUP` oder ein `reload` liest die Konfiguration neu ohne Unterbrechung. Skripte, die temporäre Dateien oder Sperren anlegen, sollten auf `SIGTERM` reagieren, sonst entstehen nach einem Abbruch Reste. Container-Plattformen senden beim Stoppen erst `SIGTERM` und nach einer Frist `SIGKILL`; deshalb ist saubere Signalbehandlung für Anwendungen wichtig.

## 8.3 Jobs in der Shell

Beim Arbeiten im Terminal blockiert ein laufender Befehl normalerweise die Eingabe, bis er fertig ist. Die Shell erlaubt, mehrere Aufgaben nebeneinander zu verwalten; diese Verwaltung heißt *Jobsteuerung* (job control). Ein *Job* ist ein von der Shell gestarteter Prozess oder eine Pipeline. Er läuft im *Vordergrund* (hat das Terminal, nimmt Eingaben an) oder im *Hintergrund* (läuft weiter, ohne die Eingabe zu blockieren).

Ein Hintergrundjob entsteht, indem man hinter den Befehl ein `&` setzt: `sleep 300 &`. Die Shell zeigt die Jobnummer in eckigen Klammern und die PID. Einen laufenden Vordergrundjob hält man mit `Strg+Z` an (er erhält `SIGTSTP` und ist danach *gestoppt*); `bg` setzt ihn im Hintergrund fort, `fg` holt ihn zurück in den Vordergrund. `jobs` listet die Jobs der aktuellen Shell mit ihrem Zustand. Mit `%1` spricht man Job 1 an, also `fg %1`, `bg %2`, `kill %1`. Mit `Strg+C` bricht man den Vordergrundjob ab.

```bash
$ sleep 300 &                  # Hintergrundjob starten
[1] 2544
$ sleep 400                    # Vordergrundjob; jetzt Strg+Z druecken
^Z
[2]+  Stopped                 sleep 400
$ jobs
[1]-  Running                 sleep 300 &
[2]+  Stopped                 sleep 400
$ bg %2                        # Job 2 im Hintergrund fortsetzen
$ fg %1                        # Job 1 zurueck in den Vordergrund (Strg+C beendet ihn)
$ kill %2                      # Job 2 beenden
```

Die Ausgabe von `jobs` unterscheidet Zustände: `Running` läuft, `Stopped` ist angehalten. Das Zeichen `+` markiert den aktuellen Job (Standardziel von `fg` und `bg`), das `-` den vorherigen. In einem nicht interaktiven Skript sind die Jobbefehle nur eingeschränkt nutzbar; im Terminal sind sie ein praktisches Werkzeug, wenn man etwa einen langen Kopiervorgang starten und nebenbei weiterarbeiten will.

Wichtig ist, was mit Hintergrundjobs beim Schließen des Terminals geschieht. Beendet man die Sitzung, sendet die Shell den Jobs normalerweise `SIGHUP`, und sie enden. Will man, dass ein Befehl überlebt, startet man ihn mit `nohup befehl &`; `nohup` ignoriert `SIGHUP` und schreibt Ausgaben in die Datei `nohup.out`. Besser geeignet für längere Arbeiten sind *Terminal-Multiplexer* wie `tmux` oder `screen`: Sie halten eine Sitzung auf dem Server aufrecht, in die man sich nach einem Verbindungsabbruch wieder einklinken kann. Dauerhaft laufende Programme gehören jedoch nicht in eine Terminalsitzung, sondern als Dienst unter `systemd` (Abschnitt 8.4). Der Hintergrundjob einer Shell ist keine Dauerlösung: Er stirbt bei Neustart und ist nicht überwacht.

Die Ausgabe eines Hintergrundjobs erscheint weiterhin im Terminal und stört die Eingabe. Deshalb leitet man sie meist um: `befehl > ausgabe.log 2>&1 &` (Abschnitt 6.2). Mit `wait` wartet ein Skript, bis Hintergrundjobs fertig sind, was für das parallele Abarbeiten nützlich ist: `befehl1 & befehl2 & wait` startet zwei Aufgaben gleichzeitig und fährt erst nach beiden fort.

### Typische Fehler und Stolperfallen.

Falsch: einen wichtigen Prozess mit `&` in einer SSH-Sitzung zu starten und das Terminal zu schließen; er endet. Richtig: `tmux` oder einen Dienst verwenden. Falsch: `Strg+Z` für „Beenden“ zu halten: Der Job ist nur angehalten und belegt weiterhin Speicher. Falsch: `jobs` auch in einer anderen Shell zu erwarten: Jobs gehören zu *einer* Shell-Sitzung; in einem zweiten Terminal sieht man sie nicht (dort hilft `ps`). Falsch: Hintergrundausgaben nicht umzuleiten.

### Praxisbezug.

Administratoren starten lange Vorgänge (Kopieren, Archivieren, Updates) in `tmux`, damit eine abgebrochene Verbindung sie nicht beendet. Kurze parallele Aufgaben in Skripten lösen sie mit `&` und `wait`.

## 8.4 Services mit systemd

Ein *Dienst* (englisch *service*, auch *Daemon*) ist ein Programm, das im Hintergrund läuft und Aufgaben für andere übernimmt: ein Webserver, ein SSH-Server, ein Datenbankserver. Moderne Linux-Distributionen verwalten Dienste mit `systemd`, dem Init-System, das als Prozess mit der PID 1 den Systemstart steuert (Abschnitt 2.3). Es startet Dienste in der richtigen Reihenfolge, überwacht sie, startet sie bei Absturz neu und sammelt ihre Ausgaben im Journal (Abschnitt 8.6). Gegenüber einem von Hand gestarteten Prozess ist ein Dienst damit *überwacht, protokolliert und beim Start automatisch verfügbar*.

Die Verwaltungseinheiten von `systemd` heißen *Units*; jede wird durch eine Konfigurationsdatei beschrieben, deren Endung die Art angibt. Für uns sind `.service` (ein Dienst), `.timer` (zeitgesteuerter Start, Abschnitt 8.8), `.socket` und `.target` (eine Gruppe von Units, etwa `multi-user.target` als normaler Betriebszustand) wichtig. Das zentrale Werkzeug heißt `systemctl`. Es steuert Dienste über den Namen der Unit, wobei die Endung `.service` weggelassen werden darf.

```bash
# Beispielausgabe (auf dem Testsystem nicht ausgefuehrt: kein systemd als Init)
$ systemctl status ssh
* ssh.service - OpenBSD Secure Shell server
     Loaded: loaded (/usr/lib/systemd/system/ssh.service; enabled; preset: enabled)
     Active: active (running) since Sat 2026-10-24 08:00:03 CEST; 5h 12min ago
   Main PID: 912 (sshd)
      Tasks: 1 (limit: 9427)
     Memory: 4.1M
     CGroup: /system.slice/ssh.service
             `-912 "sshd: /usr/sbin/sshd -D [listener] 0 of 10-100 startups"

Oct 24 08:00:03 server systemd[1]: Started ssh.service - OpenBSD Secure Shell server.
$ sudo systemctl restart ssh
$ systemctl is-active ssh ; systemctl is-enabled ssh
$ systemctl list-units --type=service --state=running
$ systemctl --failed
```

Die Ausgabe von `status` ist die wichtigste Informationsquelle und lässt sich Zeile für Zeile lesen. `Loaded` nennt, woher die Unit-Datei stammt, und ob der Dienst beim Systemstart aktiviert ist (`enabled`, Abschnitt 8.5). `Active` zeigt den Zustand: `active (running)` läuft, `inactive (dead)` ist gestoppt, `failed` ist fehlgeschlagen; dazu steht, seit wann. `Main PID` ist der Hauptprozess; `CGroup` zeigt den Prozessbaum des Dienstes. Darunter erscheinen die letzten Journaleinträge der Unit, oft mit dem Grund eines Fehlers. Die Befehle der Zeile darunter: `start` startet einen Dienst, `stop` beendet ihn, `restart` stoppt und startet ihn neu (kurze Unterbrechung), `reload` lässt ihn die Konfiguration neu einlesen, ohne die Verbindungen zu kappen (wenn der Dienst das unterstützt), `is-active` und `is-enabled` liefern kurze Antworten für Skripte, `list-units` zeigt laufende Dienste, `--failed` die fehlgeschlagenen. Mit `start`, `stop`, `restart` und `reload` sind Administratorrechte nötig; `status` darf jeder.

Wie sieht eine Unit-Datei aus? Das folgende Beispiel beschreibt einen eigenen kleinen Dienst, der ein Skript ausführt. Die Datei liegt unter `/etc/systemd/system/`, dem Ort für selbst angelegte Units; Dateien aus Paketen liegen unter `/usr/lib/systemd/system/` und werden nicht verändert.

```bash
# /etc/systemd/system/hallo.service  (Beispiel, nicht auf dem Testsystem ausgefuehrt)
[Unit]
Description=Beispiel-Dienst, der alle 10 Sekunden eine Zeile ins Journal schreibt
After=network.target

[Service]
Type=simple
ExecStart=/usr/local/bin/hallo.sh
Restart=on-failure
RestartSec=5
User=nobody

[Install]
WantedBy=multi-user.target
```

Die Datei hat drei Abschnitte. `[Unit]` enthält die Beschreibung und Beziehungen: `After=network.target` bedeutet, dass der Dienst nach dem Netzwerk gestartet wird. `[Service]` legt fest, *wie* der Dienst läuft: `Type=simple` heißt, der Prozess aus `ExecStart` *ist* der Dienst; `Restart=on-failure` startet ihn bei einem Fehler neu, nach `RestartSec` Sekunden; `User=nobody` lässt ihn mit einem unprivilegierten Benutzer laufen, was dem Prinzip der geringsten Rechte entspricht (Abschnitt 10.1). `[Install]` bestimmt, in welches Target die Unit beim `enable` eingehängt wird (Abschnitt 8.5). Nach dem Anlegen oder Ändern einer Unit muss man `sudo systemctl daemon-reload` ausführen, damit `systemd` die Dateien neu liest; danach startet `sudo systemctl start hallo`.

> **Merke**
>
> Für Linux Essentials genügt: Dienste mit `systemctl` steuern und den Zustand deuten. Die Startphasen und Targets beschreibt `bootup(7)` (Abschnitt 2.3). Die Unit-Datei oben ist eine Veranschaulichung und wurde auf dem Testsystem nicht ausgeführt; Optionen, Abhängigkeitstypen und Sandboxing gehen über den Prüfungsstoff hinaus.

### Typische Fehler und Stolperfallen.

Falsch: nach dem Ändern einer Unit-Datei `daemon-reload` zu vergessen; `systemd` arbeitet dann mit der alten Fassung und warnt. Falsch: nach einer Konfigurationsänderung nur `start` zu geben; ein bereits laufender Dienst liest sie dadurch nicht neu, nötig ist `restart` oder `reload`. Falsch: einen Dienst nur zu `stop`pen, aber das Wiederanlaufen durch Abhängigkeiten oder Sockets zu übersehen. Falsch: bei `failed` nur neu zu starten, statt die Ursache aus der Statusausgabe und dem Journal zu lesen. Falsch: Dienste als `root` laufen zu lassen, obwohl ein eigener Benutzer genügt.

### Praxisbezug.

Der Satz „Dienst läuft nicht“ führt in der Praxis immer zu derselben Kette: `systemctl status`, `journalctl -u` (Abschnitt 8.6), Konfiguration prüfen, `restart`. Eigene Anwendungen betreibt man als Unit, damit sie beim Start, bei Absturz und bei Updates geordnet behandelt werden.

> **Merke**
>
> `systemctl status/start/stop/restart/reload`. In `status` stehen Zustand (`Active`), Autostart (`enabled`) und die letzten Logzeilen. Unit-Dateien liegen unter `/etc/systemd/system/`; nach Änderungen `daemon-reload`.

## 8.5 Autostart verstehen

Zwei Fragen werden bei Diensten oft vermischt: *Läuft der Dienst jetzt?* und *Startet er beim nächsten Systemstart von selbst?* Beide sind unabhängig voneinander. `start` und `stop` betreffen den *aktuellen Zustand*, `enable` und `disable` betreffen das *Verhalten beim Start*. Ein Dienst kann laufen, aber nicht aktiviert sein (er verschwindet nach dem nächsten Neustart), oder aktiviert, aber im Moment gestoppt (er kommt beim nächsten Start).

`systemctl enable dienst` legt dazu *symbolische Links* an: Der Abschnitt `[Install]` der Unit-Datei sagt, in welches Target (zum Beispiel `multi-user.target.wants`) die Unit eingehängt wird; beim Hochfahren zieht das Target alle verknüpften Units nach sich. `disable` entfernt diese Links wieder. Mit `enable --now` aktiviert man und startet in einem Schritt, `disable --now` deaktiviert und stoppt. Ein weiterer Zustand ist `mask`: Eine maskierte Unit wird durch einen Link auf `/dev/null` blockiert und lässt sich weder manuell noch durch Abhängigkeiten starten; man nutzt es, um einen Dienst endgültig auszuschließen. Rückgängig macht es `unmask`.

```bash
# Beispielausgabe (auf dem Testsystem nicht ausgefuehrt)
$ sudo systemctl enable --now hallo
Created symlink /etc/systemd/system/multi-user.target.wants/hallo.service -> /etc/systemd/system/hallo.service.
$ systemctl is-enabled hallo ; systemctl is-active hallo
enabled
active
$ sudo systemctl disable hallo          # kein Autostart mehr; laeuft aber weiter
$ systemctl is-enabled hallo ; systemctl is-active hallo
disabled
active
$ sudo systemctl stop hallo             # jetzt auch gestoppt
$ sudo systemctl mask cups              # Dienst komplett sperren
$ systemctl list-unit-files --state=enabled | head
$ systemctl get-default                 # Standard-Target, z. B. multi-user.target oder graphical.target
```

Die Meldung nach `enable` zeigt, was passiert ist: Es wurde ein symbolischer Link im Verzeichnis `multi-user.target.wants` angelegt. Danach ist die Unit aktiviert und läuft. Nach `disable` ist sie nicht mehr aktiviert, *läuft aber weiter*, bis man sie stoppt. `list-unit-files --state=enabled` listet alle aktivierten Units (nützlich bei der Bestandsaufnahme vor einer Migration, Abschnitt 12.6). `get-default` nennt das Standard-Target, das beim Start erreicht wird: `graphical.target` bei Systemen mit Oberfläche, `multi-user.target` bei Servern.

Aus Sicht der Sicherheit ist der Autostart eine zentrale Stellschraube: Jeder aktivierte Dienst öffnet potenziell Ports und Angriffsflächen. Dienste, die man nicht braucht, sollte man deaktivieren; das ergänzt das Härten (Abschnitt 10.1). Welche Ports tatsächlich lauschen, zeigt `ss` (Abschnitt 9.5).

### Typische Fehler und Stolperfallen.

Falsch: nach der Installation eines Dienstes anzunehmen, er sei aktiviert; bei Debian/Ubuntu starten Dienste oft automatisch, bei Red Hat meist nicht. Prüfen: `is-enabled` und `is-active`. Falsch: `enable` zu geben und dann nach einem Neustart zu hoffen, die Konfiguration sei richtig, ohne den Dienst vorher getestet zu haben. Falsch: `disable` mit `stop` zu verwechseln. Falsch: manuell Links zu löschen, statt `disable` zu nutzen.

### Praxisbezug.

Beim Aufbau eines Servers gehört zum Abschluss die Kontrolle: Welche Dienste sind aktiviert, welche laufen, welche Ports sind offen? Die Antworten bilden die Grundlage für Dokumentation, Härtung und Wiederherstellung.

## 8.6 Logs mit journalctl

`systemd` sammelt die Ausgaben aller Dienste, Kernelmeldungen und Systemereignisse im *Journal*, einer binären, durchsuchbaren Datenbank. Gelesen wird sie mit `journalctl`. Gegenüber klassischen Textdateien unter `/var/log` hat das Journal Vorteile: Einträge tragen Metadaten (Dienst, Priorität, Zeit, Prozess), man kann nach diesen Feldern filtern, und alles liegt an einer Stelle. Die klassischen Dateien existieren auf vielen Systemen weiterhin; `rsyslog` schreibt dort etwa `/var/log/syslog` oder `/var/log/auth.log` (Abschnitt 10.6).

Ohne Optionen zeigt `journalctl` alle Einträge, älteste zuerst, durchblätterbar mit den Pfeiltasten und `q` zum Beenden. Selten will man das. Nützlich sind Filter, die man kombiniert. Mit `-u dienst` zeigt man nur die Meldungen einer Unit. `--since` und `--until` begrenzen den Zeitraum; sie verstehen laut `journalctl(1)` (abgerufen am 24.10.2026) Zeitangaben im Format `"2026-10-24 18:17:16"`, bei dem fehlende Teile durch Mitternacht beziehungsweise den heutigen Tag ersetzt werden, die Wörter `yesterday`, `today` und `tomorrow` sowie relative Angaben mit vorangestelltem `-` oder `+`. Weitere Schreibweisen wie `"1 hour ago"` kennt `systemd` ebenfalls; sie stammen nicht aus der abgerufenen Seite, sondern aus allgemeinem Fachwissen. `-p` filtert nach Priorität von `emerg` (0) bis `debug` (7); die Angabe einer Stufe schließt alle wichtigeren ein, `-p err` zeigt also Fehler und Schlimmeres. `-b` wählt einen Systemstart, `-b 0` den aktuellen, `-b -1` den vorherigen (so findet man Ursachen eines Absturzes). `-f` verfolgt das Journal fortlaufend, `-n 50` zeigt nur die letzten 50 Zeilen, `-r` die neuesten zuerst, `-k` nur Kernelmeldungen, `--no-pager` verhindert den Blätterdienst, was in Skripten nötig ist.

```bash
# Beispiele (auf dem Testsystem ohne systemd nicht ausfuehrbar; Journal war leer)
$ journalctl -u ssh --since today              # Meldungen des SSH-Dienstes heute
$ journalctl -u ssh --since "1 hour ago" -p warning
$ journalctl -b -p err                         # Fehler seit dem letzten Start
$ journalctl -b -1 -p err | tail               # Fehler im vorigen Start (Absturzursache?)
$ journalctl -u nginx -n 30 --no-pager         # letzte 30 Zeilen eines Dienstes
$ journalctl -f -u ssh                         # live mitlesen
$ journalctl -k | tail                         # Kernelmeldungen
$ journalctl --disk-usage                      # Platzbedarf des Journals
$ journalctl -u ssh -o cat | grep -c Failed    # reiner Text, in eine Pipeline
```

Die Beispiele zeigen typische Fragen. Erstens ein Zeitfenster pro Dienst; die Prioritätsangabe reduziert Rauschen. Zweitens die Fehler seit dem letzten Start, um zu sehen, was beim Hochfahren schiefging, und mit `-b -1` der Blick auf den *vorherigen* Start, was nach einem Absturz oder unerwarteten Neustart hilft. Drittens das Live-Mitlesen (`-f`), das man beim Ausprobieren einer Änderung in einem zweiten Terminal laufen lässt. Das letzte Beispiel gibt mit `-o cat` nur den Meldungstext aus und eignet sich für die Weiterverarbeitung mit `grep`, `awk` und `sort` (Abschnitt 6.3 und 6.8).

Ein Praxisdetail betrifft die Dauer der Speicherung. Ob das Journal einen Neustart überlebt, hängt von der Konfiguration ab: Ist `Storage=persistent` gesetzt, oder existiert das Verzeichnis `/var/log/journal` bei Einstellung `auto`, wird es dauerhaft geschrieben, sonst liegt es nur im flüchtigen Speicher unter `/run` und ist nach einem Neustart weg. (Die genaue Wirkung von `Storage=auto` ist in `journald.conf(5)` beschrieben, die für dieses Skript nicht abgerufen wurde; prüfen Sie sie auf Ihrem System.) Das Journal hat zudem Größenbegrenzungen, bei Bedarf bereinigt man mit `journalctl --vacuum-time=2weeks` oder `--vacuum-size=500M`. Für gesetzlich oder betrieblich geforderte Aufbewahrung reicht lokales Journal allein meist nicht (Abschnitt 10.6).

### Typische Fehler und Stolperfallen.

Falsch: das gesamte Journal zu öffnen und von Hand zu suchen. Richtig: nach Dienst, Zeit und Priorität filtern. Falsch: mit `-u` den Dienstnamen falsch zu schreiben: Der SSH-Dienst heißt bei Debian/Ubuntu `ssh`, bei Red Hat `sshd`; ein falscher Name liefert „No entries“ ohne Fehlermeldung. Falsch: ohne `sudo` zu suchen und Einträge nicht zu sehen; normale Benutzer sehen nur ihre eigenen und die Gruppen `adm` oder `systemd-journal` sehen alles. Falsch: nach einem Neustart den *vorherigen* Start untersuchen zu wollen, obwohl das Journal nicht persistent ist.

### Praxisbezug.

Die erste Frage jeder Fehlersuche lautet „Was steht im Protokoll?“. Mit `journalctl -u dienst --since ...` beantwortet man sie in Sekunden und liefert im Ticket die relevanten Zeilen. In der Sicherheitsanalyse dient das Journal, um fehlgeschlagene Anmeldungen und Dienstneustarts nachzuvollziehen.

## 8.7 Ressourcen beobachten

Ein System ist langsam, wenn irgendeine Ressource knapp ist: Rechenzeit, Arbeitsspeicher, Datenträger-Ein-/Ausgabe oder Netzwerk. Das Ziel dieser Lerneinheit ist, mit wenigen Befehlen einzuschätzen, *welche* Ressource zum Engpass (*Bottleneck*) geworden ist, und dies von Anfang an von „der Server ist langsam“ zu einer messbaren Aussage zu machen.

`uptime` zeigt, wie lange das System läuft, wie viele Benutzer angemeldet sind und die *Lastdurchschnitte* (*load average*) der letzten 1, 5 und 15 Minuten. Die Last ist ungefähr die durchschnittliche Zahl der Prozesse, die laufen wollen oder auf Ein-/Ausgabe warten. Aussagekräftig wird sie im Verhältnis zur Zahl der Rechenkerne (`nproc`): Eine Last von 2,0 ist auf einem Zweikernsystem „voll ausgelastet“ und auf einem Achtkernsystem unauffällig. Die drei Werte zeigen den Trend: Ist der 1-Minuten-Wert deutlich höher als der 15-Minuten-Wert, steigt die Last gerade; umgekehrt klingt sie ab.

`free -h` zeigt den Arbeitsspeicher in lesbaren Einheiten. Die Spalte `total` ist der gesamte Speicher, `used` der belegte, `buff/cache` der Platz, den der Kernel als Zwischenspeicher für Dateien nutzt, `available` der Speicher, der Programmen *tatsächlich* zur Verfügung steht, ohne auszulagern. Linux nutzt freien Speicher bewusst als Zwischenspeicher; ein kleiner Wert in `free` ist deshalb normal, entscheidend ist `available`. Wird der Speicher knapp, lagert der Kernel Seiten in den *Swap*-Bereich aus (langsam); als letzte Maßnahme beendet der *OOM-Killer* (Out-Of-Memory) Prozesse, was im Journal oder `dmesg` protokolliert wird. `vmstat` liefert in einer Zeile pro Intervall Prozesse, Speicher, Swap, Ein-/Ausgabe und CPU: `vmstat 1 5` gibt fünf Messungen im Sekundentakt aus.

```bash
$ uptime
 23:18:25 up 43 min,  0 user,  load average: 0.49, 0.33, 0.18
$ nproc
2
$ free -h | head -2
               total        used        free      shared  buff/cache   available
Mem:           7.8Gi       638Mi       7.0Gi        18Mi       564Mi       7.2Gi
$ vmstat 1 2
procs -----------memory---------- ---swap-- -----io---- -system-- -------cpu-------
 r  b   swpd   free   buff  cache   si   so    bi    bo   in   cs us sy id wa st gu
 0  0      0 7298140   2196 576524    0    0   458   167  324    1  7  1 92  0  0  0
 0  0      0 7299048   2196 576744    0    0     0     0  103   80  0  0 100  0  0  0
$ cat /proc/loadavg
0.49 0.33 0.18 1/100 2570
```

Die Ausgabe stammt vom Testsystem. Die Last von 0,49 bei zwei Kernen ist niedrig. In `free` stehen 7,2 GiB `available` bei 7,8 GiB insgesamt: reichlich Luft. Bei `vmstat` gilt: `r` sind lauffähige Prozesse (dauerhaft über der Kernzahl heißt CPU-Engpass), `b` blockierte Prozesse (Warten auf Ein-/Ausgabe), `si`/`so` die Auslagerung (Werte dauerhaft über null deuten auf Speichermangel), `bi`/`bo` Blöcke ein/aus, und die CPU-Spalten `us` (Anwender), `sy` (Kernel), `id` (Leerlauf), `wa` (Warten auf Ein-/Ausgabe), `st` (gestohlene Zeit bei Virtualisierung). Die erste Zeile von `vmstat` zeigt Durchschnittswerte seit dem Start, erst die folgenden Zeilen beschreiben die jeweiligen Intervalle. In `/proc/loadavg` stehen dieselben Lastwerte, dahinter die Zahl der laufenden und vorhandenen Prozesse und die zuletzt vergebene PID.

Aus den Zahlen leitet man eine grobe Diagnose ab: Hohe Last bei hohem `us` und `sy` deutet auf rechenintensive Prozesse, hohe Last bei hohem `wa` auf langsame Datenträger oder Netzlaufwerke, hoher `si`/`so`-Wert und geringes `available` auf Speichermangel. Zum Datenträger gehört zusätzlich der freie Platz (`df -h`, Abschnitt 4.6). Welche Prozesse die Ressource belegen, zeigt wieder `top` oder `ps --sort` (Abschnitt 8.1).

### Typische Fehler und Stolperfallen.

Falsch: aus kleinem `free` auf Speichermangel zu schließen; maßgeblich ist `available`. Falsch: die Last ohne Bezug zur Kernzahl zu bewerten. Falsch: aus einer einzigen Messung Schlüsse zu ziehen; Engpässe zeigen sich im Verlauf. Falsch: die erste `vmstat`-Zeile als aktuell zu lesen. Falsch: Auslagerung (Swap) grundsätzlich für schlecht zu halten: Etwas Swap ist normal; ständiges Aus- und Einlagern (Thrashing) ist das Problem.

### Praxisbezug.

Monitoring-Systeme sammeln genau diese Kennzahlen dauerhaft und lösen bei Schwellwerten Alarm aus. Kleine Skripte, die `df`, `free` und `uptime` regelmäßig protokollieren, bieten Einsteigern einen ersten Verlauf (Abschnitt 11.7). Wer die Bedeutung der Zahlen kennt, versteht auch die Diagramme professioneller Werkzeuge.

## 8.8 Geplante Tasks

Viele Aufgaben sollen regelmäßig und ohne menschliches Zutun laufen: Sicherungen, Aufräumen alter Dateien, Berichte, Zertifikatserneuerung. Unter Linux erledigt das traditionell *cron*, ein Dienst, der jede Minute nachsieht, ob eine Aufgabe fällig ist. Jeder Benutzer hat eine eigene Tabelle, die *crontab*; zusätzlich gibt es systemweite Tabellen in `/etc/crontab` und in `/etc/cron.d/`. Außerdem führen die Verzeichnisse `/etc/cron.hourly`, `/etc/cron.daily`, `/etc/cron.weekly` und `/etc/cron.monthly` alle dort abgelegten ausführbaren Skripte im jeweiligen Rhythmus aus; auf dem Testsystem lagen unter `/etc/cron.daily` zum Beispiel Wartungsskripte der Paketverwaltung.

Eine Zeile der crontab hat fünf Zeitfelder und danach den Befehl. Die Felder lauten: Minute (0 bis 59), Stunde (0 bis 23), Tag des Monats (1 bis 31), Monat (1 bis 12) und Wochentag (0 bis 7, wobei 0 und 7 für Sonntag stehen). Ein Stern bedeutet „jeder Wert“, Kommas trennen Listen, Bindestriche geben Bereiche an, `/n` Schrittweiten. Zusätzlich gibt es Kurzformen wie `@reboot` (einmal beim Start des Cron-Dienstes), `@daily`, `@hourly`, `@weekly` (laut Handbuchseite `crontab(5)` von Debian, abgerufen am 24.10.2026).

```bash
# Minute Stunde Tag Monat Wochentag  Befehl
*/5   *  *  *  *      /usr/local/bin/pruefen.sh            # alle 5 Minuten
30    2  *  *  *      /usr/local/bin/backup.sh             # taeglich 02:30
0     6  *  *  1-5    /usr/local/bin/bericht.sh            # Mo-Fr um 06:00
15    3  1  *  *      /usr/local/bin/monatsabschluss.sh    # am 1. jedes Monats, 03:15
@reboot              /usr/local/bin/nach-start.sh          # beim Start des Cron-Dienstes
```

Die Beispiele lassen sich Feld für Feld lesen: Zeile eins nutzt den Schritt `*/5` im Minutenfeld, Zeile zwei legt feste Zeit und Minute fest, Zeile drei nutzt den Bereich `1-5` im Wochentagfeld (Montag bis Freitag). Beachten Sie die Regel für Tag und Wochentag: Sind *beide* Felder eingeschränkt (nicht `*`), läuft der Befehl, wenn *eines* der beiden passt, nicht beide (laut `crontab(5)`). So führt `30 4 1,15 * 5` den Befehl am 1. und 15. *und* an jedem Freitag aus. Das überrascht viele.

Die crontab verwaltet man nicht als Datei, sondern mit `crontab -e` (bearbeiten, öffnet den Editor aus Abschnitt 6.7), `crontab -l` (anzeigen) und `crontab -r` (löschen, *ohne Rückfrage*). Das folgende kurze Beispiel wurde auf dem Testsystem ausgeführt: Es installiert eine Zeile aus der Standardeingabe, zeigt sie an und löscht sie wieder.

```bash
$ crontab -l
no crontab for root
$ printf '*/5 * * * * echo test >> /tmp/c.log\n' | crontab -
$ crontab -l
*/5 * * * * echo test >> /tmp/c.log
$ crontab -r
$ crontab -l
no crontab for root
```

Der Befehl `crontab -` liest die neue Tabelle von der Standardeingabe und ersetzt die bisherige *vollständig*; so kann man Einträge auch per Skript setzen. Das `crontab -r` löscht die ganze Tabelle sofort, ohne nachzufragen; deshalb sichert man sie vorher mit `crontab -l > crontab.bak`. Die Umgebung, in der Cron-Befehle laufen, ist *minimal*: Sie ähnelt keiner Anmeldeshell. Laut `crontab(5)` ist `SHELL` standardmäßig `/usr/bin/sh`, `HOME` und `LOGNAME` stammen aus `/etc/passwd`; einen Standardwert für `PATH` nennt die Seite nicht, das Systemcrontab setzt ihn ausdrücklich. Deshalb gehört in Cron-Einträge der *vollständige Pfad* zu Programmen, und Skripte sollten ihre Variablen selbst setzen.

Ausgaben eines Cron-Jobs werden dem Besitzer per E-Mail geschickt, sofern ein Mailsystem existiert; mit `MAILTO=adresse` legt man den Empfänger fest, mit `MAILTO=""` schaltet man die Mail ab (`crontab(5)`). Deshalb leitet man Ausgaben meist in eine Datei um: `... >> /var/log/backup.log 2>&1` (Abschnitt 6.2). Ein weiterer Stolperstein ist das Prozentzeichen: Laut `crontab(5)` wird ein nicht mit Backslash geschütztes `%` im Befehl in einen Zeilenumbruch verwandelt, alles dahinter wird als Standardeingabe übergeben. Ein Aufruf wie `date +%F` muss in der crontab daher `date +\%F` geschrieben werden.

Überschneiden sich Läufe, wenn ein Job länger dauert als sein Intervall, kann das Probleme erzeugen. Hier hilft `flock`, das eine Sperrdatei nutzt: `*/5 * * * * flock -n /tmp/pruefen.lock /usr/local/bin/pruefen.sh` startet den Job nur, wenn der vorige beendet ist (`-n` bricht sonst sofort ab). Als moderne Alternative zu Cron bietet `systemd` *Timer*: Eine `.timer`-Unit löst eine gleichnamige `.service`-Unit zeitgesteuert aus. Timer protokollieren im Journal, können verpasste Läufe nachholen (Option `Persistent=true`) und lassen sich wie jede Unit verwalten (`systemctl list-timers`). Für Linux Essentials ist Cron der Pflichtstoff, Timer sind eine Ergänzung.

### Typische Fehler und Stolperfallen.

Falsch: Programme ohne vollständigen Pfad aufzurufen; ein Befehl, der in der Shell funktioniert, scheitert in Cron wegen anderer Umgebung. Falsch: `%` ungeschützt zu verwenden. Falsch: Fehler nicht zu protokollieren; dann bemerkt niemand, dass der Job seit Wochen scheitert. Falsch: `crontab -r` statt `crontab -e` zu tippen (die Tasten liegen nah beieinander). Falsch: Zeitangaben zu verwechseln, etwa Stunde und Minute vertauschen oder die Zeitzone des Servers zu vergessen. Falsch: überlappende Läufe nicht zu verhindern.

### Praxisbezug.

Regelmäßige Wartungsjobs wie das Rotieren von Protokollen, Sicherungen (Abschnitt 12.5) und Zertifikatserneuerungen laufen über Cron oder Timer. Zu jedem Job gehören Protokollierung, Fehlerbenachrichtigung und die Dokumentation, wer ihn eingerichtet hat und warum. Wie man Skripte dafür schreibt, zeigt Abschnitt 11.7.

## Übungsaufgaben zu Modul 8

**Aufgabe 1.** Erklären Sie die Begriffe Programm, Prozess, PID und PPID. Wer hat die PID 1?

**Aufgabe 2.** Welche Bedeutung haben die Prozesszustände R, S, D, T und Z in der Spalte `STAT`? Wie wird man einen Zombie los?

**Aufgabe 3.** Erklären Sie den Unterschied zwischen `SIGTERM` und `SIGKILL`. In welcher Reihenfolge sollte man sie einsetzen und warum?

**Aufgabe 4.** Erklären Sie den Unterschied zwischen `systemctl start` und `systemctl enable` und zwischen `stop` und `disable`.

**Aufgabe 5.** Praktisch: Starten Sie einen `sleep`-Prozess im Hintergrund, zeigen Sie seine PID und seinen Zustand an, halten Sie ihn an, setzen Sie ihn fort und beenden Sie ihn mit `SIGTERM`. Welchen Exit Code liefert `wait`?

**Aufgabe 6.** Praktisch: Schreiben Sie einen `journalctl`-Aufruf, der alle Fehler (Priorität `err` und höher) des Dienstes `ssh` seit gestern anzeigt, und eine zweite Variante, die die Zahl der Zeilen mit dem Wort „Failed“ ausgibt.

**Aufgabe 7.** Praktisch: Schreiben Sie crontab-Zeilen für: (a) werktags um 07:45 ein Skript `/usr/local/bin/bericht.sh`, (b) alle 15 Minuten ein Skript `/usr/local/bin/pruefen.sh` ohne Überschneidung, (c) jeden Sonntag um 03:00 eine Sicherung mit Datum im Dateinamen.

**Aufgabe 8.** Praktisch und anspruchsvoll: Schreiben Sie ein Skript `ressourcen.sh`, das Last pro Kern, verfügbaren Arbeitsspeicher in Prozent und die Belegung von `/` ausgibt und je Wert „OK“ oder „WARNUNG“ meldet (Schwellen: Last pro Kern über 1,0, verfügbarer Speicher unter 10 %, Belegung über 90 %). Der Exit Code soll 1 sein, wenn mindestens eine Warnung vorliegt.

## Lösungen zu Modul 8

**Lösung 1.** Ein Programm ist eine ausführbare Datei, ein Prozess ein laufendes Programm mit eigenem Speicher und Zustand. Die PID ist die eindeutige Prozessnummer, die PPID die Nummer des Elternprozesses. Die PID 1 hat der Init-Prozess, heute meist `systemd`.

**Lösung 2.** R: läuft oder ist rechenbereit; S: schläft und wartet auf ein Ereignis; D: ununterbrechbares Warten, meist auf Ein-/Ausgabe; T: angehalten; Z: Zombie, beendet, aber vom Elternprozess nicht abgeholt. Einen Zombie wird man los, indem der Elternprozess ihn abholt, also den Elternprozess korrigiert oder beendet; `kill` auf den Zombie wirkt nicht.

**Lösung 3.** `SIGTERM` bittet um Beenden und kann abgefangen werden, der Prozess kann aufräumen. `SIGKILL` lässt sich weder abfangen noch ignorieren und beendet sofort ohne Aufräumen. Man sendet zuerst `SIGTERM`, wartet kurz und setzt `SIGKILL` nur ein, wenn der Prozess nicht reagiert, um Datenverlust und liegengebliebene Sperren zu vermeiden.

**Lösung 4.** `start` startet den Dienst jetzt, `enable` sorgt dafür, dass er beim Systemstart startet; beides ist unabhängig. `stop` beendet den Dienst jetzt, `disable` entfernt den Autostart, ohne den laufenden Dienst zu stoppen. Mit `--now` lässt sich beides kombinieren.

**Lösung 5.** Eine mögliche Lösung (alle Befehle auf dem Testsystem ausgeführt):

```bash
sleep 300 &
p=$!
echo "PID: $p"
ps -o pid,stat,comm -p $p
kill -STOP $p ; ps -o stat= -p $p      # T
kill -CONT $p ; ps -o stat= -p $p      # S
kill $p
wait $p ; echo "Exit Code: $?"         # 143 (128 + 15)
```

`wait` liefert 143, weil der Prozess durch `SIGTERM` (Signal 15) beendet wurde: 128 + 15.

**Lösung 6.** `journalctl -u ssh --since yesterday -p err` zeigt die Fehler; `journalctl -u ssh --since yesterday -o cat | grep -c Failed` zählt die Zeilen mit „Failed“. Bei Red Hat heißt die Unit `sshd`.

**Lösung 7.** (a) `45 7 * * 1-5 /usr/local/bin/bericht.sh` (b) `*/15 * * * * flock -n /tmp/pruefen.lock /usr/local/bin/pruefen.sh` (c) `0 3 * * 0 /usr/local/bin/backup.sh` mit einem Skript, das das Datum bildet, oder direkt `0 3 * * 0 tar -czf /backup/daten-$(date +\%F).tar.gz /srv/daten`; das Prozentzeichen muss in der crontab mit Backslash geschützt werden, und `/backup` muss existieren.

**Lösung 8.** Eine mögliche Lösung:

```bash
#!/bin/bash
# ressourcen.sh - einfache Ressourcenpruefung mit Schwellwerten
status=0
kerne=$(nproc)
last=$(cut -d' ' -f1 /proc/loadavg)
lpk=$(awk -v l="$last" -v k="$kerne" 'BEGIN {printf "%.2f", l/k}')
if awk -v v="$lpk" 'BEGIN {exit !(v > 1.0)}'; then
    echo "WARNUNG: Last pro Kern $lpk"; status=1
else echo "OK: Last pro Kern $lpk"; fi

ram=$(awk '/MemTotal/ {t=$2} /MemAvailable/ {a=$2} END {printf "%d", a*100/t}' /proc/meminfo)
if [ "$ram" -lt 10 ]; then
    echo "WARNUNG: nur $ram % Speicher verfuegbar"; status=1
else echo "OK: $ram % Speicher verfuegbar"; fi

belegt=$(df --output=pcent / | tail -n 1 | tr -dc '0-9')
if [ "$belegt" -gt 90 ]; then
    echo "WARNUNG: / zu $belegt % belegt"; status=1
else echo "OK: / zu $belegt % belegt"; fi
exit "$status"
```

Das Skript liest die Last aus `/proc/loadavg` und teilt sie durch die Kernzahl; `awk` rechnet, weil die Shell keine Kommazahlen kann. Den verfügbaren Speicher entnimmt es `/proc/meminfo`, die Belegung von `/` dem `df`-Ausgabeformat `pcent`. Jede Prüfung setzt bei einer Warnung die Variable `status`, und das Skript endet mit 0 oder 1, sodass Monitoring oder Cron es auswerten können.
