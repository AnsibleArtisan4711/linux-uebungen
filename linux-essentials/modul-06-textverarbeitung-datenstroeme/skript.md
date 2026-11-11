# Modul 06 - Textverarbeitung und Datenströme

> **Hinweis zu diesem Kapitel:** Das ist das Kapitel des Skripts „Linux Essentials – Lernmodule“, aus der LaTeX-Quelle in Markdown umgewandelt (Text und Listings unverändert, farbige Boxen als Zitatblöcke mit fettem Titel, Aufgaben und Lösungen als fortlaufend nummerierte Absätze). Laut Skript wurden die Beispiele, soweit es in einer Testumgebung möglich war, auf einem Ubuntu-24.04-System mit Bash ausprobiert; systemabhängige Ausgaben (Datum, Benutzernamen, Kernelversionen) sind Beispielausgaben. Für dieses Repository wurden die Listings **nicht erneut ausgeführt**. Befehle, die Daten löschen oder Systembereiche verändern, sind im Text gekennzeichnet; führen Sie sie nur in einer Übungsumgebung (zum Beispiel einer virtuellen Maschine) aus. Übersicht zum Modul: [README](README.md).

**Geplante Dauer:** 8 Stunden, **Priorität:** 2 (1 = höchste)

Unter Linux ist fast alles Text: Konfigurationsdateien, Protokolle, Ausgaben von Befehlen, Skripte. Dahinter steht die Unix-Philosophie, viele kleine Werkzeuge zu bauen, die jeweils eine Sache gut erledigen und deren Ein- und Ausgabe sich beliebig verknüpfen lässt. Dieses Modul zeigt, wie Daten durch die Shell fließen, wie man sie umleitet, filtert, durchsucht, vergleicht und umformt. Wer diese Techniken beherrscht, wertet in Sekunden Protokolle aus, die man sonst mühsam von Hand durchsuchen müsste.

## Lerneinheiten dieses Moduls

| **Nr.** | **Lerneinheit**                            | **Dauer (h)** | **Prio** |
|--------:|:-------------------------------------------|--------------:|---------:|
|     6.1 | Standard-Streams                           |           1,0 |        2 |
|     6.2 | Redirects                                  |           1,0 |        2 |
|     6.3 | Pipes                                      |           1,0 |        2 |
|     6.4 | Textfilter                                 |           1,0 |        2 |
|     6.5 | Reguläre Ausdrücke Basics                  |           1,0 |        2 |
|     6.6 | Dateien vergleichen                        |           1,0 |        2 |
|     6.7 | Texteditoren                               |           1,0 |        2 |
|     6.8 | Daten extrahieren                          |           1,0 |        2 |
|         | **Summe der Lerneinheiten**                |       **8,0** |          |
|         | **Dauer laut Blatt „Lehrplan in Modulen“** |       **8,0** |          |

Als durchgehendes Übungsbeispiel dient eine kleine Zugriffsprotokolldatei `zugriffe.log`, wie ein Webserver sie schreiben könnte. Legen Sie sie in einem Übungsverzeichnis an, damit Sie alle Beispiele nachvollziehen können. Jede Zeile enthält Datum, Uhrzeit, Client-Adresse, Methode, Pfad und Statuscode, getrennt durch Leerzeichen.

```bash
cat > zugriffe.log <<'EOF'
2026-10-24 08:01:12 192.0.2.10 GET /index.html 200
2026-10-24 08:01:15 192.0.2.11 GET /shop 502
2026-10-24 08:02:01 192.0.2.10 POST /login 401
2026-10-24 08:02:05 192.0.2.12 GET /index.html 200
2026-10-24 08:03:44 192.0.2.11 GET /shop 502
2026-10-24 08:04:10 192.0.2.10 POST /login 200
2026-10-24 08:05:00 192.0.2.13 GET /missing 404
EOF
```

Der Befehl nutzt ein sogenanntes *Here-Document*: Alles zwischen `<<'EOF'` und der Zeile `EOF` wird als Eingabe an `cat` übergeben, und die Umleitung `>` schreibt es in die Datei. Die Anführungszeichen um `EOF` verhindern, dass die Shell im Text Variablen oder Befehle auswertet. Die Adressen stammen aus dem für Dokumentation reservierten Bereich `192.0.2.0/24`; es handelt sich um erfundene Beispieldaten.

## 6.1 Standard-Streams

Jedes Programm, das unter Linux läuft, hat drei standardisierte Kommunikationskanäle, die *Standard-Streams*. Ein *Stream* (Datenstrom) ist eine Folge von Bytes, die man nacheinander liest oder schreibt. Der erste Kanal ist die *Standardeingabe* (`stdin`), aus der das Programm Daten liest; sie ist normalerweise mit der Tastatur verbunden. Der zweite ist die *Standardausgabe* (`stdout`), in die es seine Ergebnisse schreibt; sie ist normalerweise mit dem Terminal verbunden. Der dritte ist die *Standardfehlerausgabe* (`stderr`) für Fehlermeldungen und Diagnosen; sie landet standardmäßig ebenfalls im Terminal. Intern werden die Kanäle durch kleine Zahlen angesprochen, die *Dateideskriptoren*: 0 für `stdin`, 1 für `stdout`, 2 für `stderr`. Diese Nummern brauchen wir gleich bei den Umleitungen.

Warum gibt es zwei getrennte Ausgabekanäle? Weil Ergebnis und Fehlermeldung verschiedene Dinge sind. Wenn ein Programm seine Ausgabe an ein anderes weiterreicht, soll dort nur das Ergebnis ankommen und nicht eine Fehlermeldung, die das nächste Programm verwirrt. Im Terminal sehen Sie beide Kanäle gemischt, weil beide dorthin zeigen, technisch bleiben sie aber getrennt. Diese Trennung ist der Kern des Datenflusses in der Shell: Programme sind Filter, die von `stdin` lesen und nach `stdout` schreiben, während Probleme getrennt über `stderr` gemeldet werden.

Das folgende Beispiel macht die Trennung sichtbar. Der Befehl `ls` soll eine vorhandene und eine nicht vorhandene Datei auflisten. Wir leiten die Standardausgabe in eine Datei um und lassen die Fehlermeldungen im Terminal.

```bash
$ ls zugriffe.log nichtda > ausgabe.txt
ls: cannot access 'nichtda': No such file or directory
$ cat ausgabe.txt
zugriffe.log
$ echo $?
2
```

