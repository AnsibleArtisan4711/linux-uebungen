# Modul 11 - Shell-Scripting und Automation Grundlagen

> **Hinweis zu diesem Kapitel:** Das ist das Kapitel des Skripts „Linux Essentials – Lernmodule“, aus der LaTeX-Quelle in Markdown umgewandelt (Text und Listings unverändert, farbige Boxen als Zitatblöcke mit fettem Titel, Aufgaben und Lösungen als fortlaufend nummerierte Absätze). Laut Skript wurden die Beispiele, soweit es in einer Testumgebung möglich war, auf einem Ubuntu-24.04-System mit Bash ausprobiert; systemabhängige Ausgaben (Datum, Benutzernamen, Kernelversionen) sind Beispielausgaben. Für dieses Repository wurden die Listings **nicht erneut ausgeführt**. Befehle, die Daten löschen oder Systembereiche verändern, sind im Text gekennzeichnet; führen Sie sie nur in einer Übungsumgebung (zum Beispiel einer virtuellen Maschine) aus. Übersicht zum Modul: [README](README.md).

**Geplante Dauer:** 10 Stunden, **Priorität:** 2 (1 = höchste)

Alles, was man in der Shell von Hand tippt, lässt sich auch in eine Datei schreiben und beliebig oft wiederholen. Ein solches *Shell-Skript* ist der einfachste Weg, Arbeit zu automatisieren: Sicherungen, Prüfungen, Berichte, Installationen. Es macht Abläufe wiederholbar, nachvollziehbar und weniger fehleranfällig, weil nicht mehr jeder Handgriff aus dem Gedächtnis erfolgt. Dieses Modul zeigt, wie man Skripte aufbaut, mit Variablen und Parametern arbeitet, Entscheidungen trifft, Wiederholungen formuliert, Fehler sauber behandelt, Code in Funktionen gliedert und die Ergebnisse mit Cron regelmäßig laufen lässt. Am Ende steht ein Ausblick auf Werkzeuge, die dieselbe Idee auf ganze Serverlandschaften übertragen.

## Lerneinheiten dieses Moduls

| **Nr.** | **Lerneinheit**                            | **Dauer (h)** | **Prio** |
|--------:|:-------------------------------------------|--------------:|---------:|
|    11.1 | Skriptaufbau                               |           1,2 |        2 |
|    11.2 | Variablen und Parameter                    |           1,2 |        2 |
|    11.3 | Bedingungen                                |           1,2 |        2 |
|    11.4 | Schleifen                                  |           1,2 |        2 |
|    11.5 | Exit Codes im Skript                       |           1,2 |        2 |
|    11.6 | Funktionen                                 |           1,2 |        2 |
|    11.7 | Einfache Automation                        |           1,2 |        2 |
|    11.8 | IaC-Ausblick                               |           1,2 |        2 |
|         | **Summe der Lerneinheiten**                |       **9,6** |          |
|         | **Dauer laut Blatt „Lehrplan in Modulen“** |      **10,0** |          |

**Hinweis zur Stundensumme:** Die acht Lerneinheiten ergeben im Detailblatt 9,6 Stunden, das Modulblatt nennt 10 Stunden. Die Differenz von 0,4 Stunden entsteht durch Rundung im Lehrplan und lässt sich für eine Abschlussübung nutzen.

**Zur Testgrundlage:** Alle Skripte dieses Moduls wurden mit Bash 5 auf einem Ubuntu-24.04-System ausgeführt. Ausgaben sind, wenn nicht anders vermerkt, die echten Ergebnisse dieser Läufe; Zeitstempel, Rechnernamen und Dateigrößen weichen bei Ihnen ab. Alle Skripte beginnen mit `#!/bin/bash`, weil einige Konstrukte (`[[ ]]`, Arrays, `$(( ))` in dieser Form) Bash-Erweiterungen sind und in einfachen POSIX-Shells wie `dash` nicht oder anders funktionieren.

## 11.1 Skriptaufbau

Ein Shell-Skript ist eine Textdatei mit Befehlen, die die Shell der Reihe nach abarbeitet. Man könnte jede Zeile einzeln eintippen; das Skript spart die Wiederholung. Damit die Datei als Programm gelten kann, braucht sie drei Dinge: eine *Shebang-Zeile*, Ausführrechte und einen sinnvollen Ort.

Die *Shebang-Zeile* (auch *Hashbang*) ist die allererste Zeile und beginnt mit den Zeichen `#!`. Dahinter steht der Pfad des Interpreters, der die Datei ausführen soll, etwa `#!/bin/bash`. Der Kernel liest diese Zeile beim Start, ruft den genannten Interpreter auf und übergibt ihm das Skript. Fehlt sie, versucht die aufrufende Shell, die Datei selbst auszuführen, was zu unerwartetem Verhalten führen kann. Eine verbreitete Variante ist `#!/usr/bin/env bash`: Sie sucht Bash im `PATH` und ist portabler, wenn Bash nicht unter `/bin` liegt. Zeilen, die mit `#` beginnen, sind sonst *Kommentare*, die die Shell ignoriert; man nutzt sie, um zu erklären, *warum* etwas geschieht.

Das Ausführrecht setzt man mit `chmod +x skript.sh` (Abschnitt 5.3). Ohne dieses Recht meldet die Shell „Permission denied“, man kann das Skript aber trotzdem ausführen, indem man es dem Interpreter übergibt: `bash skript.sh`. Beim Aufruf per Pfad (`./skript.sh`) ist das Ausführrecht nötig, und der Punkt-Schrägstrich ist ebenfalls nötig, wenn das aktuelle Verzeichnis nicht im `PATH` liegt, was aus Sicherheitsgründen gewollt ist.

```bash
$ cat > hallo.sh <<'EOF'
#!/bin/bash
# hallo.sh - gibt eine Begruessung aus
name="${1:-Welt}"
echo "Hallo, $name!"
EOF
$ ls -l hallo.sh | cut -c1-10
-rw-r--r--
$ ./hallo.sh
bash: ./hallo.sh: Permission denied
$ bash hallo.sh Anna
Hallo, Anna!
$ chmod +x hallo.sh
$ ./hallo.sh
Hallo, Welt!
$ ./hallo.sh "Anna Beispiel"
Hallo, Anna Beispiel!
```

Das Beispiel legt mit einem Here-Document (Abschnitt 6.2) eine Datei an. Die zweite Zeile ist ein Kommentar, die dritte setzt eine Variable aus dem ersten Parameter oder, falls keiner übergeben wurde, aus dem Standardwert `Welt` (Abschnitt 11.2). Nach dem Anlegen hat die Datei die Rechte `rw-r--r--`, also kein `x`, daher scheitert `./hallo.sh`. Der Aufruf mit `bash hallo.sh` funktioniert, weil dann die Bash die Datei *liest*, nicht der Kernel sie ausführt. Nach `chmod +x` klappt der direkte Aufruf, und ein Parameter mit Leerzeichen muss in Anführungszeichen stehen, damit er ein einziges Argument bleibt.

Ein verbreiteter Stolperstein sind *Windows-Zeilenenden*. Wird ein Skript auf Windows bearbeitet, enden die Zeilen mit den Zeichen CR und LF statt nur LF. Die Shebang-Zeile lautet dann für den Kernel `#!/bin/bash` gefolgt von einem unsichtbaren Zeichen CR, und er sucht einen Interpreter mit diesem Namen, den es nicht gibt. Das Ergebnis ist eine irreführende Meldung. Das folgende Experiment wurde auf dem Testsystem durchgeführt:

```bash
$ sed 's/$/\r/' hallo.sh > crlf.sh ; chmod +x crlf.sh
$ ./crlf.sh
bash: ./crlf.sh: cannot execute: required file not found
$ file crlf.sh
crlf.sh: Bourne-Again shell script, ASCII text executable, with CRLF line terminators
$ sed -i 's/\r$//' crlf.sh
$ ./crlf.sh
Hallo, Welt!
```

Zuerst erzeugt `sed` eine Kopie, in der jede Zeile mit einem CR endet. Der Aufruf scheitert mit der Meldung „required file not found“, obwohl die Datei offensichtlich existiert; gemeint ist der Interpreter. `file` verrät die Ursache („with CRLF line terminators“). `sed -i 's/\r$//'` entfernt das CR am Zeilenende, danach läuft das Skript. Das Programm `dos2unix` leistet dasselbe, falls es installiert ist.

