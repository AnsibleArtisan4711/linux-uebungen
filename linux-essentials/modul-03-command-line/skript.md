# Modul 03 - Command Line Grundlagen

> **Hinweis zu diesem Kapitel:** Das ist das Kapitel des Skripts „Linux Essentials – Lernmodule“, aus der LaTeX-Quelle in Markdown umgewandelt (Text und Listings unverändert, farbige Boxen als Zitatblöcke mit fettem Titel, Aufgaben und Lösungen als fortlaufend nummerierte Absätze). Laut Skript wurden die Beispiele, soweit es in einer Testumgebung möglich war, auf einem Ubuntu-24.04-System mit Bash ausprobiert; systemabhängige Ausgaben (Datum, Benutzernamen, Kernelversionen) sind Beispielausgaben. Für dieses Repository wurden die Listings **nicht erneut ausgeführt**. Befehle, die Daten löschen oder Systembereiche verändern, sind im Text gekennzeichnet; führen Sie sie nur in einer Übungsumgebung (zum Beispiel einer virtuellen Maschine) aus. Übersicht zum Modul: [README](README.md).

**Geplante Dauer:** 8 Stunden, **Priorität:** 1 (1 = höchste)

Die Kommandozeile ist das Werkzeug, mit dem Linux-Administratoren den größten Teil ihrer Arbeit erledigen. Sie ist schneller als jede grafische Oberfläche, sobald man sie beherrscht, sie lässt sich automatisieren und sie funktioniert auch über eine schmale SSH-Verbindung. Dieses Modul vermittelt das Handwerkszeug: wie ein Befehl aufgebaut ist, wie man sich im Dateibaum bewegt, wie man Inhalte ansieht, wie die Shell Eingaben umformt (Wildcards, Quoting), wie man Erfolg und Fehler erkennt und wie man sich die Arbeit erleichtert.

## Lerneinheiten dieses Moduls

| **Nr.** | **Lerneinheit**                            | **Dauer (h)** | **Prio** |
|--------:|:-------------------------------------------|--------------:|---------:|
|     3.1 | Befehlsstruktur                            |             1 |        1 |
|     3.2 | Navigation in der Shell                    |             1 |        1 |
|     3.3 | Dateien anzeigen                           |             1 |        1 |
|     3.4 | History und Wiederverwendung               |             1 |        1 |
|     3.5 | Wildcards und Globbing                     |             1 |        1 |
|     3.6 | Quoting und Escaping                       |             1 |        1 |
|     3.7 | Exit Codes                                 |             1 |        1 |
|     3.8 | Alias und Shell-Komfort                    |             1 |        1 |
|         | **Summe der Lerneinheiten**                |         **8** |          |
|         | **Dauer laut Blatt „Lehrplan in Modulen“** |         **8** |          |

Die Stundensumme stimmt mit dem Modulblatt überein. Alle Beispiele dieses Moduls wurden auf einem Linux-System mit Bash ausprobiert. Wo eine Ausgabe vom Beispielsystem abhängt (Datum, Benutzername, Pfade), ist das im Text vermerkt.

> **Ergänzung aus der Nachrecherche**
>
> Stand der Abfrage am 24.10.2026: Eine Meldung vom Juli 2025 nennt Bash 5.3 als neue Version des GNU-Kommandointerpreters (unter anderem mit einer neuen Form der Kommandosubstitution und der Option `-p` für `source`). Auf Ubuntu ab Version 25.10 werden laut den Release Notes die Kernwerkzeuge (Coreutils) standardmäßig von `rust-coreutils` bereitgestellt, die „nicht notwendigerweise vollständig kompatibel“ zu den GNU-Werkzeugen sind; die älteren Werkzeuge bleiben parallel installiert. Das kann Ausgabeformate und seltene Optionen betreffen. Die Beispiele in diesem Modul verwenden gängige Optionen, die in beiden Varianten funktionieren sollten; bei Abweichungen hilft `ls --version` zur Feststellung der Implementierung.

## 3.1 Befehlsstruktur

Jede Eingabe in der Shell folgt demselben Grundmuster: *Kommando*, *Optionen*, *Argumente*. Das Kommando ist der Name des Programms oder Builtins, das ausgeführt werden soll. Optionen verändern das Verhalten des Kommandos; sie beginnen mit einem Bindestrich. Argumente sind die Dinge, auf die sich der Befehl bezieht, meist Dateien, Verzeichnisse oder Texte. Die Shell zerlegt die Zeile an Leerzeichen in „Wörter“: Das erste Wort ist das Kommando, alle weiteren sind Optionen und Argumente. Dass Leerzeichen trennen, ist die Quelle vieler Fehler, die wir in Abschnitt 3.6 vertiefen.

Bei Optionen gibt es zwei Schreibweisen. *Kurzoptionen* bestehen aus einem Bindestrich und einem Buchstaben, etwa `-l`. Mehrere Kurzoptionen lassen sich zusammenfassen, `ls -l -a -h` ist gleichbedeutend mit `ls -lah`. *Langoptionen* beginnen mit zwei Bindestrichen und sind ausgeschrieben, etwa `--all`; sie sind selbsterklärend und eignen sich für Skripte. Manche Optionen erwarten einen Wert: `head -n 3` oder `head --lines=3` zeigt drei Zeilen. Ein einzelner Doppelbindestrich `--` bedeutet „Ende der Optionen“; was danach kommt, ist garantiert ein Argument, auch wenn es mit einem Bindestrich beginnt.

Auch die *Art* des Kommandos ist wichtig. Es kann ein externes Programm sein (eine Datei auf der Platte, etwa `/usr/bin/ls`), ein Shell-*Builtin* (in die Bash eingebaut, wie `cd`), eine *Funktion*, ein *Alias* oder ein Schlüsselwort der Shell wie `if`. Mit `type -a` sehen Sie, was sich hinter einem Namen verbirgt. Mehrere Befehle lassen sich in einer Zeile verbinden: `;` führt sie nacheinander aus, `&&` führt den zweiten nur bei Erfolg des ersten aus, `||` nur bei Misserfolg, `|` leitet die Ausgabe des ersten in den zweiten, `&` startet im Hintergrund. Ein Rautenzeichen leitet einen Kommentar ein, und ein Rückstrich am Zeilenende setzt einen Befehl in der nächsten Zeile fort.