Obwohl `ls` beide Namen verarbeiten sollte, erscheint nur die Fehlermeldung im Terminal, denn nur `stdout` wurde mit `>` in die Datei umgeleitet. Die Datei `ausgabe.txt` enthält den erfolgreichen Teil. Der Exit Code `2` (Abschnitt 3.7) zeigt zusätzlich, dass etwas schiefgegangen ist. Das ist das Normalverhalten und der Grund, warum man Fehler nie in den normalen Datenstrom mischen sollte.

Ein Programm liest von `stdin`, wenn man ihm keine Dateinamen gibt. Das zeigt `cat` ohne Argument: Es wartet auf Tastatureingabe und gibt sie wieder aus, bis Sie `Strg+D` drücken, das ein Dateiende signalisiert. Genauso verhält sich `sort`, `grep` und fast jedes Textwerkzeug; deshalb lassen sie sich in Ketten verbinden, wie der Abschnitt 6.3 zeigt. Zusätzlich gibt es drei besondere Pseudo-Dateien: `/dev/null` verwirft alles, was man hineinschreibt (und liefert beim Lesen sofort das Dateiende), `/dev/stdin`, `/dev/stdout` und `/dev/stderr` stehen für die Kanäle selbst.

### Typische Fehler und Stolperfallen.

Falsch: zu glauben, `>` fange auch Fehlermeldungen ab. Sie erscheinen weiter im Terminal und fehlen in der Datei. Falsch: Fehlermeldungen als Teil der Ergebnisdaten auszuwerten, etwa mit `grep` auf eine Ausgabe, die Fehlertext enthält. Und: Der Exit Code, nicht der Text der Fehlermeldung, ist die verlässliche Information über Erfolg oder Misserfolg (Abschnitt 3.7).

### Praxisbezug.

In Skripten und Cron-Jobs ist die Trennung der Kanäle zentral: Ergebnisse gehen in Dateien oder zur Weiterverarbeitung, Fehler in ein Fehlerprotokoll oder per Mail an den Administrator. Cron sendet bei Ausgaben automatisch eine Nachricht, deshalb leitet man die erwartete, unauffällige Ausgabe um und lässt nur echte Fehler durch (Abschnitt 8.8).

> **Merke**
>
> Drei Kanäle: 0 = stdin (Eingabe), 1 = stdout (Ergebnis), 2 = stderr (Fehler). Im Terminal sehen Sie 1 und 2 gemischt, sie sind aber getrennt umleitbar.

## 6.2 Redirects

Mit *Umleitungen* (Redirects) verbindet die Shell die Kanäle eines Programms mit Dateien statt mit dem Terminal. Das Programm selbst bemerkt davon nichts; die Shell richtet die Verbindung ein, bevor sie es startet. Das Zeichen `>` leitet die Standardausgabe in eine Datei um und *überschreibt* sie, falls sie existiert; `>>` *hängt an* das Ende an. Das Zeichen `<` liest die Standardeingabe aus einer Datei. Mit vorangestellter Nummer wählt man einen bestimmten Kanal: `2>` leitet `stderr` um, `2>>` hängt Fehler an, `1>` entspricht dem einfachen `>`.

Interessant ist die Kombination. Die Schreibweise `2>&1` bedeutet: „Leite Kanal 2 dorthin, wohin Kanal 1 gerade zeigt.“ Damit landen Ergebnis und Fehler zusammen im selben Ziel. Die Reihenfolge ist entscheidend, weil die Shell von links nach rechts arbeitet. Der Aufruf `befehl > datei 2>&1` leitet zuerst `stdout` in die Datei um und verbindet dann `stderr` mit demselben Ziel, sodass beides in der Datei steht. Der Aufruf `befehl 2>&1 > datei` verbindet dagegen zuerst `stderr` mit dem *bisherigen* Ziel von `stdout`, dem Terminal, und leitet erst danach `stdout` um; Fehler bleiben also im Terminal. In der Bash gibt es die Kurzform `&> datei` für beides. Mit `/dev/null` als Ziel verwirft man Ausgaben, etwa `2>/dev/null` für unerwünschte Fehlermeldungen.

```bash
$ ls zugriffe.log nichtda > out.txt 2> err.txt
$ cat out.txt
zugriffe.log
$ cat err.txt
ls: cannot access 'nichtda': No such file or directory

$ ls zugriffe.log nichtda > alles.txt 2>&1
$ cat alles.txt
ls: cannot access 'nichtda': No such file or directory
zugriffe.log

$ ls nichtda 2>&1 > o.txt | tr a-z A-Z
LS: CANNOT ACCESS 'NICHTDA': NO SUCH FILE OR DIRECTORY
$ cat o.txt
$ echo a > f ; echo b > f ; cat f
b
$ echo c >> f ; cat f
b
c
```

Der erste Block trennt Ergebnis und Fehler in zwei Dateien. Im zweiten stehen beide in einer Datei; dass die Fehlermeldung zuerst erscheint, liegt daran, dass `ls` Fehler sofort und die normale Ausgabe erst am Ende des Laufs schreibt, es kann also auf anderen Systemen anders aussehen. Der dritte Block zeigt die falsche Reihenfolge: Hier landet die Fehlermeldung in der Pipe (und wurde von `tr` in Großbuchstaben verwandelt), `o.txt` bleibt leer. Der letzte Block zeigt den Unterschied zwischen Überschreiben und Anhängen: Das zweite `>` löscht den ersten Inhalt, `>>` ergänzt.

Für Eingaben kennt die Shell außer `<` das schon verwendete Here-Document (`<<EOF`) und den *Here-String* (`<<<"Text"`), der einen kurzen Text direkt als Eingabe liefert. Mit `tee` lässt sich ein Strom aufteilen: `tee datei` schreibt die Eingabe in die Datei *und* gibt sie unverändert weiter, etwa `echo hallo | tee t.txt | tr a-z A-Z`. Das ist hilfreich, wenn man Zwischenergebnisse speichern und zugleich weiterverarbeiten möchte; mit `tee -a` hängt es an.

### Typische Fehler und Stolperfallen.