Gut strukturierte Skripte folgen einem Muster: Oben stehen Shebang und ein Kommentar mit Zweck und Aufruf, dann Einstellungen und Konstanten, dann Funktionen (Abschnitt 11.6), zuletzt der Hauptablauf. Für den Ablageort gilt: Persönliche Skripte liegen oft in `~/bin`, gemeinsam genutzte in `/usr/local/bin` (Abschnitt 4.1), damit sie ohne Pfadangabe aufrufbar sind; Skripte für einen bestimmten Zweck gehören zusammen mit ihrer Dokumentation in ein eigenes Verzeichnis, möglichst unter Versionsverwaltung. Dateinamen vergibt man sprechend und mit der Endung `.sh`, wobei die Endung für die Ausführung unerheblich ist. Für Hilfe und Fehlerausgaben gilt die Konvention: Normale Ausgaben auf die Standardausgabe, Fehlermeldungen auf die Standardfehlerausgabe (`echo "Fehler" >&2`, Abschnitt 6.1), damit sie sich getrennt behandeln lassen.

Zur Qualitätssicherung gibt es das Werkzeug `shellcheck`, das Skripte statisch prüft und typische Fehler wie fehlende Anführungszeichen meldet. Mit `bash -n skript.sh` prüft man nur die Syntax, ohne etwas auszuführen, und mit `bash -x skript.sh` zeigt die Shell jede ausgeführte Zeile an, was die Fehlersuche stark erleichtert (die Zeilen erscheinen mit einem vorangestellten `+`).

### Typische Fehler und Stolperfallen.

Falsch: die Shebang-Zeile nicht an den Dateianfang zu setzen (keine Leerzeile, kein Leerzeichen davor). Falsch: das Ausführrecht zu vergessen. Falsch: ein Skript mit Windows-Zeilenenden zu übertragen. Falsch: `sh skript.sh` aufzurufen, obwohl das Skript Bash-Funktionen nutzt; auf Debian und Ubuntu ist `sh` ein Verweis auf `dash`, das Bash-Erweiterungen nicht kennt. Falsch: relative Pfade zu verwenden, die nur im Verzeichnis des Autors stimmen.

### Praxisbezug.

In jedem Betrieb liegen Hunderte kleine Skripte: Wartung, Deployment, Auswertungen. Wer Aufbau, Rechte und Ablage sauber hält, erleichtert Kollegen das Verstehen und die Übernahme.

> **Merke**
>
> Shebang in Zeile 1, `chmod +x`, Kommentar mit Zweck und Aufruf, Fehlermeldungen nach stderr. Prüfen mit `bash -n`, nachverfolgen mit `bash -x`, analysieren mit `shellcheck`.

## 11.2 Variablen und Parameter

Eine *Variable* ist ein benannter Speicherplatz für Text. Man legt sie mit `name=wert` an, und zwar *ohne Leerzeichen* um das Gleichheitszeichen, und liest sie mit `$name` oder `${name}`. Alle Werte sind zunächst Zeichenketten; die Shell rechnet nur, wenn man es ausdrücklich verlangt, mit `$(( ... ))`. Variablennamen bestehen aus Buchstaben, Ziffern und Unterstrichen und beginnen nicht mit einer Ziffer; üblich sind Kleinbuchstaben für eigene Variablen und Großbuchstaben für Umgebungsvariablen. Mit `export name` macht man eine Variable auch für gestartete Programme sichtbar (Abschnitt 3.3).

Kernregel beim Umgang mit Variablen: *Setzen Sie Variablenzugriffe in doppelte Anführungszeichen.* Ohne Anführungszeichen zerlegt die Shell den Inhalt an Leerzeichen in mehrere Wörter und wertet Platzhalter aus, mit Anführungszeichen bleibt er ein Argument. Das folgende kleine Skript, das auf dem Testsystem lief, zeigt den Unterschied bei einem Dateinamen mit Leerzeichen.

```bash
#!/bin/bash
datei="mein bericht.txt"
touch "$datei"
ls $datei            # falsch: ohne Anfuehrungszeichen
ls "$datei"          # richtig
```

```text
ls: cannot access 'mein': No such file or directory
ls: cannot access 'bericht.txt': No such file or directory
mein bericht.txt
```

Der unquotierte Aufruf wird zu `ls mein bericht.txt`: zwei Argumente, die beide nicht existieren. Der quotierte Aufruf übergibt den Namen als Ganzes. Diese Regel verhindert die meisten Skriptfehler, und besonders gefährlich ist sie bei `rm`: Ein ungeschütztes `rm -r $verzeichnis/*` mit leerer Variable würde `rm -r /*` bedeuten.

Skripte erhalten Eingaben über *Parameter* (auch Argumente genannt), die beim Aufruf hinter dem Namen stehen. Innerhalb des Skripts sind sie *Positionsparameter*: `$1` ist das erste, `$2` das zweite Argument und so weiter, `$0` der Name des Skripts, `$#` die Anzahl der Argumente, `$@` alle Argumente (jedes einzeln, wenn man `"$@"` in Anführungszeichen schreibt) und `$*` alle zusammen als ein Wort. Der Befehl `shift` verwirft das erste Argument und rückt die übrigen nach, was bei der Verarbeitung von Optionen nützlich ist.

```bash
#!/bin/bash
echo "Skript: $0, Anzahl: $#"
echo "Erstes: $1, zweites: $2"
for a in "$@"; do echo "  Arg: [$a]"; done
echo "Alle als ein Wort: [$*]"
```

```text
$ ./args.sh eins "zwei drei" vier
Skript: ./args.sh, Anzahl: 3
Erstes: eins, zweites: zwei drei
  Arg: [eins]
  Arg: [zwei drei]
  Arg: [vier]
Alle als ein Wort: [eins zwei drei vier]
```

Beachten Sie, dass `"zwei drei"` *ein* Argument ist, weil der Aufrufer es in Anführungszeichen gesetzt hat; `"$@"` bewahrt diese Grenzen, während `$*` sie verwischt. Deshalb ist `"$@"` fast immer die richtige Schreibweise, wenn man Argumente weiterreicht.

Eingaben kontrolliert verarbeiten heißt, Fehlendes und Fehlerhaftes abzufangen. Die Shell bietet dafür *Parametererweiterungen*. `${name:-standard}` liefert den Wert oder, wenn die Variable leer oder nicht gesetzt ist, den Standard. `${name:=standard}` setzt sie zusätzlich. `${name:?Meldung}` bricht das Skript mit einer Fehlermeldung ab, wenn der Wert fehlt, ideal für Pflichtparameter. `${#name}` ist die Länge, `${name%muster}` schneidet ein Suffix ab, `${name#muster}` ein Präfix (doppelt, `%%` und `##`, schneidet das längste Stück ab). Mit `read` liest man Eingaben von der Tastatur oder aus einer Pipe, `read -r name` liest eine Zeile in die Variable; `-r` verhindert, dass Backslashes als Fluchtzeichen gelten.

```bash
$ unset v ; echo "[${v:-Standard}]"
[Standard]
$ echo "[${v:=gesetzt}] [$v]"
[gesetzt] [gesetzt]
$ s="datei.tar.gz" ; echo "${s%.gz}" "${s%%.*}" "${s#*.}" "${#s}"
datei.tar datei tar.gz 12
$ echo "heute: $(date +%F)" ; zahl=$((7*6)) ; echo "$zahl $((10/3)) $((10%3))"
heute: 2026-10-24
42 3 1
$ echo "anna" | { read -r n ; echo "gelesen: $n" ; }
gelesen: anna
```

Die Zeilen zeigen die wichtigsten Erweiterungen mit tatsächlichen Ergebnissen: Der Standardwert greift, wenn die Variable fehlt; `%.gz` entfernt das kürzeste passende Suffix (ergibt `datei.tar`), `%%.*` das längste (ergibt `datei`), `#*.` das kürzeste Präfix bis zum ersten Punkt (ergibt `tar.gz`). `$(...)` setzt die Ausgabe eines Befehls ein (*Befehlsersetzung*, Abschnitt 6.3), `$((...))` rechnet mit ganzen Zahlen; die Division `10/3` ergibt 3, denn die Shell kennt keine Nachkommastellen. Für Dezimalrechnung nutzt man `awk` oder `bc`. Wichtig bei `read` in einer Pipeline: Die geschweiften Klammern fassen `read` und `echo` zu einer Einheit zusammen, denn Variablen, die in einer Pipeline gesetzt werden, leben in einer Unterumgebung und sind danach nicht mehr sichtbar (Abschnitt 11.4).

### Typische Fehler und Stolperfallen.