```bash
ls                          # nur Kommando
ls -l                       # Kommando + Option
ls -l /etc                  # Kommando + Option + Argument
ls -la /etc /var            # zwei Argumente
head -n 3 /etc/passwd       # Option mit Wert
head --lines=3 /etc/passwd  # gleiches Ergebnis in Langform
type -a ls cd echo          # Art der Befehle
date; echo "fertig"         # zwei Befehle nacheinander
mkdir -p test/tief && cd test/tief   # cd nur bei Erfolg
touch -- -komisch.txt       # Datei, die mit Bindestrich beginnt
ls -l -- -komisch.txt
rm -- -komisch.txt
```

In den ersten Zeilen wird `ls` mit zunehmendem Umfang aufgerufen: ohne Parameter listet es das aktuelle Verzeichnis, mit `-l` im Langformat mit Rechten, Größe und Datum, mit einem Argument ein anderes Verzeichnis. `head -n 3` und `head --lines=3` zeigen, dass Kurz- und Langform dasselbe leisten. `type -a` nennt zu jedem Namen alle Fundstellen: `cd` ist ein Builtin, `echo` existiert sowohl als Builtin als auch als Programm. In der Zeile mit `&&` wird `cd` nur ausgeführt, wenn `mkdir` geklappt hat. Der Block mit `touch -- -komisch.txt` erzeugt eine Datei, deren Name mit einem Bindestrich beginnt; ohne `--` würde `touch` den Namen als Option deuten und mit einer Fehlermeldung abbrechen.

### Typische Fehler und Stolperfallen.

Falsch: `ls-l` (ohne Leerzeichen) führt zu „command not found“, weil die Shell `ls-l` als einen einzigen Programmnamen liest. Richtig: `ls -l`. Falsch: eine Langoption mit nur einem Bindestrich, etwa `ls -all`; die Shell liest das als `-a -l -l`, was nicht dasselbe ist wie `--all`. Und: Nicht jede Option existiert in jeder Variante; die Option `-h` bedeutet bei `ls` „menschenlesbare Größen“, bei vielen anderen Programmen aber „Hilfe“.

### Praxisbezug.

Beim Lesen fremder Anleitungen erkennen Sie jetzt sofort, was Kommando, Option und Argument ist und können unbekannte Teile gezielt in der Handbuchseite nachschlagen (siehe Abschnitt 2.8). In Skripten bevorzugt man Langoptionen, weil sie sich selbst dokumentieren, im interaktiven Betrieb die kurzen, weil sie weniger Tipparbeit sind.

> **Merke**
>
> Kommando, Option, Argument: Das erste Wort ist das Kommando, Optionen beginnen mit `-` oder `--`, alles andere sind Argumente. Leerzeichen trennen die Wörter. Der Doppelbindestrich `--` beendet die Optionen.

## 3.2 Navigation in der Shell

Die Shell arbeitet immer in einem *aktuellen Arbeitsverzeichnis*. Jeder Befehl, der mit relativen Pfaden arbeitet, bezieht sich darauf. Wie sich der Verzeichnisbaum insgesamt gliedert, beschreibt Modul 4; hier geht es um das Bewegen darin. Drei Befehle bilden das Gerüst: `pwd` (print working directory) zeigt das aktuelle Verzeichnis, `cd` (change directory) wechselt es und `ls` listet den Inhalt.

Ein *Pfad* beschreibt den Weg zu einer Datei. Ein *absoluter Pfad* beginnt mit dem Schrägstrich der Wurzel, zum Beispiel `/etc/passwd`, und ist von überall gleich gültig. Ein *relativer Pfad* beginnt nicht mit `/` und gilt ausgehend vom aktuellen Verzeichnis, zum Beispiel `dokumente/bericht.txt`. Zwei besondere Namen kommen in jedem Verzeichnis vor: `.` steht für das Verzeichnis selbst und `..` für das übergeordnete. Mit `~` kürzt die Shell das eigene Home-Verzeichnis ab. Praktische Abkürzungen für `cd`: ohne Argument oder mit `~` geht es ins Home-Verzeichnis, `cd -` springt zum vorherigen Verzeichnis zurück, und `cd ..` wechselt eine Ebene nach oben.

Bei `ls` sind einige Optionen so üblich, dass man sie sofort lernen sollte: `-l` (Langformat), `-a` (auch versteckte Dateien, die mit einem Punkt beginnen), `-h` (lesbare Größen), `-t` (nach Änderungszeit sortieren), `-S` (nach Größe sortieren), `-R` (rekursiv) und `-d` (Verzeichnisse selbst statt deren Inhalt).

```bash
mkdir -p uebung/projekt/daten uebung/projekt/doku   # Uebungsbaum
cd uebung/projekt          # relativer Wechsel
pwd                        # .../uebung/projekt
cd daten                   # eine Ebene tiefer
pwd
cd ../doku                 # hoch und in Nachbarordner
pwd
cd -                       # zurueck nach .../daten
cd ~                       # Home-Verzeichnis
cd /etc                    # absoluter Pfad
ls -lah | head -n 5        # Langformat, versteckte Dateien, lesbare Groessen
cd "$OLDPWD"               # wieder zurueck
echo "$PWD  $OLDPWD"       # die beiden Variablen dahinter
```

Die Befehlsfolge baut zuerst mit `mkdir -p` einen kleinen Verzeichnisbaum auf; die Option `-p` legt fehlende Zwischenverzeichnisse gleich mit an. Danach wechselt `cd` mehrfach das Verzeichnis, und `pwd` zeigt jeweils, wo man sich befindet. `cd ../doku` geht eine Ebene hoch (`..`) und dann in das Nachbarverzeichnis `doku`. `cd -` nutzt die Variable `OLDPWD`, in der die Shell das vorherige Verzeichnis ablegt; der Befehl gibt das Ziel auch aus. Die letzte Zeile zeigt, dass `PWD` das aktuelle und `OLDPWD` das vorherige Verzeichnis enthält. Zum Aufräumen genügt später `rm -r ~/uebung` (Vorsicht, siehe Abschnitt 3.5).