Falsch: `sort datei > datei` in der Hoffnung, die Datei zu sortieren. Die Shell öffnet und leert die Zieldatei, *bevor* `sort` sie liest; Ergebnis ist eine leere Datei (auf dem Testsystem: 0 Byte). Richtig: in eine Zwischendatei schreiben und umbenennen, oder `sort -o datei datei` nutzen, denn `-o` ist genau dafür gedacht. Falsch: unbeabsichtigt mit `>` eine wichtige Datei überschreiben; in der Bash schützt `set -o noclobber` davor, und `>|` erzwingt das Überschreiben dann bewusst. Falsch: `2>&1` vor `> datei` zu schreiben (siehe oben). Und: Mit `sudo befehl > /root/datei` wird nur `befehl` privilegiert; die Umleitung führt die normale Shell aus und scheitert mit „Permission denied“. Richtig: `befehl | sudo tee /root/datei > /dev/null`.

### Praxisbezug.

Skripte schreiben Protokolle mit `>> skript.log 2>&1` an eine Logdatei an, damit nichts verloren geht und jeder Lauf ergänzt wird. Fehlermeldungen zu unterdrücken (`2>/dev/null`) ist beim Suchen nützlich, etwa `find / -name "*.conf" 2>/dev/null`, um die vielen „Permission denied“-Zeilen auszublenden; man sollte es aber nie pauschal einsetzen, sonst verschwinden echte Fehler.

## 6.3 Pipes

Eine *Pipe* (Rohr, Zeichen `|`) verbindet die Standardausgabe eines Programms direkt mit der Standardeingabe des nächsten. Das Ergebnis ist eine *Verarbeitungskette* (Pipeline), in der jedes Glied eine kleine Aufgabe erledigt. Die Shell startet alle Programme der Kette gleichzeitig und verbindet sie über einen Puffer im Kernel; die Daten fließen, sobald sie entstehen, ohne dass eine Zwischendatei nötig ist. Das ist schnell, speicherschonend und der Grund, warum die Unix-Werkzeuge so klein sein dürfen: Komplexe Aufgaben entstehen durch Kombination.

Eine Pipeline liest man von links nach rechts wie ein Fließband. Die folgende Kette beantwortet die Frage, welche Seiten am häufigsten aufgerufen wurden. Sie holt die fünfte Spalte (den Pfad) aus jeder Zeile, sortiert die Pfade, zählt Duplikate und ordnet nach Häufigkeit.

```bash
$ awk '{print $5}' zugriffe.log | sort | uniq -c | sort -rn
      2 /shop
      2 /login
      2 /index.html
      1 /missing
```

`awk '{print $5}'` gibt nur die fünfte Spalte aus (Abschnitt 6.8). `sort` ordnet die Zeilen alphabetisch, damit gleiche Pfade nebeneinander stehen; das ist nötig, weil `uniq` nur *benachbarte* gleiche Zeilen zusammenfasst. `uniq -c` zählt, wie oft jede Zeile hintereinander vorkommt, und stellt die Zahl voran. Das abschließende `sort -rn` sortiert numerisch (`-n`) und absteigend (`-r`). Bei gleichen Häufigkeiten ist die Reihenfolge nicht festgelegt. Das Muster `sort | uniq -c | sort -rn` ist so häufig, dass man es als Idiom für „Häufigkeitsliste“ kennen sollte.

Beim Aufbau einer Pipeline geht man schrittweise vor: erst den ersten Befehl allein ausführen und prüfen, dann den nächsten anhängen und wieder prüfen. So erkennt man sofort, an welcher Stelle etwas Unerwartetes entsteht. Lange Ketten darf man mit einem Backslash oder direkt nach dem `|` auf mehrere Zeilen umbrechen; die Shell wartet dann auf die Fortsetzung. Zu beachten ist, dass nur `stdout` durch die Pipe fließt. Will man auch Fehlermeldungen weiterreichen, schreibt man `2>&1 |` (oder in der Bash `|&`). Zudem liefert eine Pipeline standardmäßig den Exit Code des *letzten* Befehls; Fehler in früheren Gliedern bleiben unbemerkt. In Skripten hilft `set -o pipefail`, damit die Kette fehlschlägt, wenn ein beliebiges Glied fehlschlägt (Abschnitt 11.5).

Zwei weitere Werkzeuge ergänzen Pipes. `xargs` wandelt Eingabezeilen in Argumente eines Befehls um, wenn ein Programm Dateinamen erwartet statt von `stdin` zu lesen, zum Beispiel `find . -name "*.tmp" | xargs rm` (bei Namen mit Leerzeichen besser `find ... -print0 | xargs -0 rm`). Mit `printf 'a\nb\n' | xargs -I{} echo "Datei {}"` erhält man `Datei a` und `Datei b`. Die *Befehlsersetzung* `$(...)` fügt dagegen die Ausgabe eines Befehls in eine Befehlszeile ein, etwa `echo "Heute ist $(date +%F)"`.

### Typische Fehler und Stolperfallen.

Falsch: `uniq` ohne vorheriges `sort`. Auf dem Testsystem ergibt `printf 'a\nb\na\n' | uniq | wc -l` den Wert 3, mit `sort` davor dagegen 2. Falsch: eine Pipe zu verwenden, wo ein Programm keine Standardeingabe liest (zum Beispiel `echo datei | rm` tut nichts, weil `rm` seine Ziele aus den Argumenten nimmt). Falsch: Fehlermeldungen in der Kette zu erwarten, obwohl nur `stdout` fließt. Und: nutzlose Verwendung von `cat`: `cat datei | grep x` geht, aber `grep x datei` ist kürzer und schneller.

### Praxisbezug.

Administratoren bauen täglich Ketten wie `journalctl -u ssh | grep Failed | awk '{print $(NF-3)}' | sort | uniq -c | sort -rn | head`, um die Quellen fehlgeschlagener Anmeldungen zu finden (Abschnitt 10.6). Dasselbe Muster dient zur Analyse von Webserver-Protokollen, zur Bereinigung von Datenexporten und für schnelle Auswertungen, für die sonst ein Programm nötig wäre.

## 6.4 Textfilter

Textfilter sind kleine Programme, die Text aus `stdin` oder Dateien lesen, nach festen Regeln verändern oder auswählen und das Ergebnis ausgeben. Fünf davon decken den größten Teil des Alltags ab. `grep` wählt *Zeilen* aus, die ein Muster enthalten. `cut` wählt *Spalten* oder Zeichenbereiche aus. `sort` ordnet Zeilen. `uniq` fasst benachbarte Duplikate zusammen. `wc` zählt Zeilen, Wörter und Bytes.