Falsch: `name = wert` mit Leerzeichen; die Shell versucht dann, ein Programm namens `name` auszuführen. Falsch: Variablenzugriffe ohne Anführungszeichen, besonders bei Dateinamen. Falsch: vergessen, dass `$1` leer sein kann; ohne `${1:?...}` oder eine Prüfung läuft das Skript mit leerem Wert weiter. Falsch: `$*` statt `"$@"`. Falsch: Passwörter als Argumente zu übergeben; Argumente sind für andere Benutzer in der Prozessliste sichtbar (Abschnitt 8.1). Falsch: Ganzzahlarithmetik für Kommazahlen zu erwarten.

### Praxisbezug.

Skripte werden durch Parameter wiederverwendbar: derselbe Sicherungsskript sichert mit anderen Argumenten andere Verzeichnisse. Pflichtparameter mit `${1:?Hinweis}` geben dem Aufrufer eine klare Meldung, statt später mit unverständlichen Fehlern zu scheitern. Für Skripte mit mehreren Optionen gibt es den Befehl `getopts`, den Abschnitt 11.6 zeigt.

## 11.3 Bedingungen

Skripte müssen Entscheidungen treffen: Gibt es die Datei? Ist der Wert größer als? Hat der Befehl funktioniert? Dazu dient `if`. Die Syntax lautet `if Bedingung; then Befehle; elif Bedingung; then Befehle; else Befehle; fi`. Die Bedingung ist selbst ein *Befehl*: `if` führt ihn aus und wertet seinen *Exit Code* aus (Abschnitt 3.7): 0 bedeutet „wahr“ (Erfolg), jeder andere Wert „falsch“. Das ist umgekehrt zu vielen Programmiersprachen und eine häufige Verwirrung. Deshalb kann man jeden Befehl als Bedingung verwenden, etwa `if grep -q fehler logdatei; then ...`.

Für Vergleiche gibt es zwei Schreibweisen. Der Befehl `test`, kurz `[ ... ]`, ist überall verfügbar und kennt Prüfungen für Dateien (`-f` normale Datei, `-d` Verzeichnis, `-e` existiert, `-r`, `-w`, `-x` lesbar, schreibbar, ausführbar, `-s` nicht leer), für Zeichenketten (`-z` leer, `-n` nicht leer, `=` gleich, `!=` ungleich) und für Zahlen (`-eq`, `-ne`, `-lt`, `-le`, `-gt`, `-ge`). Die Bash-Erweiterung `[[ ... ]]` ist bequemer: Sie braucht keine Anführungszeichen um Variablen, versteht Muster (`==` mit Platzhaltern), reguläre Ausdrücke (`=~`) und logische Operatoren `&&` und `||` innerhalb der Klammern. Beachten Sie, dass bei `[ ]` die *Leerzeichen* innen und um die Operatoren zwingend sind; `[ ]` ist ein Befehl und kein Syntaxelement.

Das folgende Skript prüft einen übergebenen Pfad und unterscheidet mehrere Fälle. Es zeigt Fehlerpfade, die man in jedem Skript abbilden sollte: fehlende Eingabe, nicht vorhandenes Ziel, unerwarteter Typ.

```bash
#!/bin/bash
# pruefen.sh - beschreibt einen Pfad
pfad="${1:?Pfad angeben}"
if [ -f "$pfad" ]; then
    zeilen=$(wc -l < "$pfad")
    echo "$pfad ist eine Datei mit $zeilen Zeilen"
    if [ "$zeilen" -gt 5 ]; then echo "mehr als 5 Zeilen"; fi
    [[ "$pfad" == *.sh ]] && echo "Skriptdatei"
elif [ -d "$pfad" ]; then
    echo "$pfad ist ein Verzeichnis"
else
    echo "$pfad existiert nicht" >&2
    exit 1
fi
```

Die Zeile mit `${1:?Pfad angeben}` bricht ohne Argument sofort ab. Der erste Zweig prüft mit `-f`, ob eine normale Datei vorliegt, zählt ihre Zeilen (`wc -l < datei` gibt nur die Zahl aus, ohne Dateinamen) und vergleicht numerisch mit `-gt`. Die Zeile mit `[[ ... ]] && echo` nutzt die Kurzform: Der Befehl nach `&&` läuft nur, wenn der Test gelingt. Der zweite Zweig behandelt Verzeichnisse, der dritte alles Übrige mit Fehlermeldung auf `stderr` und Exit Code 1. Ein Lauf auf dem Testsystem lieferte für das Skript selbst `... ist eine Datei mit 14 Zeilen`, für `/tmp` `... ist ein Verzeichnis`, und für einen nicht vorhandenen Namen die Fehlermeldung mit Exit Code 1; ohne Argument erschien `1: Pfad angeben` und der Exit Code 1. (Beim ersten Entwurf dieses Skripts zählte ein `wc -l` auch Verzeichnisse und erzeugte wirre Fehlermeldungen; die Unterscheidung der Fälle ist also kein Selbstzweck.)

Bei mehreren festen Alternativen ist `case` übersichtlicher als eine lange `elif`-Kette. Es vergleicht einen Wert der Reihe nach mit Mustern und führt den ersten Treffer aus; jeder Zweig endet mit `;;`, und mehrere Muster trennt man mit `|`. Ein Zweig `*)` fängt alles Übrige ab.

```bash
#!/bin/bash
# dienst.sh - Aufruf: dienst.sh start|stop
case "${1:-}" in
    start|go)  echo "starte" ;;
    stop)      echo "stoppe" ;;
    *.txt)     echo "Textdatei" ;;
    "")        echo "Aufruf: $0 start|stop" >&2; exit 2 ;;
    *)         echo "unbekannt: $1" >&2; exit 1 ;;
esac
```

Gestartet mit `go` gibt es `starte` aus, mit `x.txt` `Textdatei`, ohne Argument die Aufrufhilfe und Exit Code 2, mit einem unbekannten Wort Meldung und Exit Code 1 (so auf dem Testsystem geprüft). Die verschiedenen Exit Codes erlauben dem Aufrufer, die Fehlerart zu unterscheiden.

Die klassischen Fallen bei `[ ]` zeigen sich an einem kleinen Experiment mit einer leeren Variablen `x`. `[ $x = a ]` ohne Anführungszeichen wird zu `[ = a ]` und liefert die Fehlermeldung `[: =: unary operator expected`; `[ "$x" = a ]` funktioniert. Ebenso unterscheiden sich Text- und Zahlenvergleiche: `[ "10" \< "9" ]` ist als Text wahr (denn `1` kommt vor `9`), `[[ 10 -lt 9 ]]` ist als Zahl falsch. Bei Zahlen nimmt man deshalb `-lt` und Co. (oder `(( 10 < 9 ))`), bei Text `=` und `!=`.

### Typische Fehler und Stolperfallen.

Falsch: Variablen in `[ ]` ohne Anführungszeichen. Falsch: Leerzeichen innerhalb der Klammern zu vergessen (`[$a=$b]`). Falsch: `=` für Zahlen zu verwenden, `-eq` für Text. Falsch: den Exit Code mit „wahr/falsch“ aus anderen Sprachen zu verwechseln. Falsch: Fehlerpfade zu vergessen: Was passiert, wenn die Datei fehlt, das Verzeichnis nicht beschreibbar ist, der Befehl scheitert? Falsch: `if [ $? -eq 0 ]` direkt nach mehreren Befehlen, sodass `$?` sich auf den falschen bezieht; besser `if befehl; then`.

### Praxisbezug.

In Wartungsskripten prüft man immer zuerst die Voraussetzungen: existiert das Quellverzeichnis, ist genug Platz frei, bin ich `root`? Erst dann folgt die eigentliche Arbeit. Das Muster „prüfen, dann handeln, Fehler melden“ gehört zu jedem Automatisierungsskript.

> **Merke**
>
> `if` wertet den Exit Code aus: 0 = wahr. Variablen in `[ ]` immer quoten; Zahlen mit `-eq`, `-lt` und so weiter, Text mit `=`. `case` für mehrere feste Alternativen. Fehlerpfade mit Meldung auf `stderr` und passendem Exit Code.

## 11.4 Schleifen

Wiederholungen formuliert man mit Schleifen. Die `for`-Schleife durchläuft eine Liste von Werten: `for variable in liste; do Befehle; done`. Die Liste kann fest angegeben sein (`for i in 1 2 3`), aus einem Bereich stammen (`{1..5}`), aus Dateinamen mit Platzhaltern (`*.log`), aus den Argumenten (`"$@"`) oder aus einer Befehlsersetzung. Daneben gibt es die C-ähnliche Form `for ((i=0; i<3; i++))`. Die `while`-Schleife läuft, solange ihre Bedingung wahr ist, die `until`-Schleife, bis sie wahr wird. Mit `break` verlässt man eine Schleife vorzeitig, mit `continue` springt man zum nächsten Durchlauf.