Weitere nützliche Hilfen: `realpath datei` wandelt einen relativen Pfad in einen absoluten um, `basename /a/b/c.txt` liefert nur `c.txt` und `dirname /a/b/c.txt` den Verzeichnisanteil `/a/b`. Mit `pushd` und `popd` lässt sich ein Verzeichnisstapel nutzen, um zwischen mehreren Orten zu springen. Die Tabulatortaste vervollständigt Pfadteile und verhindert Tippfehler.

### Typische Fehler und Stolperfallen.

Ein klassischer Fehler: Sich nicht zu vergewissern, in welchem Verzeichnis man ist, bevor man Dateien anlegt oder löscht. Falsch: `rm *.txt` ausführen, ohne zuvor `pwd` und `ls` anzusehen. Richtig: erst orientieren, dann handeln. Ein zweiter Fehler: unter Linux wird zwischen Groß- und Kleinschreibung unterschieden, `Dokumente` und `dokumente` sind verschiedene Verzeichnisse. Und: `cd` ohne Argument führt nicht, wie manche erwarten, in das Wurzelverzeichnis, sondern ins Home-Verzeichnis.

### Praxisbezug.

Administratoren arbeiten oft in tief verschachtelten Verzeichnissen, etwa `/var/log` oder `/etc/nginx`. Mit `cd -` und der Tabulatortaste pendelt man zwischen Konfiguration und Logdateien, ohne lange Pfade zu tippen. Ein Prompt, der das aktuelle Verzeichnis zeigt (Abschnitt 2.5), erspart viele `pwd`-Aufrufe.

## 3.3 Dateien anzeigen

Oft will man nur schnell wissen, was in einer Datei steht. Linux bietet dafür mehrere Befehle, die sich in der Menge der Ausgabe unterscheiden. `cat` (concatenate) gibt eine oder mehrere Dateien vollständig aus. Das ist bequem bei kurzen Dateien, aber unpraktisch bei langen, weil der Inhalt am Bildschirm vorbeirauscht. Für lange Dateien ist `less` der richtige Betrachter: Er zeigt eine Seite, lässt sich mit Leertaste und `b` blättern, mit den Pfeiltasten zeilenweise bewegen, mit `/Suchbegriff` durchsuchen und mit `q` beenden. `less` lädt die Datei nicht vollständig, startet daher auch bei großen Dateien sofort. Der ältere Betrachter `more` kann nur vorwärts blättern.

Mit `head` sieht man den Anfang einer Datei (standardmäßig 10 Zeilen), mit `tail` das Ende. Beide akzeptieren `-n Zahl`. Besonders wertvoll ist `tail -f`: Es zeigt das Dateiende und *bleibt dabei*, sodass neu angehängte Zeilen sofort erscheinen. Das ist der Standardweg, um einer Logdatei live zuzusehen; mit Strg+C beendet man es. Ergänzend gibt `wc -l` die Zeilenzahl aus, `nl` nummeriert Zeilen, `tac` gibt eine Datei in umgekehrter Reihenfolge aus und `file` ermittelt, um welche Art von Datei es sich handelt (Text, Programm, Bild), was bei unbekannten Dateien eine wichtige Vorsichtsmaßnahme ist.

```bash
seq 1 100 > zahlen.txt        # Testdatei mit den Zahlen 1 bis 100
head -n 3 zahlen.txt          # 1 2 3
tail -n 2 zahlen.txt          # 99 100
wc -l zahlen.txt              # 100 zahlen.txt
nl -ba zahlen.txt | head -n 3 # mit Zeilennummern
less -N zahlen.txt            # blaettern mit Nummern (q beendet)
file zahlen.txt               # zahlen.txt: ASCII text
cat -A klein.txt              # Sonderzeichen sichtbar machen
```

`seq 1 100` erzeugt die Zahlen von 1 bis 100, der Umleitungsoperator `>` schreibt sie in eine Datei (mehr dazu in Modul 6). `head -n 3` und `tail -n 2` liefern wie erwartet die ersten drei beziehungsweise letzten zwei Zeilen. `wc -l` zählt Zeilen. `nl -ba` nummeriert alle Zeilen, auch leere. `less -N` blendet Zeilennummern ein. `file` erkennt den Dateityp am Inhalt, nicht am Namen. `cat -A` macht Steuerzeichen sichtbar: Das Zeilenende wird als `$` dargestellt, Tabulatoren als `^I`; das hilft, wenn eine Datei mit unsichtbaren Zeichen Probleme macht, etwa Windows-Zeilenenden, die als `^M$` erscheinen.

Um dem Wachsen einer Logdatei zuzusehen, öffnen Sie zwei Terminals. Im ersten läuft `tail -f test.log`, im zweiten hängen Sie Zeilen an:

```bash
# Terminal 1:
touch test.log
tail -f test.log

# Terminal 2:
echo "Eintrag 1" >> test.log
echo "Eintrag 2" >> test.log
```

Sobald im zweiten Terminal eine Zeile angehängt wird (`>>` hängt an, `>` würde überschreiben), erscheint sie im ersten. Bei Logrotation, wenn die Datei umbenannt und neu angelegt wird, folgt `tail -F` (großes F) der neuen Datei, `tail -f` dagegen verliert sie. In `less` schaltet `Shift+F` in einen ähnlichen Verfolgungsmodus, den Strg+C wieder verlässt.

### Typische Fehler und Stolperfallen.

Falsch: `cat` auf eine große oder binäre Datei anwenden. Das flutet das Terminal und kann es durch Steuerzeichen durcheinanderbringen; mit `reset` lässt sich das Terminal wiederherstellen. Richtig: erst `file` fragen und `less` verwenden. Ein weiterer Fehler ist, `tail -f` zu vergessen zu beenden oder es auf einer rotierten Datei zu nutzen. Auch typisch ist der sogenannte „useless use of cat“, etwa `cat datei | grep x` statt `grep x datei`; er funktioniert, ist aber unnötig.

### Praxisbezug.