**grep** durchsucht Eingaben zeilenweise. Wichtige Optionen sind `-i` (Groß-/Kleinschreibung ignorieren), `-v` (Treffer *umkehren*, also Zeilen ohne das Muster), `-c` (nur die Anzahl der Trefferzeilen ausgeben), `-n` (Zeilennummern anzeigen), `-r` (rekursiv in Verzeichnissen suchen), `-l` (nur Dateinamen mit Treffern), `-o` (nur den passenden Teil ausgeben), `-w` (ganze Wörter) und `-E` (erweiterte reguläre Ausdrücke, Abschnitt 6.5). **cut** arbeitet mit Trennzeichen (`-d`) und Feldnummern (`-f`) oder mit Zeichenpositionen (`-c`). **sort** kennt unter anderem `-n` (numerisch), `-r` (umgekehrt), `-u` (doppelte entfernen), `-k` (nach einer bestimmten Spalte) und `-t` (Trennzeichen). **uniq** bietet `-c` (Vorkommen zählen), `-d` (nur Duplikate zeigen), `-u` (nur Einzelne). **wc** liefert mit `-l` die Zeilen, `-w` die Wörter, `-c` die Bytes.

Das folgende Beispiel wertet unser Zugriffsprotokoll mit diesen Werkzeugen aus. Wir stellen Fragen und beantworten sie jeweils mit einer kurzen Kette.

```bash
$ grep -c ' 502$' zugriffe.log                 # Anzahl der Fehler 502
2
$ grep -v ' 200$' zugriffe.log | wc -l        # alle Zeilen, die nicht 200 sind
4
$ grep -n 'login' zugriffe.log                # Treffer mit Zeilennummer
3:2026-10-24 08:02:01 192.0.2.10 POST /login 401
6:2026-10-24 08:04:10 192.0.2.10 POST /login 200
$ cut -d' ' -f3 zugriffe.log | sort -u        # welche Clients waren aktiv?
192.0.2.10
192.0.2.11
192.0.2.12
192.0.2.13
$ wc -l zugriffe.log
7 zugriffe.log
```

Im ersten Befehl steht das Muster `' 502$'` in Anführungszeichen: Das Leerzeichen davor verhindert Treffer mitten in anderen Zahlen, das `$` bedeutet Zeilenende (Abschnitt 6.5). Die Zahl 2 sind die Zeilen, nicht die Treffer insgesamt. Im zweiten Befehl kehrt `-v` die Auswahl um, sodass `wc -l` die Zeilen zählt, die nicht auf 200 enden. `cut -d' ' -f3` teilt jede Zeile an Leerzeichen und gibt das dritte Feld aus; `sort -u` sortiert und entfernt doppelte Einträge in einem Schritt. Wichtig ist bei `cut`, dass das Trennzeichen jeweils genau *ein* Zeichen ist: Mehrere aufeinanderfolgende Leerzeichen erzeugen leere Felder, dafür ist `awk` besser geeignet (Abschnitt 6.8).

Bei `sort` ist die Wahl zwischen alphabetischer und numerischer Sortierung wichtig: Ohne `-n` gilt die Zeichenreihenfolge, daher steht `10` vor `9`. Auf dem Testsystem ergab `printf '10\n9\n100\n' | sort` die Reihenfolge `10`, `100`, `9`, mit `sort -n` dagegen `9`, `10`, `100`. Das Ergebnis von `sort` hängt außerdem von der eingestellten Sprache (Locale, Abschnitt 2.7) ab, etwa bei Umlauten und Groß-/Kleinschreibung; für reproduzierbare Skripte setzt man `LC_ALL=C`.

Weitere nützliche Filter sind `head` und `tail` (erste beziehungsweise letzte Zeilen; `tail -f` verfolgt eine wachsende Datei), `tr` (einzelne Zeichen ersetzen oder löschen, zum Beispiel `tr a-z A-Z` für Großbuchstaben) und `tac` (Zeilen in umgekehrter Reihenfolge).

### Typische Fehler und Stolperfallen.

Falsch: Muster ohne Anführungszeichen zu schreiben; die Shell wertet Sonderzeichen wie `*` oder `$` aus, bevor `grep` sie sieht (Abschnitt 3.4). Falsch: nach Zahlen ohne `-n` zu sortieren. Falsch: `cut` mit mehreren Leerzeichen als Trennzeichen zu benutzen. Falsch: `grep -c` mit der Anzahl der *Treffer* zu verwechseln; gezählt werden Zeilen. Richtig, um alle Vorkommen zu zählen: `grep -o muster datei | wc -l`.

### Praxisbezug.

Mit diesen fünf Werkzeugen beantwortet man schnell Fragen wie: Wie viele Fehler gab es heute? Welche Clients sind am aktivsten? Welche Benutzer haben sich angemeldet? In Vorfällen sind solche Auswertungen oft der schnellste Weg zur Ursache.

## 6.5 Reguläre Ausdrücke Basics

Ein *regulärer Ausdruck* (englisch *regular expression*, kurz Regex) ist ein Suchmuster, das eine ganze Familie von Texten beschreibt, nicht nur eine feste Zeichenfolge. Statt „finde genau `192.0.2.10`“ kann man formulieren: „finde vier durch Punkte getrennte Zahlen“. Reguläre Ausdrücke stecken in `grep`, `sed`, `awk`, in Editoren und in nahezu jeder Programmiersprache. Die Grundideen sind überall gleich, Details unterscheiden sich im Dialekt.

Die Bausteine: Die meisten Zeichen stehen für sich selbst (`abc` findet „abc“). Der Punkt `.` steht für *ein beliebiges Zeichen*. Der Anker `^` bedeutet *Zeilenanfang*, `$` *Zeilenende*. Eine *Zeichenklasse* in eckigen Klammern wie `[abc]` passt auf genau eines der aufgezählten Zeichen; `[0-9]` ist ein Bereich, `[^0-9]` bedeutet „kein Ziffernzeichen“. Vordefinierte Klassen wie `[[:digit:]]`, `[[:alpha:]]` oder `[[:space:]]` sind sprach- und systemunabhängig. *Quantoren* legen fest, wie oft das Vorangehende vorkommt: `*` null- oder mehrmals, in erweiterten Ausdrücken `+` ein- oder mehrmals, `?` null- oder einmal, `{n,m}` zwischen n- und m-mal. Mit `|` (Alternative) wählt man zwischen Varianten, mit runden Klammern gruppiert man. Ein Backslash vor einem Sonderzeichen hebt dessen Sonderbedeutung auf (`\.` ist ein echter Punkt).