```bash
$ for i in 1 2 3; do echo -n "$i "; done ; echo
1 2 3
$ for i in {1..3}; do echo -n "x$i "; done ; echo
x1 x2 x3
$ for ((i=0; i<3; i++)); do echo -n "i=$i "; done ; echo
i=0 i=1 i=2
$ n=3 ; while [ "$n" -gt 0 ]; do echo -n "$n "; n=$((n-1)); done ; echo
3 2 1
$ for i in 1 2 3 4; do [ $i -eq 2 ] && continue ; [ $i -eq 4 ] && break ; echo -n "$i " ; done ; echo
1 3
```

Die Beispiele zeigen alle Grundformen mit echten Ausgaben. In der letzten Schleife überspringt `continue` den Wert 2, und `break` beendet die Schleife bei 4, deshalb erscheinen nur 1 und 3.

Das Wichtigste in der Praxis ist die Verarbeitung von Dateien und Zeilen. Für Dateien durchläuft man ein Muster: `for f in /tmp/t11/*.sh; do ...; done`. Dabei lauern zwei Fallen. Findet das Muster keine Datei, bleibt es unverändert als Text stehen, und die Schleife läuft einmal mit dem Wort `*.nix`. Auf dem Testsystem gab die Schleife `for f in *.nix; do echo "[$f]"; done` tatsächlich `[*.nix]` aus. Mit der Einstellung `shopt -s nullglob` verschwindet nicht passendes Muster, die Schleife läuft dann nullmal. Die zweite Falle sind Leerzeichen in Dateinamen: Man schreibt `"$f"` in Anführungszeichen. Zeilen einer Datei liest man mit `while read`:

```bash
$ cat p.csv
anna;Wien
ben;Graz
$ while IFS=';' read -r name ort; do echo "$name wohnt in $ort"; done < p.csv
anna wohnt in Wien
ben wohnt in Graz
$ c=0 ; printf 'a\nb\n' | while read -r l; do c=$((c+1)); done ; echo "c=$c"
c=0
$ c=0 ; while read -r l; do c=$((c+1)); done < <(printf 'a\nb\n') ; echo "c=$c"
c=2
```

Die erste Schleife liest zeilenweise aus der Datei `p.csv` (Umleitung mit `<` am Ende). Die Variable `IFS` (Internal Field Separator) bestimmt, an welchem Zeichen `read` die Zeile teilt; hier das Semikolon, sodass `name` und `ort` befüllt werden. `-r` verhindert die Sonderbehandlung von Backslashes. Das zweite Beispiel enthüllt eine berüchtigte Eigenschaft: In einer *Pipeline* läuft die Schleife in einer eigenen Unterumgebung, sodass der Zähler `c` danach noch 0 ist. Wer das Ergebnis braucht, speist die Schleife stattdessen über eine *Prozesssubstitution* (`< <(befehl)`, drittes Beispiel) oder eine Umleitung, dann läuft sie in der aktuellen Shell, und der Zähler steht korrekt bei 2.

Zusätzlich kennt Bash *Arrays*, also Listen von Werten: `arr=(eins "zwei drei" vier)` legt sie an, `"${arr[@]}"` liefert alle Elemente (jedes als eigenes Wort), `${#arr[@]}` die Anzahl, `${arr[1]}` das zweite Element (Zählung beginnt bei 0). Auf dem Testsystem ergab die Schleife `for e in "${arr[@]}"` die drei Elemente korrekt getrennt, auch das mit Leerzeichen.

### Typische Fehler und Stolperfallen.

Falsch: `for f in $(ls)`; das zerlegt Namen mit Leerzeichen. Richtig: `for f in *`. Falsch: das Muster ohne Treffer nicht zu bedenken. Falsch: Variablen in einer Pipeline-Schleife zu setzen und später zu erwarten. Falsch: Endlosschleifen ohne Abbruchbedingung, besonders bei `while true`; ohne `sleep` verbrauchen sie die ganze CPU. Falsch: `while read` ohne `-r` und ohne `IFS=` bei Zeilen mit führenden Leerzeichen oder Backslashes.

### Praxisbezug.

Schleifen verarbeiten mehrere Server, Dateien oder Benutzer in einem Rutsch: Alle Logdateien eines Tages komprimieren, alle Hosts aus einer Liste per `ping` prüfen, Benutzer aus einer CSV-Datei anlegen. Die Kombination `while read` über eine Eingabedatei ist eines der häufigsten Muster überhaupt.

## 11.5 Exit Codes im Skript

Jeder Befehl meldet nach seinem Ende einen *Exit Code* (Rückgabewert): 0 für Erfolg, 1 bis 255 für Fehler. Der Code des zuletzt ausgeführten Befehls steht in der Variablen `$?` (Abschnitt 3.7). Ein Skript gibt mit `exit n` einen eigenen Wert zurück; ohne `exit` ist es der Code des letzten Befehls. Aus den Codes entsteht die Fehlerbehandlung in Skripten und die Verständigung mit der Umgebung: Cron, Monitoring und andere Skripte werten sie aus, um zu entscheiden, ob alles gut ging. Das ist der Sinn von *Rückgabewerten für Automation*.

Gängige Konvention: 0 Erfolg, 1 allgemeiner Fehler, 2 falscher Aufruf (zum Beispiel fehlendes Argument), höhere Zahlen für spezielle Fehler, die man dokumentiert. Die Werte ab 126 haben feste Bedeutungen: 126 (Befehl nicht ausführbar), 127 (nicht gefunden), 128 plus Signalnummer (durch Signal beendet; `137` nach `SIGKILL`, Abschnitt 8.2). Einfache Wirkung haben `||` und `&&`: `befehl || { echo "Fehler" >&2; exit 1; }` bricht nach einem Fehlschlag ab, `mkdir ziel && cd ziel` geht nur nach Erfolg weiter. Die Negation `!` kehrt das Ergebnis um.

Als Automatik gibt es die Shell-Option `set -e` (*errexit*): Die Shell beendet das Skript, sobald ein Befehl mit einem Fehlercode scheitert. Das ist verlockend, aber *tückisch*. Laut dem GNU-Bash-Handbuch (abgerufen am 24.10.2026) greift `-e` *nicht* bei Befehlen in der Bedingung einer `if`- oder `while`-Anweisung, bei Befehlen in einer `&&`- oder `||`-Liste außer dem letzten, bei negierten Befehlen und bei allen Befehlen einer Pipeline außer dem letzten (abhängig von `pipefail`). Das Handbuch warnt außerdem, dass die Option in zusammengesetzten Befehlen und Funktionen, in denen sie ignoriert wird, ganz wirkungslos ist und dass Unterumgebungen vorzeitig enden können. Das Verhalten ist also schwer vorherzusagen. Die folgenden Läufe auf dem Testsystem veranschaulichen es.

```bash
#!/bin/bash
# e1.sh - set -e bricht beim ersten Fehler ab
set -e
echo "start"
ls /nichtda
echo "wird nicht erreicht"
```

```text
start
ls: cannot access '/nichtda': No such file or directory
rc=2
```

Das Skript beendet sich nach dem fehlgeschlagenen `ls` mit dessen Code 2; die letzte Zeile läuft nicht. Das ist der gewünschte Fall. Ein Skript, das `set -e` nutzt, kann aber an Stellen abbrechen, an denen man es nicht erwartet:

```bash
$ bash -c 'set -e; z=0; ((z++)); echo "nach ++ erreicht"' ; echo "rc=$?"
rc=1
$ bash -c 'set -e; z=0; z=$((z+1)); echo "z=$z erreicht"'
z=1 erreicht
$ cat e3.sh
#!/bin/bash
set -e
if ls /nichtda 2>/dev/null; then echo ja; else echo "nein, aber weiter"; fi
ls /nichtda 2>/dev/null || echo "Fehler abgefangen"
echo "ende"
$ bash e3.sh
nein, aber weiter
Fehler abgefangen
ende
```

Im ersten Beispiel bricht das Skript ab, obwohl nichts „schiefging“: Der Ausdruck `((z++))` liefert bei `z=0` den alten Wert 0 und gilt damit als „falsch“ (Exit Code 1), was `set -e` als Fehler wertet. Die Variante mit `z=$((z+1))` liefert immer Erfolg. Im dritten Skript greift `set -e` wie dokumentiert nicht in der `if`-Bedingung und nicht in der `||`-Liste, und das Skript läuft bis zum Ende. Auch `grep -q` bricht ein `set -e`-Skript ab, wenn es nichts findet: Auf dem Testsystem endete ein Skript nach der Zeile `grep -q xyz /etc/hostname` mit Exit Code 1, ohne die folgenden Zeilen auszuführen; das `grep` „fand nichts“, was in einer Prüfung der Normalfall sein kann.