Bei der Fehlersuche liest man Logdateien unter `/var/log` mit `less` oder `tail`. Während eines Dienstneustarts läuft in einem zweiten Fenster `tail -f /var/log/syslog` (oder `journalctl -f`), um Meldungen sofort zu sehen. Für Konfigurationsdateien, die man nur sichten will, ohne sie zu verändern, ist `less` sicherer als ein Editor.

## 3.4 History und Wiederverwendung

Die Bash merkt sich Ihre Befehle in einer *History* (Befehlsverlauf). Sie ist im Arbeitsspeicher abgelegt und wird beim Beenden der Sitzung in die Datei `~/.bash_history` geschrieben. Wie viele Einträge im Speicher und in der Datei gehalten werden, steuern die Variablen `HISTSIZE` und `HISTFILESIZE`. Die Grundlagen der Bedienung (Pfeiltasten, Tabulator) kennen Sie aus Abschnitt 2.5; hier folgt die systematische Nutzung.

Mit `history` listet man den Verlauf mit laufenden Nummern auf. Wiederverwenden lassen sich die Einträge auf mehreren Wegen. Die *Pfeiltasten* hoch und runter blättern Zeile für Zeile. *Strg+R* startet die inkrementelle Rückwärtssuche: Man tippt ein Stichwort, und die Shell zeigt den zuletzt passenden Befehl; Enter führt ihn aus, Strg+R erneut sucht den nächsten Treffer, Esc oder Strg+G brechen ab. Die *History-Expansion* nutzt das Ausrufezeichen: `!!` wiederholt den letzten Befehl, `!n` den Befehl Nummer n, `!text` den letzten Befehl, der mit „text“ beginnt, und `!$` fügt das letzte Argument des vorherigen Befehls ein. Ein Klassiker ist `sudo !!`: Nach einem Fehler wegen fehlender Rechte wiederholt man den Befehl mit Administratorrechten.

```bash
history | tail -n 5          # letzte 5 Eintraege mit Nummer
!!                           # letzten Befehl wiederholen
!42                          # Befehl Nummer 42 (Nummer anpassen)
!ls                          # letzter Befehl, der mit ls begann
mkdir projekt
cd !$                        # !$ = projekt, also: cd projekt
echo "$HISTSIZE $HISTFILESIZE"
history -d 100               # Eintrag 100 loeschen
history -c                   # Verlauf dieser Sitzung leeren
```

Das Beispiel zeigt zuerst die letzten Einträge. `!!`, `!42` und `!ls` wiederholen Befehle, wobei die Shell den expandierten Befehl vor der Ausführung anzeigt. In der Kombination `mkdir projekt` und `cd !$` steht `!$` für das letzte Argument der Vorzeile, also `projekt`. Mit `history -d` lässt sich ein einzelner Eintrag löschen, mit `history -c` der gesamte Verlauf der laufenden Sitzung, was etwa nötig ist, wenn man versehentlich ein Passwort auf der Kommandozeile eingegeben hat. Beachten Sie, dass die History-Expansion nur in der interaktiven Shell funktioniert und nicht in Skripten.

Das Verhalten lässt sich in `~/.bashrc` anpassen:

```bash
export HISTSIZE=5000                 # Eintraege im Speicher
export HISTFILESIZE=10000            # Eintraege in der Datei
export HISTCONTROL=ignoredups:ignorespace   # keine Doppelten; Leerzeichen-Befehle nicht merken
export HISTTIMEFORMAT='%F %T  '      # Zeitstempel in der History
shopt -s histappend                  # mehrere Sitzungen haengen an statt zu ueberschreiben
```

Die Variable `HISTCONTROL` mit `ignorespace` bewirkt, dass Befehle, die mit einem Leerzeichen beginnen, nicht gespeichert werden; das ist praktisch für Eingaben, die man nicht im Verlauf haben möchte. `ignoredups` verhindert direkt aufeinanderfolgende Duplikate. `HISTTIMEFORMAT` fügt Datum und Uhrzeit hinzu, was bei der Rekonstruktion nützlich ist. `shopt -s histappend` sorgt dafür, dass gleichzeitig offene Terminals ihre Einträge anhängen, statt sich gegenseitig zu überschreiben.

### Typische Fehler und Stolperfallen.

Falsch: Geheimnisse wie Passwörter oder Tokens direkt in Befehle zu schreiben, etwa `mysql -pGeheim`; sie stehen danach im Klartext in `~/.bash_history`. Richtig: den Wert interaktiv eingeben lassen oder aus einer geschützten Datei lesen. Gefährlich ist auch blindes `!!`-Wiederholen nach langer Zeit, etwa `!rm`, weil Sie nicht wissen, welcher `rm`-Befehl zuletzt ausgeführt wurde. Prüfen Sie mit `history` oder `!rm:p` (zeigt den Befehl nur an, ohne ihn auszuführen), bevor Sie wiederholen.

### Praxisbezug.

In Sicherheitsvorfällen ist die History eine wichtige Spur, was ein Angreifer oder ein Kollege getan hat; deshalb schalten manche Umgebungen eine zentrale Protokollierung ein. Im Alltag spart Strg+R täglich Minuten: Wer einmal einen langen `rsync`- oder `docker`-Befehl getippt hat, findet ihn per Stichwort wieder.

## 3.5 Wildcards und Globbing

Wenn Sie viele Dateien auf einmal ansprechen wollen, schreiben Sie nicht jeden Namen aus, sondern ein *Muster*. Die Shell ersetzt das Muster durch die passenden Dateinamen. Diesen Vorgang nennt man *Globbing*, die Platzhalter heißen *Wildcards* (Jokerzeichen). Entscheidend: Die Ersetzung geschieht *in der Shell, bevor der Befehl startet*. Der Befehl selbst sieht nie das Sternchen, sondern nur die fertige Liste der Namen. Das erklärt viele scheinbar unerklärliche Effekte.