`grep` kennt zwei Dialekte. In den *einfachen* Ausdrücken (Standard, BRE) haben Zeichen wie `+`, `?`, `|`, `(` und `{` ohne Backslash keine Sonderbedeutung. Die *erweiterten* Ausdrücke (ERE, Option `-E`) behandeln sie wie in den meisten Sprachen als Sonderzeichen. Im Alltag nutzt man deshalb meist `grep -E`. Mit `-F` sucht `grep` eine *feste* Zeichenfolge ohne jede Sonderbedeutung.

```bash
$ grep -E ' (401|404)$' zugriffe.log                # Statuscode 401 oder 404
2026-10-24 08:02:01 192.0.2.10 POST /login 401
2026-10-24 08:05:00 192.0.2.13 GET /missing 404
$ grep -E '^2026-10-24 08:0[1-2]' zugriffe.log | wc -l   # Uhrzeit 08:01 oder 08:02
4
$ grep -oE '192\.0\.2\.[0-9]+' zugriffe.log | sort | uniq -c   # alle IP-Adressen
      3 192.0.2.10
      2 192.0.2.11
      1 192.0.2.12
      1 192.0.2.13
$ printf 'a.c\nabc\n' | grep 'a\.c'                 # Punkt wortwoertlich
a.c
$ printf 'a.c\nabc\n' | grep 'a.c'                  # Punkt als Platzhalter
a.c
abc
$ printf 'Fehler\nfehler\n' | grep -ci FEHLER       # Gross-/Kleinschreibung egal
2
```