Zwei weitere Optionen ergänzen `set -e` sinnvoll. `set -u` lässt Zugriffe auf nicht gesetzte Variablen zum Fehler werden (auf dem Testsystem: `unbound variable` und Abbruch, ohne die Option stand dort ein leerer Wert), was Tippfehler in Variablennamen aufdeckt. `set -o pipefail` sorgt dafür, dass eine Pipeline fehlschlägt, wenn *irgendein* Glied fehlschlägt; ohne die Option zählt nur der letzte Befehl (so das Handbuch). Auf dem Testsystem lieferte `ls /nichtda | wc -l` ohne `pipefail` den Code 0 (nur `wc` zählt) und mit `pipefail` den Code 2. Die gebräuchliche Kombination heißt `set -euo pipefail`. Sie ist nützlich, aber kein Allheilmittel: Wer sich auf sie verlässt, ohne die Ausnahmen zu kennen, wird überrascht. Deshalb ist ein gezieltes Prüfen der wichtigen Befehle (`befehl || exit 1`) oft besser, besonders bei Anfängerskripten.

Zum sauberen Aufräumen dient `trap`: Der Befehl führt einen Handler aus, wenn ein Signal eintrifft oder das Skript endet. Mit dem Pseudosignal `EXIT` läuft der Handler bei *jedem* Ende, auch nach einem Fehler oder `exit`.

```bash
#!/bin/bash
# t.sh - temporaere Dateien werden immer aufgeraeumt
set -u
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
echo "Arbeitsverzeichnis: $(basename "$tmp" | cut -c1-4)..."
echo daten > "$tmp/a"
ls "$tmp"
exit 3
```

Das Skript legt mit `mktemp -d` ein eindeutiges temporäres Verzeichnis an, richtet den Handler ein und endet absichtlich mit `exit 3`. Der Lauf auf dem Testsystem zeigte die Ausgabe, den Exit Code 3 und anschließend kein verbliebenes temporäres Verzeichnis. Der Handler löschte es trotz des Fehlercodes. Wichtig: Bei `SIGKILL` läuft kein Handler (Abschnitt 8.2).

### Typische Fehler und Stolperfallen.

Falsch: `set -e` blind zu setzen und überall Erfolg zu erwarten. Falsch: den Exit Code nicht an den Aufrufer weiterzugeben: Ein Skript, das Fehler meldet, aber mit 0 endet, täuscht Cron und Monitoring. Falsch: nach einem Fehler ohne `exit` weiterzumachen, sodass folgende Befehle auf einem kaputten Zustand arbeiten. Falsch: `$?` erst nach weiteren Befehlen auszuwerten. Falsch: Aufräumcode nur am Skriptende zu schreiben; bei einem Abbruch läuft er nicht. Richtig: `trap ... EXIT`.

### Praxisbezug.

Cron und Monitoring prüfen den Exit Code. Ein Backup-Skript, das Fehler erkennt und mit Code 1 endet, löst eine Benachrichtigung aus; eines, das immer 0 liefert, verbirgt den Ausfall bis zum Ernstfall (Abschnitt 12.5).

> **Merke**
>
> Exit Code 0 = Erfolg. Eigene Codes mit `exit n`, dokumentiert: 1 Fehler, 2 Aufruf. `set -u` und `set -o pipefail` sind meist hilfreich; `set -e` hat viele Ausnahmen und überrascht. Aufräumen mit `trap ... EXIT`.

## 11.6 Funktionen

Wenn dieselbe Folge von Befehlen mehrmals vorkommt, fasst man sie zu einer *Funktion* zusammen. Eine Funktion hat einen Namen, wird mit `name() { ... }` definiert und danach wie ein Befehl aufgerufen, auch mit Argumenten, die sie als `$1`, `$2` und so weiter erhält (nicht zu verwechseln mit denen des Skripts). Funktionen machen Skripte lesbar, vermeiden Wiederholung und erleichtern Änderungen, denn man ändert die Logik an einer Stelle.

Funktionen geben ihr Ergebnis auf zwei Wegen zurück. Erstens über den *Exit Code* mit `return n` (0 bis 255), was für Ja/Nein-Antworten passt: Eine Funktion, die prüft, ob ein Wert eine Zahl ist, liefert 0 oder 1, und der Aufrufer testet sie in einer `if`-Bedingung. Zweitens über die *Ausgabe*: Die Funktion schreibt das Ergebnis mit `echo` auf die Standardausgabe, und der Aufrufer fängt es mit `$(...)` ab. Variablen in Funktionen sind standardmäßig *global*, also auch außerhalb sichtbar; mit `local` macht man sie lokal, was Seiteneffekte verhindert und nahezu immer richtig ist.

```bash
#!/bin/bash
# f.sh - Funktionen: Rueckgabe, local, Log auf stderr
log() { printf '%s [%s] %s\n' "$(date +%T)" "$1" "$2" >&2; }
quadrat() { echo $(( $1 * $1 )); }
ist_zahl() { [[ "$1" =~ ^[0-9]+$ ]]; }
zaehle() { local n=0; for x in "$@"; do n=$((n+1)); done; echo "$n"; }
x=global
test_scope() { local x=lokal; echo "in Funktion: $x"; }
fehler() { echo "Fehler: $*" >&2; return 3; }

test_scope; echo "danach: $x"
echo "7 zum Quadrat: $(quadrat 7)"
for w in 42 abc 4x; do
    if ist_zahl "$w"; then echo "$w ist Zahl"; else echo "$w keine Zahl"; fi
done
log INFO "Meldung auf stderr"
echo "Anzahl: $(zaehle a b c)"
fehler "kaputt" 2>/dev/null; echo "rc=$?"
```

```text
in Funktion: lokal
danach: global
7 zum Quadrat: 49
42 ist Zahl
abc keine Zahl
4x keine Zahl
Anzahl: 3
rc=3
```

Die Ausgabe (der Logeintrag auf `stderr` ist mit `2>/dev/null` nicht aufgeführt, im Lauf auf dem Testsystem erschien er mit Uhrzeit) gehört zu einem Lauf auf dem Testsystem. Die Funktion `log` schreibt eine Meldung mit Uhrzeit und Stufe auf `stderr`. `quadrat` gibt ihr Ergebnis per `echo` zurück, und `$(quadrat 7)` fängt es ab. `ist_zahl` besteht nur aus einem Test; der Exit Code der Funktion ist der Exit Code des letzten Befehls, hier des `[[ ]]`, und dient als Rückgabewert. `zaehle` nutzt eine lokale Variable und die Argumente der Funktion. Der Test `test_scope` beweist `local`: Innen gilt `lokal`, außen bleibt `global`. Die Funktion `fehler` liefert mit `return 3` einen eigenen Code.

Für Skripte mit Optionen wie `-v` oder `-o ziel` gibt es den Befehl `getopts`, der Optionen sauber auswertet. Er wird meist in einer `while`-Schleife aufgerufen; `OPTARG` enthält das Argument einer Option, `OPTIND` die Position des ersten Nicht-Options-Arguments, das man mit `shift` freilegt.

```bash
#!/bin/bash
# g.sh - Optionen mit getopts
verbose=0; ziel="."
while getopts "vo:h" opt; do
    case $opt in
        v) verbose=1 ;;
        o) ziel="$OPTARG" ;;
        h) echo "Aufruf: $0 [-v] [-o ziel] datei..."; exit 0 ;;
        *) echo "Aufruf: $0 [-v] [-o ziel] datei..." >&2; exit 2 ;;
    esac
done
shift $((OPTIND-1))
echo "verbose=$verbose ziel=$ziel Rest: $*"
```

Die Optionszeichenfolge `"vo:h"` sagt: `-v` und `-h` sind Schalter, `-o` erwartet ein Argument (der Doppelpunkt). Die `case`-Anweisung behandelt jede Option, ein unbekanntes Zeichen landet im Zweig `*)`. Auf dem Testsystem ergab `./g.sh -v -o /tmp a.txt b.txt` die Ausgabe `verbose=1 ziel=/tmp Rest: a.txt b.txt`, und `./g.sh -x` meldete `illegal option -- x` mit der Aufrufhilfe und Exit Code 2.

Größere Skripte gliedert man in eine `main`-Funktion, die am Ende aufgerufen wird: `main "$@"`. Das macht den Ablauf lesbar, denn die Funktionen stehen oben und der Hauptablauf an einer Stelle unten. Gemeinsam genutzte Funktionen legt man in eine Bibliotheksdatei und lädt sie mit `source datei.sh` (kurz `. datei.sh`).

### Typische Fehler und Stolperfallen.