Die wichtigsten Muster: Das Sternchen `*` steht für beliebig viele (auch null) beliebige Zeichen; `*.txt` passt auf alle Namen, die auf `.txt` enden. Das Fragezeichen `?` steht für genau ein beliebiges Zeichen; `?.txt` passt auf `a.txt`, aber nicht auf `ab.txt`. Eckige Klammern `[...]` stehen für ein Zeichen aus einer Menge oder einem Bereich: `[ab].txt`, `[0-9]*`. Mit `[!...]` (oder `[^...]`) negiert man die Menge. Verwandt, aber kein echtes Globbing, ist die *Klammer-Expansion*: `{a,b}.txt` erzeugt unabhängig von vorhandenen Dateien die Wörter `a.txt` und `b.txt`. Ein wichtiges Detail: `*` und `?` passen *nicht* auf Namen, die mit einem Punkt beginnen (versteckte Dateien), und auch nicht auf den Schrägstrich.

Das folgende Beispiel legt Testdateien an und zeigt, was die Shell aus den Mustern macht. Die Ausgaben wurden so auf einem Testsystem erzeugt.

```bash
mkdir glob-test && cd glob-test
touch a.txt b.txt c.log "mein bericht.txt" .versteckt
mkdir ordner

echo *            # a.txt b.txt c.log mein bericht.txt ordner
echo *.txt        # a.txt b.txt mein bericht.txt
echo ?.txt        # a.txt b.txt
echo [ab].txt     # a.txt b.txt
echo [!a]*        # b.txt c.log mein bericht.txt ordner
echo {a,b}.txt    # a.txt b.txt   (Klammer-Expansion)
shopt -s dotglob  # versteckte Dateien einbeziehen
echo *            # .versteckt a.txt b.txt c.log ...
shopt -u dotglob
```

Die ersten Zeilen legen Dateien an, darunter eine mit Leerzeichen im Namen und eine versteckte. Mit `echo` lässt sich gefahrlos sehen, was die Shell ersetzt: Es gibt einfach die Argumente aus, die es erhalten hat. `*` liefert alle sichtbaren Namen, aber nicht `.versteckt`; `*.txt` die drei Textdateien; `?.txt` nur Namen mit genau einem Zeichen vor der Endung (`mein bericht.txt` fällt heraus); `[ab].txt` und `[!a]*` wählen nach Zeichenmengen. Die Klammer-Expansion erzeugt Wörter aus der Aufzählung, selbst wenn die Dateien nicht existieren. Mit `shopt -s dotglob` lässt sich das Verhalten ändern, `shopt -u dotglob` stellt es zurück. Zwei weitere nützliche Optionen sind `nullglob` (ein Muster ohne Treffer ergibt nichts statt des Musters selbst) und `globstar` (`**` geht rekursiv durch Unterverzeichnisse).

Die Wirkung auf gefährliche Befehle zeigt ein „Trockenlauf“-Trick: Stellen Sie `echo` vor einen Löschbefehl, um zu sehen, welche Dateien betroffen wären.

```bash
echo rm *.log          # zeigt nur, was geloescht WUERDE
rm -i *.log            # fragt vor jeder Datei nach
ls *.log               # erst ansehen, dann loeschen
rm *.log
```

Der erste Befehl führt nichts aus, sondern zeigt, in welche Befehlszeile die Shell das Muster umgewandelt hätte. `rm -i` fragt bei jeder Datei, ob sie wirklich gelöscht werden soll. Das ist die Grundgewohnheit, die Sie sich angewöhnen sollten: Erst mit `ls` oder `echo` das Muster prüfen, dann den eigentlichen Befehl.

### Typische Fehler und Stolperfallen.

Der berüchtigtste Fehler ist ein Leerzeichen an der falschen Stelle. Falsch: `rm * .log` löscht *alle* Dateien im Verzeichnis (das Sternchen steht allein) und versucht zusätzlich eine Datei `.log` zu löschen. Richtig: `rm *.log`. Noch folgenreicher ist `rm -rf /*` oder `rm -rf ~/ *` mit versehentlichem Leerzeichen. Ein weiterer Stolperstein: Ein Muster ohne Treffer bleibt in der Bash unverändert stehen, `ls *.xyz` sucht dann wörtlich nach einer Datei namens `*.xyz` und meldet einen Fehler. Und das Muster `*` trifft versteckte Dateien nicht; wer ein Verzeichnis „leeren“ will, übersieht diese.

### Praxisbezug.

Beim Aufräumen von Logdateien (`rm app-2025-*.log`), beim Umbenennen oder Kopieren ganzer Gruppen (`cp *.conf backup/`) und in Skripten sind Wildcards täglich im Einsatz. Wegen der Gefahren gilt in vielen Teams die Regel „erst `ls`, dann `rm`“.

> **Merke**
>
> Die Shell expandiert Wildcards, nicht der Befehl. `*` = beliebig viele Zeichen, `?` = genau ein Zeichen, `[...]` = ein Zeichen aus der Menge. Versteckte Dateien werden von `*` nicht erfasst. Vor `rm` das Muster mit `ls` oder `echo` prüfen.

## 3.6 Quoting und Escaping

Manche Zeichen haben für die Shell eine besondere Bedeutung: das Leerzeichen trennt Wörter, `*` und `?` sind Wildcards, `$` leitet Variablen ein, `;`, `&`, `|`, `<` und `>` steuern Befehle und Umleitungen, `#` beginnt einen Kommentar. Will man ein solches Zeichen *wörtlich* verwenden, muss man es vor der Shell schützen. Das heißt *Quoting* (Anführungszeichen) und *Escaping* (Maskieren).

Es gibt drei Mittel. **Einfache Anführungszeichen** `'...'` schützen *alles* im Inneren: Nichts wird ersetzt, weder Variablen noch Wildcards. **Doppelte Anführungszeichen** `"..."` schützen Leerzeichen und die meisten Sonderzeichen, erlauben aber weiterhin die Ersetzung von Variablen (`$NAME`), Befehlsausgaben (`$(befehl)`), arithmetischen Ausdrücken und dem Rückstrich. Der **Rückstrich** `\` maskiert genau das nächste Zeichen. Wichtig ist außerdem die Rolle der Wortzerlegung: Eine Variable *ohne* Anführungszeichen wird nach der Ersetzung an Leerzeichen in mehrere Wörter zerlegt und anschließend global ersetzt. Deshalb gilt die Faustregel: Variablen und Befehlsersetzungen immer in doppelte Anführungszeichen setzen.

Das beste Werkzeug, um zu verstehen, was die Shell einem Programm übergibt, ist ein Mini-Skript, das seine Argumente zählt und einzeln ausgibt. Speichern Sie es als `args.sh` und machen Sie es mit `chmod +x args.sh` ausführbar.

```bash
#!/bin/bash
# args.sh - zeigt, wie viele Argumente ankommen und welche
echo "Anzahl Argumente: $#"
i=1
for a in "$@"; do
    echo "  $i: [$a]"
    i=$((i+1))