Das erste Muster nutzt eine Gruppe mit Alternative: Leerzeichen, dann `401` oder `404`, dann Zeilenende. Das zweite verankert am Zeilenanfang und erlaubt an einer Stelle die Ziffer 1 oder 2 (Zeichenklasse `[1-2]`). Das dritte extrahiert mit `-o` nur die passenden Teile; im Muster sind die Punkte mit Backslash maskiert, damit sie echte Punkte bedeuten, und `[0-9]+` steht für eine oder mehrere Ziffern. Die letzten Beispiele zeigen, was ein nicht maskierter Punkt bewirkt: Er passt auf jedes Zeichen, deshalb findet `a.c` auch `abc`. Das Muster sollte immer in einfachen Anführungszeichen stehen, damit die Shell die Zeichen `\`, `*`, `$` nicht vorher verändert.

Zwei Eigenschaften sind für das Verständnis zentral. Erstens sind Quantoren *gierig* (englisch *greedy*): `.*` nimmt so viel Text wie möglich. Zweitens beschreibt ein Regex *Zeichen*, keine Bedeutung; ein Muster für „Zahlen von 0 bis 255“ wie bei IP-Adressen ist als Regex aufwendig, und das Muster `[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+` würde auch `999.999.999.999` akzeptieren. Für Auswertungen reicht das meist, zur strengen Validierung eignet es sich nicht.

### Typische Fehler und Stolperfallen.

Falsch: den Punkt nicht zu maskieren (`192.0.2.10` findet auch `192a0b2c10`). Falsch: Dateinamen-Globbing (`*.log`, Abschnitt 3.5) mit Regex zu verwechseln: In einem Regex bedeutet `*` „beliebig oft das Vorherige“, nicht „beliebiger Text“; „beliebiger Text“ ist `.*`. Falsch: bei BRE `+` oder `|` zu benutzen und sich über fehlende Treffer zu wundern; mit `-E` lösen. Falsch: das Muster ohne Anführungszeichen zu schreiben. Und: Beim Ausprobieren immer auch Fälle testen, die *nicht* passen sollen.

### Praxisbezug.

Regex dienen zum Filtern von Protokollen, zum Finden aktiver Konfigurationszeilen (`grep -vE '^#|^$' /etc/ssh/sshd_config` blendet Kommentare und Leerzeilen aus), zum Suchen im Quelltext und zum automatischen Umbenennen. Auch Intrusion-Detection- und Log-Systeme verwenden sie.

## 6.6 Dateien vergleichen

Oft will man wissen, was sich zwischen zwei Versionen einer Datei geändert hat: nach einem Update, bei einer Konfigurationsänderung, beim Vergleich von Sicherung und Original. Dafür gibt es `diff` und `cmp`. `diff` vergleicht Textdateien *zeilenweise* und beschreibt die Änderungen. `cmp` vergleicht *Byte für Byte* und eignet sich für beliebige Dateien, auch Binärdateien; es meldet nur die erste Abweichung.

Ohne Option gibt `diff` Änderungsbefehle aus, die schwer zu lesen sind. Praktischer ist das *vereinheitlichte Format* (`diff -u`), wie es bei Entwicklern üblich ist: Zeilen mit `-` stammen nur aus der ersten Datei, Zeilen mit `+` nur aus der zweiten, Zeilen mit Leerzeichen sind unverändert und geben den Kontext. Das Ergebnis lässt sich als *Patch* speichern und mit dem Programm `patch` auf andere Dateien anwenden. Der Exit Code von `diff` lautet 0 bei Gleichheit, 1 bei Unterschieden und 2 bei einem Fehler; deshalb kann man ihn in Skripten auswerten.

```bash
$ cp zugriffe.log neu.log
$ sed -i 's/502/503/' neu.log          # zwei Zeilen aendern
$ diff zugriffe.log neu.log
2c2
< 2026-10-24 08:01:15 192.0.2.11 GET /shop 502
---
> 2026-10-24 08:01:15 192.0.2.11 GET /shop 503
5c5
< 2026-10-24 08:03:44 192.0.2.11 GET /shop 502
---
> 2026-10-24 08:03:44 192.0.2.11 GET /shop 503
$ echo $?
1
$ diff -u zugriffe.log neu.log | head -8
--- zugriffe.log	2026-10-24 23:10:08.258012896 +0200
+++ neu.log	2026-10-24 23:10:08.304244267 +0200
@@ -1,7 +1,7 @@
 2026-10-24 08:01:12 192.0.2.10 GET /index.html 200
-2026-10-24 08:01:15 192.0.2.11 GET /shop 502
+2026-10-24 08:01:15 192.0.2.11 GET /shop 503
 2026-10-24 08:02:01 192.0.2.10 POST /login 401
$ cmp zugriffe.log neu.log
zugriffe.log neu.log differ: char 95, line 2
```

Die Anweisung `sed -i` ändert die Datei direkt (Abschnitt 6.8). In der normalen Ausgabe bedeutet `2c2`: „Zeile 2 der ersten Datei wurde geändert (*c*hange) zu Zeile 2 der zweiten“; die Zeilen mit `<` gehören zur ersten, die mit `>` zur zweiten Datei. Im vereinheitlichten Format steht in der Kopfzeile `@@ -1,7 +1,7 @@`, welche Zeilenbereiche betroffen sind. `cmp` nennt Byte-Position und Zeile der ersten Abweichung.

Nützliche Optionen: `diff -r` vergleicht ganze Verzeichnisbäume rekursiv (ideal, um eine Wiederherstellung zu prüfen, Abschnitt 12.5), `diff -q` meldet nur, *ob* sich Dateien unterscheiden, `diff -y` zeigt die Dateien nebeneinander, `diff -w` ignoriert Leerraum, und `diff -i` die Groß-/Kleinschreibung. Mit `diff <(befehl1) <(befehl2)` vergleicht man die *Ausgaben* zweier Befehle, ohne Zwischendateien (*Prozesssubstitution*, Bash). Zum schnellen Prüfen auf Gleichheit genügen auch Prüfsummen mit `sha256sum`.

### Typische Fehler und Stolperfallen.

Falsch: `diff` auf Binärdateien anzuwenden; dort meldet es nur „Binary files differ“. Dafür sind `cmp` oder Prüfsummen richtig. Falsch: die Reihenfolge der Argumente zu ignorieren: `diff alt neu` zeigt Änderungen von alt nach neu, vertauscht erscheinen `+` und `-` umgekehrt, was beim Erstellen von Patches zu falschen Ergebnissen führt. Falsch: unsichtbare Unterschiede zu übersehen (Zeilenenden, Leerzeichen am Zeilenende); `diff -w` oder `cat -A` machen sie sichtbar.

### Praxisbezug.

Bei Paketupdates legen Distributionen häufig neue Konfigurationsvorlagen neben die geänderte Datei (Endungen wie `.dpkg-dist` oder `.rpmnew`); mit `diff -u` sieht man, welche neuen Optionen es gibt, und übernimmt sie gezielt. Wer Konfigurationen in Versionsverwaltung wie Git hält, nutzt täglich dasselbe Diff-Format.

## 6.7 Texteditoren

Wer Konfigurationsdateien auf einem Server bearbeitet, hat oft keine grafische Oberfläche, nur ein Terminal, etwa über SSH. Dann braucht man einen Editor, der im Terminal läuft. Zwei sollten Sie bedienen können: `nano` als einfachen Editor und `vi` beziehungsweise `vim` als überall vorhandenen Klassiker. Auf nahezu jedem Linux-System ist mindestens `vi` installiert, sodass man sich in Notfällen darauf verlassen kann.

**nano** zeigt am unteren Rand eine Liste der wichtigsten Tastenkombinationen. Das Zeichen `^` bedeutet `Strg`. Man tippt einfach Text, wie in jedem Editor. Wichtige Kürzel: `Strg+O` speichert („Write Out“), `Strg+X` beendet (fragt bei ungespeicherten Änderungen nach), `Strg+W` sucht, `Strg+K` schneidet die aktuelle Zeile aus, `Strg+U` fügt sie wieder ein, `Strg+G` öffnet die Hilfe. Das genügt für 90 % aller Konfigurationsarbeiten.

**vi/vim** ist ein *modaler* Editor: Er kennt Betriebsarten, in denen dieselbe Taste Verschiedenes bewirkt. Das irritiert Neulinge, ist aber der Grund seiner Effizienz. Im *Normalmodus* (Startzustand) sind die Tasten Befehle, kein Text. Mit `i` wechselt man in den *Einfügemodus*, in dem man Text tippt; `Esc` führt zurück in den Normalmodus. Mit `:` beginnt man im Normalmodus einen *Kommandozeilenbefehl*. Die wichtigsten: `:w` speichern, `:q` beenden, `:wq` (oder `ZZ`) speichern und beenden, `:q!` beenden ohne Speichern, `/muster` suchen (`n` springt zum nächsten Treffer), `dd` Zeile löschen, `yy` Zeile kopieren, `p` einfügen, `u` rückgängig, `gg` und `G` zum Dateianfang beziehungsweise -ende, `:set number` Zeilennummern anzeigen. Mit dem Aufruf `vimtutor` gibt es eine interaktive Einführung von etwa 30 Minuten, die sich sehr lohnt.

Der folgende Ablauf zeigt, wie man eine Konfigurationsdatei sicher ändert. Er legt zuerst eine Kopie an, bearbeitet dann die Datei und vergleicht abschließend.

```bash
$ sudo cp -a /etc/ssh/sshd_config /etc/ssh/sshd_config.bak   # 1. Sicherung
$ sudoedit /etc/ssh/sshd_config                              # 2. bearbeiten
$ sudo sshd -t                                               # 3. Syntax pruefen
$ diff -u /etc/ssh/sshd_config.bak /etc/ssh/sshd_config      # 4. Aenderung ansehen
$ sudo systemctl reload ssh                                  # 5. uebernehmen
```

Schritt 1 sichert das Original samt Rechten (`-a`). Schritt 2 verwendet `sudoedit`: Das ist sicherer als `sudo nano`, weil der Editor mit den eigenen Rechten auf einer temporären Kopie läuft und die Datei erst beim Speichern zurückgeschrieben wird; welcher Editor startet, bestimmt die Umgebungsvariable `EDITOR` (zum Beispiel `export EDITOR=nano`). Schritt 3 prüft die Syntax, bevor der Dienst die neue Datei liest; viele Dienste bieten einen solchen Test (`nginx -t`, `apachectl configtest`, `visudo -c`). Schritt 4 zeigt die Änderung, Schritt 5 lädt die Konfiguration neu. So bleibt die Rückkehr zum alten Stand jederzeit möglich.

### Typische Fehler und Stolperfallen.

Falsch: in `vi` sofort zu tippen und sich zu wundern, dass nichts Sinnvolles entsteht; man ist im Normalmodus. Erst `i` drücken. Der Klassiker „Wie komme ich aus vi heraus?“: `Esc`, dann `:q!` (ohne Speichern) oder `:wq`. Falsch: Konfigurationsdateien ohne Sicherung zu bearbeiten. Falsch: `sudo nano` auf Systemdateien mit einem Editor, der ungeprüfte Plugins oder Shell-Ausflüge erlaubt; `sudoedit` ist vorzuziehen. Falsch: grafische Editoren auf dem Server mit Windows-Zeilenenden zu nutzen (Abschnitt 11.1). Und: `visudo` statt eines normalen Editors für die Sudo-Konfiguration zu verwenden (Abschnitt 5.6).

### Praxisbezug.

Auf Servern, in Containern und in Notfallsystemen ist oft nur `vi` vorhanden. Wer Grundkürzel beherrscht, kann in jeder Lage Konfigurationen ändern. Für größere Arbeiten ergänzen viele Administratoren ihren Editor mit Syntaxfarben und Plugins, doch die Grundbedienung bleibt dieselbe.

## 6.8 Daten extrahieren

Während `grep` Zeilen und `cut` Spalten mit festen Trennzeichen auswählt, gehen `awk` und `sed` weiter. `awk` ist eine kleine Programmiersprache zum Verarbeiten von *Feldern* in Textzeilen. `sed` (Stream Editor) bearbeitet einen Textstrom zeilenweise mit Befehlen, am häufigsten zum *Ersetzen*. Beide gehören zu den Werkzeugen, die Einsteiger zunächst gefürchtet und später nicht mehr missen wollen. Auf Einsteigerniveau genügen wenige Muster.

**awk** liest jede Zeile, teilt sie an Leerraum in Felder und stellt sie als `$1`, `$2`, … zur Verfügung; `$0` ist die ganze Zeile, `NF` die Anzahl der Felder, `NR` die laufende Zeilennummer. Ein awk-Programm besteht aus Paaren `Bedingung {Aktion}`. Fehlt die Bedingung, gilt die Aktion für jede Zeile; fehlt die Aktion, wird die Zeile ausgegeben. Zusätzlich gibt es die Blöcke `BEGIN` (vor der ersten Zeile) und `END` (nach der letzten). Mit `-F` legt man ein anderes Trennzeichen fest. Dank Variablen und Feldern rechnet awk auch: Summen, Zähler, Durchschnitte, Gruppierungen mit assoziativen Feldern.

```bash
$ awk '{print $3, $5}' zugriffe.log | head -3          # Client und Pfad
192.0.2.10 /index.html
192.0.2.11 /shop
192.0.2.10 /login
$ awk '$6>=500 {n++} END {print n+0 " Serverfehler"}' zugriffe.log
2 Serverfehler
$ awk '{s[$3]++} END {for (i in s) print i, s[i]}' zugriffe.log | sort
192.0.2.10 3
192.0.2.11 2
192.0.2.12 1
192.0.2.13 1
$ awk '$6==200 && $4=="GET" {print $5}' zugriffe.log
/index.html
/index.html
$ printf 'a;x;3\nb;y;5\n' | awk -F';' '{sum+=$3} END {print sum, sum/NR}'
8 4
```

Das erste Programm gibt zwei Felder aus; das Komma erzeugt ein Leerzeichen dazwischen. Das zweite hat eine Bedingung (Statuscode, sechstes Feld, mindestens 500) mit der Aktion „Zähler erhöhen“; der `END`-Block gibt das Ergebnis aus, und `n+0` sorgt dafür, dass bei null Treffern eine `0` statt eines leeren Textes erscheint. Das dritte nutzt ein assoziatives Feld `s`, dessen Schlüssel die Client-Adressen sind: pro Zeile wird der Zähler des Schlüssels erhöht, am Ende gibt die Schleife alle aus. Das vierte kombiniert Bedingungen mit `&&`. Das fünfte setzt mit `-F';'` ein Semikolon als Trenner und berechnet Summe und Mittelwert; `NR` ist am Ende die Zeilenzahl.

**sed** arbeitet mit Befehlen in der Form `Adresse Befehl`. Der häufigste ist `s/alt/neu/` (substitute): ersetzt in jeder Zeile das *erste* Vorkommen; mit angehängtem `g` alle Vorkommen. Statt `/` kann ein anderes Trennzeichen stehen, praktisch bei Pfaden: `s|/usr/bin|/opt/bin|`. Weitere Befehle: `d` löscht Zeilen, `p` gibt Zeilen aus (zusammen mit der Option `-n`, die die automatische Ausgabe abschaltet). Adressen wählen Zeilen aus: eine Nummer, ein Bereich wie `2,3` oder ein Muster `/404/`. Mit `-E` gelten erweiterte reguläre Ausdrücke, in der Ersetzung bezeichnet `\1`, `\2` usw. die in Klammern gefassten Gruppen. Mit `-i` wird die Datei direkt geändert, und mit `-i.bak` legt `sed` vorher eine Sicherungskopie an.

```bash
$ sed 's/192\.0\.2\./10.0.0./' zugriffe.log | head -2    # Praefix ersetzen
2026-10-24 08:01:12 10.0.0.10 GET /index.html 200
2026-10-24 08:01:15 10.0.0.11 GET /shop 502
$ sed -n '2,3p' zugriffe.log                             # nur Zeile 2 bis 3
2026-10-24 08:01:15 192.0.2.11 GET /shop 502
2026-10-24 08:02:01 192.0.2.10 POST /login 401
$ sed '/404/d' zugriffe.log | wc -l                      # Zeilen mit 404 loeschen
6
$ echo "Max Mustermann" | sed -E 's/(\w+) (\w+)/\2, \1/'  # Gruppen vertauschen
Mustermann, Max
$ sed -i.bak 's/502/503/' neu.log                        # in der Datei aendern, Sicherung .bak
```

Im ersten Befehl sind die Punkte maskiert, damit sie wörtlich gelten. Der zweite nutzt `-n` und `p`, damit nur der Bereich erscheint; ohne `-n` würde `sed` alles ausgeben und den Bereich doppelt. Der dritte löscht alle Zeilen mit `404`, es bleiben 6 von 7. Der vierte tauscht die Gruppen: Das Muster erfasst zwei Wörter, die Ersetzung gibt sie in umgekehrter Reihenfolge mit Komma aus (`\w` für Wortzeichen ist eine GNU-Erweiterung). Der letzte Befehl ändert die Datei und hinterlässt `neu.log.bak`.

### Typische Fehler und Stolperfallen.

Falsch: awk-Programme in doppelten Anführungszeichen zu schreiben; die Shell ersetzt dann `$3` durch eigene Variablen. Richtig: einfache Anführungszeichen. Falsch: die falsche Spaltennummer, besonders wenn Felder Leerzeichen enthalten; testen Sie mit `print $1, $2, ...` zuerst. (Im Beispiel liegt der Statuscode in Spalte 6, weil Datum und Uhrzeit zwei Felder sind; ein häufiger Zählfehler.) Falsch: `sed -i` ohne Sicherung auf wichtigen Dateien; ein Tippfehler im Muster zerstört Inhalte. Besser vorher ohne `-i` prüfen oder `-i.bak` nutzen. Falsch: bei `sed s/a/b/` zu glauben, es werde alles ersetzt; ohne `g` nur das erste Vorkommen je Zeile.

### Praxisbezug.

Mit `awk` erstellt man Auswertungen aus CSV-Dateien und Protokollen (Summen, Gruppierungen), mit `sed` ändert man Konfigurationswerte per Skript, etwa `sed -i 's/^PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config`. Bei komplexeren Aufgaben greift man zu Skriptsprachen wie Python, doch für schnelle Zeilenarbeit in der Shell sind awk und sed unschlagbar.

## Übungsaufgaben zu Modul 6

Verwenden Sie für alle Aufgaben die Datei `zugriffe.log` aus der Modulübersicht.

**Aufgabe 1.** Erklären Sie, was die Dateideskriptoren 0, 1 und 2 bedeuten und warum Ergebnisse und Fehlermeldungen getrennt sind.

**Aufgabe 2.** Was ist der Unterschied zwischen `>` und `>>`? Was passiert bei `sort datei > datei`?

**Aufgabe 3.** Erklären Sie, warum `befehl > datei 2>&1` und `befehl 2>&1 > datei` nicht dasselbe tun.

**Aufgabe 4.** Praktisch: Wie viele Anfragen kamen von der Adresse `192.0.2.10`? Geben Sie nur die Zahl aus.

**Aufgabe 5.** Praktisch: Erstellen Sie eine Liste aller *verschiedenen* Statuscodes mit der Anzahl ihres Vorkommens, absteigend nach Häufigkeit sortiert.

**Aufgabe 6.** Praktisch: Schreiben Sie ein Muster mit `grep -E`, das alle Zeilen mit Statuscode 4xx oder 5xx findet, und zählen Sie sie.

**Aufgabe 7.** Praktisch: Erzeugen Sie mit `sed` aus `zugriffe.log` eine Datei `anonym.log`, in der der letzte Teil jeder IP-Adresse durch `x` ersetzt ist (also `192.0.2.x`). Weisen Sie die Änderung mit `diff` nach.

**Aufgabe 8.** Praktisch und anspruchsvoll: Schreiben Sie mit `awk` eine Auswertung, die je Client die Zahl der Anfragen und die Zahl der Fehler (Statuscode ab 400) ausgibt, nach Fehleranzahl absteigend sortiert.

## Lösungen zu Modul 6

**Lösung 1.** Kanal 0 ist die Standardeingabe, 1 die Standardausgabe, 2 die Fehlerausgabe. Die Trennung sorgt dafür, dass in einer Pipeline nur Ergebnisse weitergereicht werden und Fehler nicht die Folgeprogramme stören; man kann sie getrennt speichern oder ausblenden.

**Lösung 2.** `>` überschreibt die Zieldatei, `>>` hängt an. Bei `sort datei > datei` leert die Shell die Datei, bevor `sort` liest; das Ergebnis ist eine leere Datei. Richtig ist `sort -o datei datei` oder eine Zwischendatei.

**Lösung 3.** Die Shell wertet Umleitungen von links nach rechts aus. Bei `> datei 2>&1` zeigt `stdout` zuerst auf die Datei und `stderr` folgt dorthin, beides landet in der Datei. Bei `2>&1 > datei` zeigt `stderr` auf das *ursprüngliche* Ziel von `stdout` (Terminal), erst danach wird `stdout` umgeleitet; Fehler bleiben im Terminal beziehungsweise gehen in die Pipe.

**Lösung 4.** `grep -c ' 192\.0\.2\.10 ' zugriffe.log` liefert 3. Die Punkte sind maskiert, damit sie wörtlich gelten, und die Leerzeichen vor und nach der Adresse verhindern, dass zum Beispiel `192.0.2.100` mitgezählt würde.

**Lösung 5.** `awk '{print $6}' zugriffe.log | sort | uniq -c | sort -rn`. Ergebnis für die Beispieldatei: Der Code 200 kommt dreimal vor, 502 zweimal, 401 und 404 je einmal. Das erste `sort` ist nötig, weil `uniq` nur benachbarte gleiche Zeilen zusammenfasst, das zweite ordnet nach Häufigkeit.

**Lösung 6.** `grep -cE ' [45][0-9][0-9]$' zugriffe.log` liefert 4 (zweimal 502, einmal 401, einmal 404). Die Klasse `[45]` lässt als erste Ziffer 4 oder 5 zu, `[0-9][0-9]` zwei beliebige weitere Ziffern, `$` verankert am Zeilenende.

**Lösung 7.** `sed -E 's/(192\.0\.2\.)[0-9]+/\1x/' zugriffe.log > anonym.log`, danach `diff zugriffe.log anonym.log`. Die Gruppe in Klammern bewahrt den Anfang der Adresse, `[0-9]+` ersetzt den letzten Teil durch `x`. Das Diff zeigt in jeder Zeile den Unterschied.

**Lösung 8.** Eine mögliche Lösung:

```bash
awk '{ n[$3]++; if ($6 >= 400) f[$3]++ }
     END { for (c in n) print c, n[c], f[c]+0 }' zugriffe.log \
  | sort -k3 -nr
```

Das Feld `n` zählt die Anfragen je Client, `f` die Fehler (Statuscode ab 400). Im `END`-Block wird je Client eine Zeile ausgegeben; `f[c]+0` liefert eine 0, wenn es keine Fehler gab. `sort -k3 -nr` ordnet nach der dritten Spalte numerisch absteigend. Für die Beispieldatei lautet das Ergebnis: `192.0.2.11` mit 2 Anfragen und 2 Fehlern, `192.0.2.10` mit 3 Anfragen und 1 Fehler, `192.0.2.13` mit 1 und 1, `192.0.2.12` mit 1 und 0 (Reihenfolge bei gleicher Fehleranzahl unbestimmt).