Falsch: Ergebnisse über globale Variablen zurückzugeben. Falsch: `return` mit Text oder Zahlen über 255 zu verwenden; dafür gibt es die Ausgabe. Falsch: `local` vergessen, sodass Schleifenvariablen oder Zähler zufällig mit globalen kollidieren. Falsch: Funktionen aufzurufen, bevor sie definiert sind (in Skripten wird von oben nach unten gelesen). Falsch: in einer per `$(...)` abgefangenen Funktion Log-Meldungen auf die Standardausgabe zu schreiben; sie vermischen sich dann mit dem Ergebnis. Deshalb gehen Logs nach `stderr`.

### Praxisbezug.

In echten Skripten stecken meist Funktionen wie `log`, `fehler`, `pruefe_voraussetzungen`, `sichere`. Wer sie einmal sauber schreibt, nutzt sie in vielen Skripten. Bei Skripten für Cron oder Teams ist `getopts` das Mittel, um sie ohne Änderung am Code für verschiedene Fälle einzusetzen.

## 11.7 Einfache Automation

Die bisherigen Bausteine reichen für nützliche Automatisierung. Dieser Abschnitt baut zwei typische Skripte und kombiniert sie mit Cron: ein *Sicherungsskript* und ein *Berichtsskript*. Beide folgen den Regeln der vorangegangenen Abschnitte: Parameter prüfen, Fehler melden, passenden Exit Code zurückgeben, aufräumen.

**Das Sicherungsskript** archiviert ein Verzeichnis in einer datierten Datei, prüft, ob das Archiv lesbar ist, und löscht alte Sicherungen, sodass nur die neuesten erhalten bleiben (Rotation). Es nutzt `tar` (Abschnitt 4.7).

```bash
#!/bin/bash
# sicherung.sh - Verzeichnis als datiertes tar.gz sichern, alte Sicherungen aufraeumen
# Aufruf: sicherung.sh QUELLE ZIEL [ANZAHL_BEHALTEN]
set -u
quelle="${1:?Quellverzeichnis angeben}"
ziel="${2:?Zielverzeichnis angeben}"
behalten="${3:-7}"

[ -d "$quelle" ] || { echo "FEHLER: $quelle ist kein Verzeichnis" >&2; exit 2; }
mkdir -p "$ziel" || exit 2

name="$(basename "$quelle")-$(date +%Y-%m-%d_%H%M%S).tar.gz"
if tar -czf "$ziel/$name" -C "$(dirname "$quelle")" "$(basename "$quelle")"; then
    echo "OK: $ziel/$name ($(du -h "$ziel/$name" | cut -f1))"
else
    echo "FEHLER: tar ist fehlgeschlagen" >&2
    rm -f "$ziel/$name"
    exit 1
fi

# Integritaet pruefen: Archiv lesbar?
tar -tzf "$ziel/$name" >/dev/null || { echo "FEHLER: Archiv defekt" >&2; exit 1; }

# Rotation: nur die neuesten $behalten Sicherungen behalten
ls -1t "$ziel"/"$(basename "$quelle")"-*.tar.gz 2>/dev/null | tail -n +"$((behalten+1))" | while read -r alt; do
    echo "loesche alte Sicherung: $alt"
    rm -f -- "$alt"
done
```

Das Skript beginnt mit dem Aufruf in einem Kommentar und liest drei Parameter, von denen zwei Pflicht sind (`${1:?...}`) und einer einen Standardwert hat. Dann prüft es die Voraussetzung (Quelle ist ein Verzeichnis) und legt das Ziel an. Der Archivname enthält Verzeichnisname und Zeitstempel, sodass jede Sicherung eindeutig ist. `tar -C` wechselt vor dem Packen in das Elternverzeichnis, damit im Archiv nur der relative Name steht. Bei einem Fehler löscht das Skript das halbfertige Archiv und beendet mit Code 1; bei Erfolg meldet es Name und Größe. Anschließend wird das Archiv mit `tar -t` testweise gelesen (ein Minimaltest für Integrität; echte Sicherheit bringt erst ein Rücksicherungstest, Abschnitt 12.5). Die Rotation sortiert die vorhandenen Archive nach Änderungszeit (`ls -1t`, neueste zuerst), überspringt mit `tail -n +N` die ersten `behalten` und löscht den Rest; `rm -f --` schützt vor Dateinamen, die mit einem Bindestrich beginnen. Der Lauf auf dem Testsystem mit drei Aufrufen und `behalten=2` zeigte dreimal `OK:` und beim dritten Mal `loesche alte Sicherung: ...`, übrig blieben die zwei neuesten Archive. Ein Aufruf mit nicht vorhandenem Quellverzeichnis lieferte die Fehlermeldung und Exit Code 2, ein Aufruf ohne Argumente die Meldung `Quellverzeichnis angeben` und Exit Code 1.

**Das Berichtsskript** sammelt Betriebsdaten und meldet, wenn ein Schwellwert überschritten ist. Es zeigt, wie man aus vorhandenen Werkzeugen einen Bericht baut.

```bash
#!/bin/bash
# bericht.sh - kurzer Systembericht; Parameter: Schwelle in Prozent (Standard 80)
set -u
schwelle="${1:-80}"
status=0

echo "Bericht fuer $(hostname) am $(date '+%F %T')"
echo "Laufzeit: $(uptime -p)"
echo "Last:     $(cut -d' ' -f1-3 /proc/loadavg)"
echo
echo "Dateisysteme (Belegung ab ${schwelle} % wird markiert):"
df -P -x tmpfs -x devtmpfs | tail -n +2 | while read -r fs gr belegt frei prozent mount; do
    p="${prozent%\%}"
    if [ "$p" -ge "$schwelle" ]; then marke="WARNUNG"; else marke="ok"; fi
    printf '  %-8s %4s%%  %s\n' "$marke" "$p" "$mount"
done
anzahl=$(df -P -x tmpfs -x devtmpfs | awk -v s="$schwelle" 'NR>1 {gsub("%","",$5); if ($5+0 >= s) n++} END {print n+0}')
[ "$anzahl" -gt 0 ] && status=1
echo
echo "Groesste 3 Eintraege unter /var/log:"
du -s /var/log/* 2>/dev/null | sort -rn | head -3 | awk '{printf "  %8d KiB  %s\n", $1, $2}'
exit "$status"
```

Das Skript gibt zuerst Kopfdaten aus. Dann liest eine `while`-Schleife die Zeilen von `df -P` (das Ausgabeformat ist durch `-P` stabil) in benannte Variablen. Die Belegung kommt mit einem Prozentzeichen (`85%`), das `${prozent%\%}` abschneidet, damit man numerisch vergleichen kann. Eine `if`-Anweisung markiert Überschreitungen. Weil die Schleife in einer Pipeline läuft und keine Variable nach außen setzen kann (Abschnitt 11.4), zählt eine zweite Abfrage mit `awk` die Überschreitungen, und danach setzt das Skript den Status. Zum Schluss listet es die größten Einträge in `/var/log` auf. Der Exit Code ist 1, wenn mindestens ein Dateisystem die Schwelle erreicht hat, sonst 0. Ein Lauf auf dem Testsystem (Ausschnitt, die Einhängepunkte stammen aus der Testumgebung):

```text
Bericht fuer vm am 2026-10-24 23:27:20
Laufzeit: up 51 minutes
Last:     0.09 0.14 0.14

Dateisysteme (Belegung ab 80 % wird markiert):
  ok         29%  /
  WARNUNG    92%  /opt/claude-code
  ...

Groesste 3 Eintraege unter /var/log:
       692 KiB  /var/log/dpkg.log
       412 KiB  /var/log/apt
        60 KiB  /var/log/bootstrap.log
```

Das Skript endete hier mit Exit Code 1, weil eines der Dateisysteme der Testumgebung zu 92 % belegt war. Das ist genau das gewünschte Verhalten: Der Rückgabewert verrät dem Aufrufer, dass etwas auffällt.

**Zusammenspiel mit Cron.** Beide Skripte lassen sich mit Cron regelmäßig starten (Abschnitt 8.8). Vorher ist *unbedingt* von Hand zu testen. In Cron gelten besondere Regeln: Die Umgebung ist minimal (Abschnitt 8.8), deshalb verwendet man in der crontab *absolute Pfade* und setzt in Skripten wichtige Variablen selbst; die Ausgabe leitet man in eine Logdatei oder man lässt Cron sie per Mail zustellen; das Prozentzeichen muss in der crontab mit Backslash geschützt werden. Ein vollständiger Eintrag lautet zum Beispiel:

```bash
# crontab -e  (als der Benutzer, der die Sicherung durchfuehren darf)
MAILTO=admin@example.org
30 2 * * *  /usr/local/bin/sicherung.sh /srv/daten /srv/backup 14 >> /var/log/sicherung.log 2>&1
0 7 * * 1-5 /usr/local/bin/bericht.sh 85 | mail -s "Tagesbericht" admin@example.org
```

Die erste Zeile startet die Sicherung täglich um 02:30 Uhr, behält 14 Stände und hängt Ausgaben und Fehler an die Logdatei an (Abschnitt 6.2). Die zweite sendet werktags um 07:00 Uhr den Bericht per Mail (das Programm `mail` muss installiert und ein Mailsystem eingerichtet sein; `example.org` ist eine reservierte Beispieldomain). Bei beiden hängt die Wirkung an den Exit Codes und an der Protokollierung. Ein Skript, das nur läuft, wenn niemand hinsieht, braucht mindestens eine Stelle, an der ein Fehler *auffällt*: Mail, Monitoring-Check oder eine Auswertung der Logdatei. Überschneidungen vermeidet man mit `flock` (Abschnitt 8.8).

### Typische Fehler und Stolperfallen.

Falsch: ein Skript nie von Hand und nie mit Fehlerfällen getestet in Cron zu geben. Falsch: relative Pfade und Programme ohne Pfad in Cron-Skripten. Falsch: keine Protokollierung und keine Benachrichtigung: Der Ausfall wird erst bemerkt, wenn man die Sicherung braucht. Falsch: das Skript ohne Prüfung der Voraussetzungen (Platz, Zielverzeichnis) laufen zu lassen. Falsch: eine Rotation, die versehentlich alles löscht; testen Sie sie zuerst mit `echo` statt `rm`. Falsch: Skripte mit Passwörtern im Klartext in einem lesbaren Verzeichnis (Abschnitt 10.8).

### Praxisbezug.

Mit wenigen Dutzend Zeilen lässt sich vieles automatisieren: Sicherungen, Aufräumen alter Dateien, Zertifikatsprüfungen, Berichte. Der Weg zu professioneller Automatisierung führt über dieselben Prinzipien: wiederholbar, idempotent (mehrfaches Ausführen schadet nicht), protokolliert, mit klaren Fehlercodes und unter Versionsverwaltung.

## 11.8 IaC-Ausblick

Ein Skript automatisiert die Arbeit *eines* Rechners. Sobald viele Server gleich konfiguriert sein sollen, stößt es an Grenzen: Man müsste es überall ausführen, auf unterschiedlichen Ausgangszuständen, und es würde bei einem zweiten Lauf unter Umständen Dinge doppelt tun. Hier setzt *Konfigurationsmanagement* an, und *Infrastructure as Code* (IaC) weitet den Gedanken aus: Infrastruktur wird nicht mehr von Hand eingerichtet, sondern in Textdateien beschrieben, die man versioniert, prüft, wiederholt anwendet und gemeinsam bearbeitet. Das Ergebnis ist reproduzierbar: Der gleiche Code erzeugt denselben Zustand, und Änderungen sind nachvollziehbar.

Zwei Konzepte sind für das Verständnis zentral. *Deklarativ* bedeutet: Man beschreibt den *gewünschten Endzustand* („Paket nginx ist installiert, Dienst läuft“), nicht die Schritte dorthin; das Werkzeug ermittelt selbst, was zu tun ist. Dem steht *imperativ* gegenüber, das ein Shell-Skript ist: Man beschreibt jeden Schritt („installiere, kopiere, starte“). *Idempotenz* bedeutet: Das mehrfache Anwenden derselben Beschreibung führt zum gleichen Ergebnis; ist der Zielzustand schon erreicht, passiert nichts. Ein Skript mit `echo "zeile" >> datei` ist nicht idempotent, denn jeder Lauf hängt eine weitere Zeile an; ein idempotentes Skript prüft vorher, ob die Zeile schon da ist (`grep -qxF "zeile" datei || echo "zeile" >> datei`).

> **Ergänzung aus der Nachrecherche**
>
> Stand der Abfrage 24.10.2026, Aussagen nach den abgerufenen Seiten: Die Einführung in **Ansible** (Dokumentation, abgerufen über einen Mirror der Seite docs.w3cub.com) beschreibt eine „agentenlose“ Architektur, die ohne zusätzliche Software auf den verwalteten Rechnern auskommt, und nennt, dass sie über SSH mit den vorhandenen Zugangsdaten des Betriebssystems arbeitet. Playbooks sind in YAML geschrieben, „wie Dokumentation lesbar“. Zur Idempotenz: Befindet sich das System im beschriebenen Zustand, ändert Ansible nichts, auch wenn das Playbook mehrfach läuft. Die Einführung zu **Terraform** von HashiCorp (Tutorial „What is Infrastructure as Code with Terraform?“) bezeichnet die Konfigurationssprache als deklarativ und nennt den Ablauf: Umfang bestimmen, Konfiguration schreiben, initialisieren, planen (Vorschau der nötigen Änderungen) und anwenden. Terraform führt den Ist-Zustand in einer *State-Datei*, die laut Seite als „Quelle der Wahrheit“ für die Umgebung dient. Diese Beschreibungen sind Herstellerangaben; für Linux Essentials genügt es, die Konzepte einzuordnen.

Die Arbeitsteilung lässt sich grob so einordnen: *Ansible* konfiguriert vorhandene Rechner (Pakete, Dateien, Dienste, Benutzer), *Terraform* legt Infrastruktur an (virtuelle Maschinen, Netze, Speicher bei Cloud-Anbietern). In der Praxis arbeiten beide oft zusammen: Terraform erzeugt die Server, Ansible konfiguriert sie. Verwandte Werkzeuge sind Puppet, Chef und Salt (Konfigurationsmanagement) sowie CloudFormation und Pulumi (Infrastruktur). Für Container gibt es Dockerfiles und Kubernetes-Manifeste, die denselben deklarativen Gedanken verfolgen.

Ein kleines Beispiel verdeutlicht den Unterschied. Das folgende Playbook (Beispiel, nicht auf dem Testsystem ausgeführt) beschreibt den Zielzustand „Paket vorhanden, Dienst läuft und ist aktiviert“.

```bash
# webserver.yml  (Beispiel; nicht ausgefuehrt)
- name: Webserver einrichten
  hosts: webserver
  become: true
  tasks:
    - name: nginx installieren
      ansible.builtin.package:
        name: nginx
        state: present
    - name: nginx starten und aktivieren
      ansible.builtin.service:
        name: nginx
        state: started
        enabled: true
```

Das Playbook nennt die Zielgruppe der Rechner (`hosts`, aus einem *Inventar*, einer Liste der verwalteten Server), erlaubt Administratorrechte (`become`) und listet *Tasks*. Jede Task nutzt ein *Modul* (`package`, `service`) und beschreibt den gewünschten Zustand: `state: present` (Paket installiert), `state: started` (Dienst läuft), `enabled: true` (Autostart, Abschnitt 8.5). Läuft das Playbook zum zweiten Mal, meldet Ansible, dass nichts zu ändern war. Das Gegenstück als Shell-Skript wäre `apt install -y nginx && systemctl enable --now nginx`, was zwar auch wiederholbar funktioniert, aber auf eine Distribution festgelegt ist und keinen Überblick über den Soll-Zustand gibt.

Für den Einstieg in die Praxis bedeutet das: Wer Skripte sauber, idempotent und versioniert schreibt, denkt schon in die richtige Richtung. Wer Konfigurationen von Hand ändert, erzeugt „Schneeflocken-Server“, die jeweils ein wenig anders sind und sich nicht reproduzieren lassen. Die Werkzeuge ersetzen das Verständnis von Linux nicht, sondern setzen es voraus: Ein Ansible-Task, der ein Paket installiert, tut dasselbe wie `apt install` (Abschnitt 7.2), und ein Fehler im Dienst wird wie gewohnt mit `systemctl` und `journalctl` gesucht (Abschnitt 8.4 und 8.6).

### Typische Fehler und Stolperfallen.

Falsch: Konfigurationsmanagement mit Skripten zu verwechseln, die bei jedem Lauf blind dieselben Befehle wiederholen. Falsch: manuell Änderungen an einem per Code verwalteten Server vorzunehmen; der nächste Lauf überschreibt sie oder verwirrt den Zustand. Falsch: Geheimnisse (Passwörter, Schlüssel) im Klartext im Code zu speichern (Abschnitt 10.8). Falsch: Änderungen ohne Vorschau und Test auf Produktivsystemen anzuwenden; Terraform bietet dafür den Planschritt. Falsch: IaC-Werkzeuge einzusetzen, bevor die Grundlagen (Pakete, Dienste, Rechte) sitzen.