done
```

Die Variable `$#` enthält die Zahl der Argumente, `"$@"` jedes Argument einzeln und unverändert. In der Schleife wird jedes Argument in eckigen Klammern ausgegeben, damit man Leerzeichen sieht. Nun probieren wir Quoting aus (Ausgaben auf einem Testsystem erzeugt, das Home-Verzeichnis ist dort `/root`):

```bash
./args.sh mein bericht.txt         # 2 Argumente: [mein] [bericht.txt]
./args.sh "mein bericht.txt"       # 1 Argument:  [mein bericht.txt]
f="mein bericht.txt"
./args.sh $f                       # 2 Argumente (zerlegt!)
./args.sh "$f"                     # 1 Argument  (richtig)
./args.sh '$HOME' "$HOME"          # [$HOME] und [/root]
./args.sh *.txt "*.txt"            # Dateinamen und woertlich [*.txt]
echo "Heute ist $(date +%A)"       # Befehlsersetzung in Anfuehrungszeichen
echo 'Heute ist $(date +%A)'       # einfache Anfuehrungszeichen: woertlich
echo "Ein \"Zitat\" und ein \$"    # maskierte Zeichen
echo 'Es ist Jim'"'"'s Rechner'    # einfaches Anfuehrungszeichen im Text
echo $'Zeile1\nZeile2'             # ANSI-C-Quoting: Zeilenumbruch
```

Die ersten vier Zeilen zeigen das Kernproblem: Ohne Anführungszeichen zerfällt `mein bericht.txt` in zwei Wörter, mit Anführungszeichen bleibt es ein Argument; das gilt auch für die Variable `$f`, daher das Gebot `"$f"`. In der fünften Zeile unterdrückt das einfache Anführungszeichen die Variablenersetzung, das doppelte erlaubt sie. In der sechsten Zeile wird `*.txt` ohne Schutz zu den Dateinamen expandiert, mit Anführungszeichen bleibt es der Text. Die Zeilen mit `date` verdeutlichen die Befehlsersetzung: Innerhalb doppelter Anführungszeichen wird sie ausgeführt, innerhalb einfacher nicht. Ein Rückstrich maskiert das Anführungszeichen oder das Dollarzeichen. Ein einfaches Anführungszeichen im Text lässt sich nicht innerhalb einfacher Anführungszeichen unterbringen; man beendet sie, fügt `"'"` ein und beginnt neu, wie in der vorletzten Zeile. Die Schreibweise `$'...'` interpretiert Escape-Folgen wie `\n` und `\t`.

### Typische Fehler und Stolperfallen.

Der häufigste Fehler: `rm $datei` ohne Anführungszeichen, wenn der Name Leerzeichen enthält. Aus `mein bericht.txt` wird dann `rm mein bericht.txt`, und Linux versucht, zwei Dateien `mein` und `bericht.txt` zu löschen. Falsch ist auch, typografische Anführungszeichen („“ oder ’ ’), die man aus Dokumenten kopiert, in der Shell zu verwenden: Sie sind keine Anführungszeichen für die Shell, und der Befehl scheitert mit rätselhaften Meldungen. Richtig sind nur das gerade `"` und `'`. Und: Innerhalb einfacher Anführungszeichen funktioniert kein Rückstrich-Escape.

### Praxisbezug.

Jedes Skript, das Dateinamen verarbeitet, muss Variablen quoten, denn Dateinamen mit Leerzeichen kommen im echten Leben ständig vor, etwa `Bericht Q3.xlsx` von Windows-Nutzern. Auch bei `ssh host "befehl"` und `grep "Muster mit Leerzeichen" datei` entscheidet das Quoting, was lokal und was am Ziel ausgewertet wird. Mehr dazu in Modul 11.

## 3.7 Exit Codes

Jeder Befehl meldet nach dem Ende einen *Rückgabewert* (Exit Code, Exit Status), eine Zahl zwischen 0 und 255. Die Konvention ist einheitlich: **0 bedeutet Erfolg**, jeder andere Wert bedeutet einen Fehler oder einen besonderen Zustand. Die Shell merkt sich den Wert des zuletzt ausgeführten Befehls in der Variable `$?`. Dass die Anzeige *nichts* anzeigt, bedeutet also nicht, dass alles gut ist; erst der Exit Code sagt es verbindlich.

Verbreitete Werte sind: 0 für Erfolg, 1 für einen allgemeinen Fehler, 2 für falsche Verwendung (viele Programme), 126 für „Datei nicht ausführbar“, 127 für „Befehl nicht gefunden“ und 128 plus Signalnummer, wenn ein Programm durch ein Signal beendet wurde; Strg+C (Signal 2) führt also zu 130. Programme dokumentieren ihre Werte im Abschnitt EXIT STATUS der Handbuchseite. Bei `grep` bedeutet 0 „Treffer gefunden“, 1 „kein Treffer“ und 2 „Fehler“. Das zeigt, dass ein Wert ungleich 0 nicht immer einen Fehler im engeren Sinn meint.

Mit Exit Codes steuert man Abläufe. `befehl1 && befehl2` führt den zweiten nur aus, wenn der erste erfolgreich war (Exit Code 0); `befehl1 || befehl2` nur dann, wenn der erste scheiterte. `befehl1; befehl2` führt beide unabhängig aus. Das Ausrufezeichen `!` negiert einen Status. Die Befehle `true` und `false` liefern konstant 0 beziehungsweise 1 und sind nützliche Testbausteine. In Skripten und im Befehl `if` wird der Exit Code als Wahrheitswert ausgewertet (mehr dazu in Modul 11).

```bash
ls /nichtda            # Fehlermeldung
echo $?                # 2
grep -q hallo a.txt    # -q: nichts ausgeben, nur Status
echo $?                # 1 (kein Treffer) oder 0 (Treffer)
nichtda                # command not found
echo $?                # 127
true;  echo $?         # 0
false; echo $?         # 1
bash -c 'exit 3'; echo $?     # 3

grep -q x b.txt && echo "gefunden" || echo "nicht gefunden"
mkdir neu && cd neu && echo "alles klar"
make-etwas || echo "Fehler: abgebrochen" >&2
```

Die Zeilen mit `$?` zeigen die Statuswerte von zuvor ausgeführten Befehlen. Wichtig: `$?` gilt immer für den *unmittelbar vorherigen* Befehl; schon das `echo` überschreibt ihn mit 0. Wollen Sie den Wert mehrfach verwenden, speichern Sie ihn: `rc=$?`. Die Option `-q` (quiet) bei `grep` unterdrückt die Ausgabe, sodass nur der Status zählt, ein gängiges Muster für Prüfungen. Die Kette `&&` und `||` ist als kompaktes „wenn-dann-sonst“ beliebt, hat aber eine Falle: Der `||`-Zweig läuft auch dann, wenn der `&&`-Zweig (hier `echo`) scheitern sollte. Die letzte Zeile schreibt die Fehlermeldung mit `>&2` auf den Fehlerkanal (Modul 6) und folgt damit der Konvention, Fehler nicht in die normale Ausgabe zu mischen.

```bash
false && echo A || echo B     # B
true  || echo C               # nichts: rechts wird nicht ausgefuehrt
ls | grep -q "x"; echo "${PIPESTATUS[@]}"   # Status aller Pipe-Teile
```

In einer Pipe (`|`) zählt standardmäßig nur der Status des letzten Befehls. Die Bash-Variable `PIPESTATUS` enthält die Werte aller Teile; mit `set -o pipefail` liefert die ganze Pipe den ersten von 0 verschiedenen Wert. Das ist in Skripten wichtig, damit ein Fehler am Anfang einer Kette nicht verschwindet.

### Typische Fehler und Stolperfallen.

Falsch: aus dem Fehlen einer Meldung auf Erfolg zu schließen. Richtig: den Exit Code prüfen. Falsch: `$?` erst nach einem weiteren Befehl auszulesen. Ein Stolperstein im Alltag ist, dass `grep` 1 liefert, wenn nichts gefunden wurde; wer Skripte mit `set -e` (Abbruch bei Fehler) schreibt, wird davon überrascht. Auch das Prompt-Verhalten, den Status des letzten Befehls anzuzeigen, wurde durch `PS1`-Anpassung manchmal verwechselt.

### Praxisbezug.

Automatisierungswerkzeuge, Cron-Jobs, Monitoring-Checks und CI/CD-Pipelines entscheiden anhand des Exit Codes, ob ein Schritt erfolgreich war. Ein Monitoring-Plugin im Nagios-Stil liefert 0 (OK), 1 (Warnung), 2 (kritisch) und 3 (unbekannt). Wer Skripte schreibt, die bei Fehlern mit einem Wert ungleich 0 enden, macht sie automatisierbar (siehe Abschnitt 11.5).

## 3.8 Alias und Shell-Komfort

Wer täglich dieselben langen Befehle tippt, sollte sie abkürzen. Das einfachste Mittel ist ein *Alias*, ein Kurzname für einen Befehl samt Optionen. Er wird mit `alias name='befehl'` festgelegt, die Shell ersetzt bei der Eingabe den Namen durch den Befehl. `alias` ohne Argumente listet alle definierten Aliase, `unalias name` entfernt einen. Auf vielen Systemen ist `ll` schon als `ls -alF` oder ähnlich vordefiniert, und häufig ist `ls` zu `ls --color=auto` aliasiert.

Ein Alias, den man im Terminal eingibt, gilt nur in dieser Sitzung. Dauerhaft wird er in `~/.bashrc` oder (bei Debian und Ubuntu empfohlen) in der Datei `~/.bash_aliases` eingetragen, die `.bashrc` einliest. Beachten Sie die Grenzen: Aliase gelten nur in interaktiven Shells und nicht in Skripten, und sie nehmen keine Parameter in der Mitte des Befehls. Für Fälle mit Parametern oder mehreren Zeilen sind *Shell-Funktionen* geeigneter, die ebenfalls in `~/.bashrc` stehen können.

```bash
alias ll='ls -alFh'             # Langformat mit lesbaren Groessen
alias ..='cd ..'
alias ...='cd ../..'
alias gs='git status'
alias rm='rm -i'                # Rueckfrage vor dem Loeschen
alias                           # alle Aliase anzeigen
type ll                         # ll is aliased to 'ls -alFh'
\ls /etc | head -n 3            # Alias umgehen (Rueckstrich)
command ls /etc | head -n 3     # ebenfalls ohne Alias
unalias gs                      # Alias entfernen

# Funktion mit Parameter, in ~/.bashrc:
mkcd() { mkdir -p -- "$1" && cd -- "$1"; }
```

Die Aliase `..` und `...` sparen Tipparbeit beim Hochwechseln; `alias rm='rm -i'` fügt Sicherheit hinzu. `type ll` verrät, dass `ll` ein Alias ist. Mit einem vorangestellten Rückstrich oder mit `command` lässt sich ein Alias einmalig umgehen. Die Funktion `mkcd` legt ein Verzeichnis an und wechselt hinein; `$1` ist das erste Argument, was bei einem Alias so nicht möglich wäre. Die Doppelbindestriche schützen vor Namen, die mit `-` beginnen, und die Anführungszeichen vor Leerzeichen. Nach einer Änderung in `.bashrc` lädt `source ~/.bashrc` die Datei neu.

Weitere Komfortfunktionen: Die Tabulator-Vervollständigung lässt sich mit dem Paket `bash-completion` auf Optionen und Argumente vieler Programme ausdehnen. `CDPATH` definiert Verzeichnisse, in denen `cd` nach Zielen sucht. Mit `set -o vi` schaltet man in der Eingabezeile auf vi-Tastenkürzel um, die Voreinstellung ist emacs-ähnlich. Strg+X Strg+E öffnet die aktuelle Zeile im Editor, praktisch bei langen Befehlen. Konfiguriert man Readline in `~/.inputrc`, etwa mit `set completion-ignore-case on`, wird die Vervollständigung unabhängig von der Groß- und Kleinschreibung.