### Praxisbezug.

In modernen Betrieben ist IaC Standard: Neue Server entstehen aus Code, Änderungen laufen durch Prüfung und Versionsverwaltung, und der gesamte Aufbau lässt sich nach einem Ausfall neu erzeugen. Das ist zugleich die beste Notfallvorsorge, weil die Wiederherstellung nicht auf Erinnerung beruht (Abschnitt 12.7). Für Linux Essentials sind die Begriffe deklarativ, idempotent und Infrastructure as Code sowie die Rolle von Ansible und Terraform Prüfungs- und Gesprächswissen.

## Übungsaufgaben zu Modul 11

**Aufgabe 1.** Erklären Sie die Aufgabe der Shebang-Zeile und nennen Sie zwei Gründe, warum `./skript.sh` mit „Permission denied“ oder „required file not found“ scheitern kann.

**Aufgabe 2.** Welche Ausgabe erzeugt `ls $datei` mit `datei="mein bericht.txt"`, und wie verhindern Sie das Problem? Erklären Sie den Unterschied zwischen `"$@"` und `$*`.

**Aufgabe 3.** Erklären Sie, warum `if` den Wert 0 als „wahr“ ansieht, und warum `[ $x = a ]` bei leerem `x` einen Fehler erzeugt.

**Aufgabe 4.** Praktisch: Schreiben Sie ein Skript `gruss.sh`, das mit dem ersten Parameter als Name grüßt (Standard „Welt“) und bei mehr als einem Parameter eine Fehlermeldung auf `stderr` ausgibt und mit Exit Code 2 endet.

**Aufgabe 5.** Praktisch: Schreiben Sie ein Skript, das alle Dateien mit Endung `.log` im aktuellen Verzeichnis durchläuft und für jede die Zeilenzahl ausgibt. Das Skript soll auch funktionieren, wenn es keine solchen Dateien gibt oder Namen Leerzeichen enthalten.

**Aufgabe 6.** Praktisch: Schreiben Sie eine Funktion `ist_port`, die prüft, ob ihr Argument eine Zahl zwischen 1 und 65535 ist (Exit Code 0 oder 1), und testen Sie sie mit den Werten `22`, `0`, `70000` und `abc`.

**Aufgabe 7.** Erklären Sie anhand von `((z++))` bei `z=0`, warum `set -e` überraschend abbrechen kann, und nennen Sie zwei Zusatzoptionen, die man gemeinsam damit verwendet. Was bewirkt `trap 'rm -rf "$tmp"' EXIT`?

**Aufgabe 8.** Praktisch und anspruchsvoll: Schreiben Sie ein Skript `loeschen.sh`, das Dateien in einem Verzeichnis löscht, die älter als N Tage sind. Parameter: Verzeichnis, Tage, Option `-n` (nur anzeigen, nichts löschen). Das Skript muss die Eingaben prüfen, Fehler melden, die Zahl der betroffenen Dateien ausgeben und einen passenden Exit Code liefern. Erklären Sie außerdem, wie Sie es täglich um 03:15 Uhr mit Cron starten.

## Lösungen zu Modul 11

**Lösung 1.** Die Shebang-Zeile nennt den Interpreter, mit dem der Kernel das Skript ausführt. „Permission denied“: Das Ausführrecht fehlt (`chmod +x`). „Required file not found“: Der in der Shebang-Zeile genannte Interpreter existiert nicht, zum Beispiel wegen Windows-Zeilenenden (CR hinter dem Interpreternamen) oder eines falschen Pfades.

**Lösung 2.** Es entsteht `ls mein bericht.txt`, also zwei Argumente, die nicht existieren. Abhilfe: `ls "$datei"`. `"$@"` reicht jedes Argument einzeln und mit seinen Leerzeichen weiter, `$*` fasst alle zu einem Wort zusammen beziehungsweise zerlegt sie an Leerzeichen neu.

**Lösung 3.** Der Exit Code 0 bedeutet Erfolg, alle anderen Werte Fehler; `if` wertet daher den Erfolg eines Befehls als „wahr“. Bei leerem `x` wird `[ $x = a ]` zu `[ = a ]`, dem der linke Operand fehlt (Meldung „unary operator expected“); mit `[ "$x" = a ]` steht ein leerer String als Operand.

**Lösung 4.** Eine mögliche Lösung:

```bash
#!/bin/bash
# gruss.sh - Aufruf: gruss.sh [NAME]
if [ "$#" -gt 1 ]; then
    echo "Aufruf: $0 [NAME]" >&2
    exit 2
fi
name="${1:-Welt}"
echo "Hallo, $name!"
```

Der Test `$#` zählt die Argumente; bei mehr als einem endet das Skript mit der Fehlermeldung auf `stderr` und Exit Code 2. Sonst greift der Standardwert.

**Lösung 5.** Eine mögliche Lösung:

```bash
#!/bin/bash
shopt -s nullglob
for f in *.log; do
    printf '%s: %s Zeilen\n' "$f" "$(wc -l < "$f")"
done
```

Mit `nullglob` läuft die Schleife nullmal, wenn kein `.log` existiert; ohne die Einstellung würde sie einmal mit dem Wort `*.log` laufen. Die Anführungszeichen um `"$f"` bewahren Namen mit Leerzeichen, und `wc -l < "$f"` gibt nur die Zahl aus.

**Lösung 6.** Eine mögliche Lösung:

```bash
ist_port() {
    [[ "$1" =~ ^[0-9]+$ ]] && [ "$1" -ge 1 ] && [ "$1" -le 65535 ]
}
for p in 22 0 70000 abc; do
    if ist_port "$p"; then echo "$p: gueltig"; else echo "$p: ungueltig"; fi
done
```

Die Prüfung auf reine Ziffern kommt zuerst, damit der numerische Vergleich bei `abc` gar nicht erst erfolgt. Ergebnis: 22 gültig, 0, 70000 und `abc` ungültig. Der Exit Code der Funktion ist der des letzten ausgeführten Tests.

**Lösung 7.** `((z++))` liefert bei `z=0` den alten Wert 0 als Ergebnis, ein arithmetischer Ausdruck mit Wert 0 gilt als „falsch“ (Exit Code 1), und `set -e` wertet das als Fehler. Sinnvolle Ergänzungen sind `set -u` (nicht gesetzte Variablen als Fehler) und `set -o pipefail` (Fehler in Pipelines erkennen). `trap 'rm -rf "$tmp"' EXIT` führt das Löschen des temporären Verzeichnisses bei jedem Ende des Skripts aus, auch nach Fehlern und `exit`, nicht aber bei `SIGKILL`.

**Lösung 8.** Eine mögliche Lösung:

```bash
#!/bin/bash
# loeschen.sh - Aufruf: loeschen.sh [-n] VERZEICHNIS TAGE
set -u
nur_anzeigen=0
if [ "${1:-}" = "-n" ]; then nur_anzeigen=1; shift; fi
verz="${1:?Verzeichnis angeben}"
tage="${2:?Tage angeben}"
[ -d "$verz" ] || { echo "FEHLER: $verz ist kein Verzeichnis" >&2; exit 2; }
[[ "$tage" =~ ^[0-9]+$ ]] || { echo "FEHLER: Tage muss eine Zahl sein" >&2; exit 2; }

anzahl=0
while IFS= read -r -d '' datei; do
    anzahl=$((anzahl+1))
    if [ "$nur_anzeigen" -eq 1 ]; then
        echo "wuerde loeschen: $datei"
    else
        rm -f -- "$datei" || { echo "FEHLER: $datei" >&2; exit 1; }
    fi
done < <(find "$verz" -maxdepth 1 -type f -mtime +"$tage" -print0)
echo "$anzahl Datei(en) betroffen"
```

Der Test auf `-n` schaltet den Probelauf ein. Beide Parameter sind Pflicht, Verzeichnis und Zahl werden geprüft. `find -print0` und `read -d ''` trennen Namen am Nullbyte, sodass Leerzeichen und sogar Zeilenumbrüche in Dateinamen kein Problem sind. Die Schleife wird per Prozesssubstitution gespeist, damit der Zähler `anzahl` erhalten bleibt (Abschnitt 11.4). `-maxdepth 1` beschränkt auf das Verzeichnis selbst; `rm -f --` löscht robust. Der Exit Code ist 0 bei Erfolg, 1 bei einem Löschfehler, 2 bei falschen Parametern. Zum Planen trägt man mit `crontab -e` die Zeile `15 3 * * * /usr/local/bin/loeschen.sh /srv/tmp 30 >> /var/log/loeschen.log 2>&1` ein (absoluter Pfad, Ausgabe in eine Logdatei) und testet vorher immer mit `-n`.