### Typische Fehler und Stolperfallen.

Falsch: Aliase wie `alias rm='rm -rf'` anzulegen; sie verleiten zum Löschen ohne Rückfrage, und bei fremden Systemen ohne den Alias fehlt die gewohnte Absicherung. Falsch ist auch, einen Alias zu definieren, der einen existierenden Befehl in seiner Bedeutung verändert, und sich dann auf fremden Systemen zu wundern. Ein häufiger Anfängerfehler: den Alias im Terminal zu definieren und sich zu wundern, dass er nach dem Neustart verschwunden ist, weil er nicht in `.bashrc` steht. Und: Aliase wirken nicht in Skripten, ein Skript mit `ll` bricht ab.

### Praxisbezug.

Administratoren pflegen ihre persönlichen Einstellungen in sogenannten „Dotfiles“ (zum Beispiel in einem Git-Repository) und übertragen sie auf neue Systeme. Auf geteilten Servern vermeidet man jedoch, globale Aliase zu setzen, die das Verhalten für alle ändern. Bewährt ist: Abkürzungen im eigenen Konto, Skripte mit vollständigen Befehlen.

## Übungsaufgaben zu Modul 3

**Aufgabe 1.** Zerlegen Sie die Zeile `ls -lh --all /etc /var` in Kommando, Optionen und Argumente.

**Aufgabe 2.** Erklären Sie den Unterschied zwischen absolutem und relativem Pfad. Welches Verzeichnis meinen `.`, `..` und `~`?

**Aufgabe 3.** Welche Dateien liefert das Muster `[a-c]?.txt` im Verzeichnis mit `a1.txt`, `ab.txt`, `b.txt`, `cc.txt`, `d1.txt`? Begründen Sie.

**Aufgabe 4.** Warum ist `rm * .log` gefährlich und wie vermeiden Sie den Fehler?

**Aufgabe 5.** Erklären Sie den Unterschied zwischen `'$HOME'` und `"$HOME"`.

**Aufgabe 6.** Praktisch: Legen Sie mit einem Befehl den Verzeichnisbaum `kurs/modul3/uebungen` an, wechseln Sie hinein und zeigen Sie den absoluten Pfad an. Springen Sie danach mit einem Kurzbefehl zurück.

**Aufgabe 7.** Praktisch: Erzeugen Sie mit `seq` eine Datei mit den Zahlen 1 bis 50. Zeigen Sie die Zeilen 1 bis 5, die letzten 5 Zeilen und die Zeilenanzahl an.

**Aufgabe 8.** Praktisch und anspruchsvoll: Schreiben Sie ein Skript `pruefe.sh`, das als Argument einen Dateinamen erhält (auch mit Leerzeichen), mit `grep -q` nach dem Wort `ERROR` sucht, bei Treffer „Fehler gefunden“ ausgibt und mit dem Exit Code 1 endet, sonst „sauber“ ausgibt und mit 0 endet. Testen Sie beide Fälle und lesen Sie jeweils `$?` aus.

## Lösungen zu Modul 3

**Lösung 1.** Kommando: `ls`. Optionen: `-l`, `-h` (Kurzoptionen) und `--all` (Langoption). Argumente: `/etc` und `/var`.

**Lösung 2.** Ein absoluter Pfad beginnt mit `/` und gilt von überall; ein relativer Pfad gilt ausgehend vom aktuellen Verzeichnis. `.` ist das aktuelle Verzeichnis, `..` das übergeordnete, `~` das Home-Verzeichnis des Benutzers.

**Lösung 3.** Das Muster verlangt genau zwei Zeichen vor `.txt`, wobei das erste a, b oder c ist. Treffer: `a1.txt`, `ab.txt`, `cc.txt`. Nicht: `b.txt` (nur ein Zeichen), `d1.txt` (erstes Zeichen d).

**Lösung 4.** Das Leerzeichen trennt die Argumente, das Sternchen allein passt auf alle Dateien. Es werden alle sichtbaren Dateien und zusätzlich eine Datei `.log` behandelt. Vermeidung: `rm *.log`; vorher `ls *.log` oder `echo rm *.log` zur Kontrolle, bei Bedarf `rm -i`.

**Lösung 5.** In einfachen Anführungszeichen bleibt der Text wörtlich (`$HOME`), in doppelten ersetzt die Shell die Variable durch den Wert, etwa `/home/anna`.

**Lösung 6.** Eine mögliche Lösung:

```bash
mkdir -p kurs/modul3/uebungen && cd kurs/modul3/uebungen
pwd           # absoluter Pfad
cd -          # zurueck zum vorherigen Verzeichnis
```

`mkdir -p` legt alle Ebenen an, `&&` wechselt nur bei Erfolg, `pwd` zeigt den absoluten Pfad, `cd -` springt zurück.

**Lösung 7.** Eine mögliche Lösung:

```bash
seq 1 50 > zahlen.txt
head -n 5 zahlen.txt
tail -n 5 zahlen.txt
wc -l zahlen.txt
```

Die Ausgabe von `wc -l` ist `50 zahlen.txt`.

**Lösung 8.** Eine mögliche Lösung:

```bash
#!/bin/bash
# pruefe.sh - sucht ERROR in der uebergebenen Datei
if grep -q "ERROR" "$1"; then
    echo "Fehler gefunden"
    exit 1
else
    echo "sauber"
    exit 0
fi
```

Test: `./pruefe.sh "mein log.txt"; echo $?`. Das Quoting von `"$1"` ist entscheidend, damit Dateinamen mit Leerzeichen funktionieren. `grep -q` liefert 0 bei Treffer; das `if` wertet diesen Status aus. Gibt es die Datei nicht, liefert `grep` den Status 2 und das Skript meldet „sauber“; in der Praxis würde man dies zusätzlich mit `[ -r "$1" ]` prüfen.
