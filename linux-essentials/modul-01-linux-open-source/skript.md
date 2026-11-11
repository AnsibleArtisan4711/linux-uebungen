# Modul 01 - Linux und Open-Source-Grundlagen

> **Hinweis zu diesem Kapitel:** Das ist das Kapitel des Skripts „Linux Essentials – Lernmodule“, aus der LaTeX-Quelle in Markdown umgewandelt (Text und Listings unverändert, farbige Boxen als Zitatblöcke mit fettem Titel, Aufgaben und Lösungen als fortlaufend nummerierte Absätze). Laut Skript wurden die Beispiele, soweit es in einer Testumgebung möglich war, auf einem Ubuntu-24.04-System mit Bash ausprobiert; systemabhängige Ausgaben (Datum, Benutzernamen, Kernelversionen) sind Beispielausgaben. Für dieses Repository wurden die Listings **nicht erneut ausgeführt**. Befehle, die Daten löschen oder Systembereiche verändern, sind im Text gekennzeichnet; führen Sie sie nur in einer Übungsumgebung (zum Beispiel einer virtuellen Maschine) aus. Übersicht zum Modul: [README](README.md).

**Geplante Dauer:** 6 Stunden, **Priorität:** 1 (1 = höchste)

Dieses Modul legt das Fundament für den gesamten Kurs. Bevor wir Befehle tippen, müssen wir verstehen, *was* Linux eigentlich ist, wo es eingesetzt wird, unter welchen Bedingungen man es nutzen darf, warum es so viele Varianten gibt und wie die Teile eines Linux-Systems zusammenspielen. Wer diese Begriffe sicher beherrscht, versteht später auch, warum ein Befehl auf einem Rechner funktioniert und auf einem anderen nicht.

## Lerneinheiten dieses Moduls

| **Nr.** | **Lerneinheit**                            | **Dauer (h)** | **Prio** |
|--------:|:-------------------------------------------|--------------:|---------:|
|     1.1 | Linux-Einsatzbereiche                      |           0,8 |        1 |
|     1.2 | Open Source und Lizenzen                   |           0,8 |        1 |
|     1.3 | Distributionen vergleichen                 |           0,8 |        1 |
|     1.4 | Linux-Kernel und Userspace                 |           0,8 |        1 |
|     1.5 | GNU-Tools und POSIX                        |           0,8 |        1 |
|     1.6 | Linux in Virtualisierung und Cloud         |           0,8 |        1 |
|     1.7 | Dokumentation und Communities              |           0,8 |        1 |
|     1.8 | Zertifikatsrahmen Linux Essentials         |           0,8 |        1 |
|         | **Summe der Lerneinheiten**                |       **6,4** |          |
|         | **Dauer laut Blatt „Lehrplan in Modulen“** |       **6,0** |          |

**Hinweis zur Stundensumme:** Die acht Lerneinheiten ergeben im Detailblatt zusammen 6,4 Stunden, das Modulblatt nennt 6 Stunden. Die Abweichung von 0,4 Stunden entsteht offenbar durch Rundung im Lehrplan. Für die Planung gilt: Rechnen Sie mit etwa 6 bis 6,5 Stunden.

## 1.1 Linux-Einsatzbereiche

Wenn Menschen „Linux“ sagen, meinen sie im Alltag oft sehr Unterschiedliches: den Kernel, eine komplette Distribution, ein Smartphone-Betriebssystem oder den Server hinter einer Website. Streng genommen ist Linux zunächst nur der *Kernel*, also der Kern eines Betriebssystems, der Hardware verwaltet und Programmen Ressourcen zuteilt. Erst zusammen mit Systemwerkzeugen, Bibliotheken und Anwendungen entsteht ein nutzbares System. Genau diese Baukastenstruktur ist der Grund, warum Linux in so vielen Bereichen eingesetzt wird: Man kann den Kern klein halten und nur das dazupacken, was man braucht, oder ein riesiges Komplettpaket schnüren.

Im **Servereinsatz** ist Linux der Standard. Webserver, Datenbanken, Mailserver, Datei- und Druckserver, DNS- und DHCP-Dienste laufen in aller Regel auf Linux. Gründe dafür sind Stabilität im Dauerbetrieb, geringe Lizenzkosten, gute Fernwartung per SSH und die Tatsache, dass sich ein Server ohne grafische Oberfläche betreiben lässt, was Ressourcen und Angriffsfläche spart. Im **Desktopeinsatz** ist Linux als Arbeitsplatzsystem weniger verbreitet, dafür aber für Entwickler, Administratoren und im Bildungsbereich sehr beliebt. Im Bereich **Embedded** (eingebettete Systeme) steckt Linux in Routern, Smart-TVs, Industriesteuerungen, Netzwerkspeichern und Fahrzeugen. Hier werden oft stark abgespeckte Systeme gebaut, etwa mit Werkzeugen wie Yocto oder Buildroot oder mit dem Router-System OpenWrt. Der Kernel von **Android** basiert ebenfalls auf Linux, auch wenn die Benutzerumgebung darüber weitgehend eigene Wege geht. In der **Cloud** laufen die allermeisten virtuellen Maschinen und Container auf Linux-Basis, und selbst viele Verwaltungsdienste der großen Cloud-Anbieter sind darauf aufgebaut. Auch im Hochleistungsrechnen (Supercomputer) ist Linux nach allgemeiner Kenntnis das dominierende Betriebssystem; die aktuelle Zusammensetzung der Rangliste können Sie auf der Website des TOP500-Projekts selbst nachsehen.

Typische *Rollen* von Linux in IT-Umgebungen lassen sich grob so ordnen: Anwendungsplattform (Webserver, Applikationsserver, Datenbank), Infrastrukturdienst (DNS, DHCP, NTP, Proxy, Verzeichnisdienst), Netzwerkgerät (Router, Firewall, VPN-Gateway), Containerhost, Build- und Testserver in der Softwareentwicklung, Arbeitsplatz für Entwicklung und Administration sowie Steuerzentrale für IoT und Industrie. Wer als Administrator arbeitet, begegnet Linux fast zwangsläufig in mindestens zwei dieser Rollen.

Um ein unbekanntes System schnell einzuordnen, liest man ein paar Eckdaten aus. Das folgende Skript sammelt Kernel, Architektur, Rechnername, Anzahl der Prozessorkerne, Hauptspeicher und, falls vorhanden, die Virtualisierungsart. Es ist vollständig lauffähig; speichern Sie es als `eckdaten.sh` und rufen Sie es mit `bash eckdaten.sh` auf.

```bash
#!/bin/bash
# eckdaten.sh - kurze Bestandsaufnahme eines Linux-Systems
echo "Kernel:          $(uname -sr)"
echo "Architektur:     $(uname -m)"
echo "Rechnername:     $(hostname)"
echo "CPU-Kerne:       $(nproc)"
grep -E 'MemTotal|SwapTotal' /proc/meminfo
if command -v systemd-detect-virt >/dev/null 2>&1; then
    echo "Virtualisierung: $(systemd-detect-virt)"
else
    echo "Virtualisierung: unbekannt (systemd-detect-virt fehlt)"
fi
```

Zeile für Zeile bewirkt das Skript Folgendes: Die Zeile `#!/bin/bash` (Shebang) legt fest, dass die Bash das Skript ausführt. `uname -sr` liefert Kernelname und Kernelversion, `uname -m` die Prozessorarchitektur, zum Beispiel `x86_64` oder `aarch64`. `nproc` zählt die für den Prozess verfügbaren Rechenkerne. Die Datei `/proc/meminfo` ist keine echte Datei auf der Festplatte, sondern ein vom Kernel erzeugter Einblick in den Speicherzustand; `grep -E` filtert zwei Zeilen heraus. Der `if`-Block prüft zunächst mit `command -v`, ob das Werkzeug `systemd-detect-virt` existiert, und gibt dann `none` (echte Hardware), `kvm`, `vmware`, `docker` oder ähnliche Werte aus. Das Hineinschreiben der Fehlerausgabe nach `/dev/null` unterdrückt Meldungen, falls das Programm fehlt.

### Typische Fehler und Stolperfallen.

Ein häufiger Denkfehler lautet, „Linux“ sei ein einzelnes, einheitliches Produkt. Wer so denkt, wundert sich später, dass Anleitungen für Ubuntu auf einem Red-Hat-System nicht funktionieren. Ebenso falsch ist die Annahme, Linux sei nur für Experten gedacht oder nur auf Servern sinnvoll. Falsch gedacht: „Android ist kein Linux, weil es keine Shell zeigt.“ Richtig: Android nutzt den Linux-Kernel, setzt aber auf einer eigenen Benutzerumgebung auf, und die übliche GNU-Werkzeugsammlung fehlt dort in der Regel.

### Praxisbezug.

In einem typischen Projekt fragt der Kunde nach „einem Linux-Server“. Gute Administratoren klären dann sofort: Welche Aufgabe soll er erfüllen, welche Distribution passt zur vorhandenen Betriebsumgebung, wie lange muss das System unterstützt werden und wer pflegt es? Die Wahl des Einsatzbereichs bestimmt Größe, Härtung und Wartungsaufwand.

> **Merke**
>
> Linux ist im engeren Sinn der Kernel. Im Alltag bezeichnet man mit „Linux“ meist ein komplettes System aus Kernel, Systemwerkzeugen und Anwendungen. Welche Variante gemeint ist, muss man im Zweifel nachfragen.

## 1.2 Open Source und Lizenzen

Software besteht aus Quellcode, also dem von Menschen lesbaren Programmtext, und aus dem daraus übersetzten Binärprogramm, das der Rechner ausführt. Bei *proprietärer* Software erhalten Nutzer nur das Binärprogramm und dürfen es nur unter den Bedingungen des Herstellers verwenden. Bei *Open-Source-Software* liegt der Quellcode offen, und die Lizenz erlaubt es, ihn zu lesen, zu verändern und weiterzugeben. Der Begriff *freie Software* (Free Software) stammt von der Free Software Foundation und betont vier Freiheiten: das Programm für jeden Zweck auszuführen, seine Funktionsweise zu studieren und anzupassen, Kopien weiterzugeben und veränderte Versionen zu verbreiten. „Frei“ bezieht sich dabei auf Freiheit, nicht auf den Preis. Software kann frei und trotzdem kostenpflichtig sein, und kostenlose Software ist nicht automatisch frei.

Die rechtliche Grundlage ist die *Lizenz*. Ohne Lizenz dürfte man fremden Code gar nicht nutzen, denn nach dem Urheberrecht liegen alle Rechte beim Urheber. Drei Lizenzfamilien sollten Sie für die Praxis unterscheiden können. Die **GNU General Public License (GPL)** ist eine sogenannte Copyleft-Lizenz: Wer GPL-Software verändert und weitergibt, muss die Änderungen ebenfalls unter der GPL und mit Quellcode zur Verfügung stellen. Das „Copyleft“ sorgt also dafür, dass die Freiheiten erhalten bleiben. Der Linux-Kernel steht unter GPL Version 2. Die **MIT-Lizenz** ist eine sehr kurze, permissive Lizenz: Man darf den Code praktisch beliebig verwenden, auch in proprietären Produkten, muss aber den Urheberrechtsvermerk und den Lizenztext beibehalten, und es gibt keine Gewährleistung. Die **Apache-Lizenz 2.0** ist ebenfalls permissiv, regelt aber zusätzlich ausdrücklich Patentrechte und verlangt Hinweise auf Änderungen. Verwandt sind die BSD-Lizenzen, die ebenfalls permissiv sind.

Der Begriff *Distribution* taucht hier wieder auf, weil eine Distribution tausende Pakete mit sehr unterschiedlichen Lizenzen bündelt. Die Community rund um ein Projekt besteht aus Entwicklern, Dokumentationsautoren, Testern und Anwendern, die Fehler melden, Änderungen vorschlagen und sich gegenseitig helfen. Dass Quellcode offen ist, bedeutet nicht, dass jeder alles ändern darf: Änderungen am offiziellen Projekt prüfen sogenannte Maintainer, bevor sie aufgenommen werden.

Sie können die Lizenzen auf einem Debian- oder Ubuntu-System direkt nachlesen. Das folgende Beispiel zeigt, wie Sie herausfinden, unter welcher Lizenz ein installiertes Programm steht.

```bash
# Lizenztexte, die das System selbst mitbringt
ls /usr/share/common-licenses/

# Kopierrechte-Datei eines Pakets (hier: bash)
less /usr/share/doc/bash/copyright

# Die ersten Zeilen der GPL-3 ansehen
head -n 12 /usr/share/common-licenses/GPL-3
```

Der erste Befehl listet die Standardlizenzen auf, die Debian-Systeme mitliefern, darunter GPL, LGPL, Apache-2.0 und BSD. Der zweite öffnet die Datei `copyright` des Pakets `bash`. Debian-Pakete dokumentieren dort für jede Quelldatei Urheber und Lizenz, was für Compliance-Prüfungen wichtig ist. Der dritte Befehl zeigt mit `head` die ersten zwölf Zeilen der GPL-3. Auf Red-Hat-Systemen finden Sie vergleichbare Informationen mit `rpm -qi bash`, wo das Feld `License` die Lizenz benennt.

### Typische Fehler und Stolperfallen.

Falsch ist die Behauptung „Open Source heißt, ich darf alles damit machen“. Richtig ist: Die Lizenz legt Pflichten fest. Wer GPL-Code in ein eigenes Produkt einbindet und verteilt, muss unter Umständen den gesamten Quellcode seines Produkts offenlegen. Ein zweiter Irrtum: „Open Source ist unsicher, weil jeder den Code sieht.“ Offener Code kann geprüft werden, was Fehler oft schneller sichtbar macht, doch Sicherheit hängt von Pflege und Prüfung ab, nicht von der Lizenz allein. Ebenso ist „kostenlos“ nicht gleich „frei“.

### Praxisbezug.

In Unternehmen prüft eine Compliance-Abteilung, welche Komponenten in ein Produkt einfließen und unter welchen Lizenzen sie stehen. Entwickler pflegen dazu Listen der verwendeten Bibliotheken (oft als „Software Bill of Materials“ bezeichnet). Wer Linux-Server betreibt, muss das selten juristisch durchdringen, sollte aber wissen, wo er die Lizenzangaben findet und dass sie Pflichten begründen können.

> **Ergänzung aus der Nachrecherche**
>
> Rechtliche Bewertungen von Lizenzen hängen vom Einzelfall und vom jeweiligen Rechtsraum ab. Die Hinweise in diesem Skript sind eine fachliche Einführung und *keine Rechtsberatung*. Für verbindliche Aussagen wenden Sie sich an eine Rechtsabteilung oder eine Fachanwältin.

## 1.3 Distributionen vergleichen

Eine *Distribution* ist eine zusammengestellte, getestete und gepflegte Sammlung aus Kernel, Systemwerkzeugen, Installationsprogramm, Paketverwaltung und Anwendungen. Weil all diese Teile frei kombinierbar sind, existieren hunderte Distributionen. Für die Praxis genügt es, die großen *Familien* zu kennen, denn sie unterscheiden sich vor allem in drei Dingen: dem Paketformat samt Paketverwaltung, dem Release-Modell und den Standardwerkzeugen.

Die **Debian-Familie** umfasst Debian selbst und darauf aufbauende Systeme wie Ubuntu und Linux Mint. Sie nutzt das Paketformat `.deb` und die Werkzeuge `apt` und `dpkg`. Debian gilt als sehr stabil und konservativ. Die **Red-Hat-Familie** umfasst Red Hat Enterprise Linux (RHEL), das gemeinschaftlich entwickelte Fedora sowie RHEL-kompatible Nachbauten wie AlmaLinux und Rocky Linux. Sie nutzt das Format `.rpm` und die Werkzeuge `dnf` und `rpm`. Die **SUSE-Familie** mit SUSE Linux Enterprise und openSUSE verwendet ebenfalls RPM, aber den Paketmanager `zypper`. **Arch Linux** verfolgt ein anderes Konzept: Es ist schlank, aktuell und wird laufend aktualisiert, mit dem Paketmanager `pacman`; Nutzer bauen ihr System selbst zusammen.

Beim *Release-Modell* unterscheidet man *Rolling Release* und *feste Releases*. Bei Rolling Release (Arch, openSUSE Tumbleweed) gibt es keine Versionssprünge, sondern laufend neue Paketstände. Bei festen Releases erscheinen Versionen in einem Rhythmus, und jede Version wird für einen definierten Zeitraum mit Sicherheitsupdates versorgt. Dazu kommt der Begriff *Long Term Support (LTS)*: eine Version mit besonders langer Pflege, die sich für Server eignet.

> **Ergänzung aus der Nachrecherche**
>
> Stand der Abfrage am 24.10.2026: Laut der Fehlerseite (Errata) des Debian-Projekts ist die aktuelle stabile Version Debian 13 mit dem Codenamen „trixie“; als jüngste Zwischenversion (Point Release) ist dort 13.7 vom 12. September 2026 aufgeführt. Ubuntu 26.04 LTS „Resolute Raccoon“ erschien laut den Release Notes am 23. April 2026 und wird fünf Jahre bis April 2031 gepflegt; mit dem kostenpflichtigen Programm Ubuntu Pro ist eine Verlängerung auf zehn Jahre (ESM) möglich. Für RHEL 10 beschreibt die Lebenszyklus-Seite von Red Hat fünf Jahre Full Support, fünf Jahre Maintenance Support und vier Jahre Extended Life Cycle. Konkrete Daten ändern sich laufend, prüfen Sie sie deshalb stets auf den Herstellerseiten.

Wie sieht ein Vergleich in der Praxis aus? Jede Distribution kennzeichnet sich in der Datei `/etc/os-release`, die ein einheitliches Format hat und daher auch von Skripten ausgewertet werden kann. Das folgende Beispiel liest die Datei und wählt anhand der Distributionsfamilie den passenden Befehl zum Installieren eines Pakets.

```bash
#!/bin/bash
# installiere.sh - zeigt, welcher Paketbefehl zur Distribution passt
. /etc/os-release
echo "System: $PRETTY_NAME"

case "$ID $ID_LIKE" in
    *debian*|*ubuntu*) echo "Installieren mit: sudo apt install tree" ;;
    *rhel*|*fedora*)   echo "Installieren mit: sudo dnf install tree" ;;
    *suse*)            echo "Installieren mit: sudo zypper install tree" ;;
    *arch*)            echo "Installieren mit: sudo pacman -S tree" ;;
    *)                 echo "Unbekannte Distribution: Dokumentation lesen" ;;
esac
```

Die Zeile `. /etc/os-release` (Punkt, Leerzeichen, Dateiname) liest die Datei in die laufende Shell ein, sodass Variablen wie `ID`, `ID_LIKE` und `PRETTY_NAME` zur Verfügung stehen. `ID` nennt die Distribution (zum Beispiel `ubuntu`), `ID_LIKE` nennt verwandte Familien (bei Ubuntu `debian`). Die `case`-Anweisung vergleicht den zusammengesetzten Text mit Mustern; die Sternchen stehen für beliebigen Text davor und danach, das Semikolon-Paar `;;` schließt jeden Zweig ab. So funktioniert das Skript auch auf Derivaten, die sich nur über `ID_LIKE` zu erkennen geben.

### Typische Fehler und Stolperfallen.

Der häufigste Fehler ist, Befehle aus einer Anleitung für Distribution A blind auf Distribution B zu übertragen. Falsch: `sudo apt install httpd` auf einem Fedora-System. Richtig: `sudo dnf install httpd`. Ein zweiter Fehler besteht darin, für einen Produktionsserver eine kurzlebige Version zu wählen, die nach neun Monaten keine Updates mehr erhält. Und: Paketnamen unterscheiden sich, der Webserver heißt unter Debian `apache2`, unter Red Hat `httpd`.

### Praxisbezug.

Unternehmen standardisieren meist auf eine oder zwei Distributionen, damit Know-how, Automatisierung und Support einheitlich bleiben. Die Entscheidung hängt von Herstellersupport, Zertifizierungen für Fachsoftware, Lebenszyklus und vorhandenem Wissen im Team ab.

## 1.4 Linux-Kernel und Userspace

Ein Betriebssystem ist in Schichten aufgebaut. Ganz unten liegt die Hardware: Prozessor, Speicher, Festplatten, Netzwerkkarten. Darüber sitzt der *Kernel*. Er läuft in einem privilegierten Modus und übernimmt vier Hauptaufgaben: Prozessverwaltung (wer darf wann rechnen), Speicherverwaltung (wer bekommt welchen Arbeitsspeicher), Gerätezugriff über Treiber und das Bereitstellen von Dateisystemen und Netzwerkprotokollen. Alles oberhalb des Kernels nennt man *Userspace* (Benutzerraum). Dort laufen Shell, Systemwerkzeuge, Dienste und Anwendungen. Programme im Userspace dürfen die Hardware nicht direkt ansprechen, sondern bitten den Kernel über sogenannte *Systemaufrufe* (System Calls) um Dienste, etwa „öffne diese Datei“ oder „sende diese Daten“.

Diese Trennung hat einen Zweck: Stürzt ein Anwendungsprogramm ab, bleibt der Kernel unberührt und das System läuft weiter. Und der Kernel kann jedem Prozess nur das erlauben, was ihm zusteht, was die Grundlage für Rechtevergabe und Sicherheit ist. Der Linux-Kernel ist *modular*: Treiber und manche Funktionen sind Kernelmodule, die bei Bedarf geladen und entladen werden.

Zum Userspace gehören die *Shell* (Kommandointerpreter, etwa Bash), die Systemwerkzeuge (`ls`, `cp`, `grep`), das Init-System (heute meist `systemd`), das als erster Prozess alle weiteren Dienste startet, sowie Bibliotheken wie die GNU C Library (glibc), auf denen praktisch alle Programme aufbauen. Der Begriff *Dienst* (Service oder Daemon) bezeichnet ein Programm, das im Hintergrund läuft, etwa der SSH-Server.

> **Ergänzung aus der Nachrecherche**
>
> Stand der Abfrage am 24.10.2026: Auf kernel.org waren als Mainline- und aktuelle Stable-Version 7.3 sowie als Langzeit-Zweige (longterm) 6.18, 6.12, 6.6, 6.1, 5.15 und 5.10 aufgeführt. Distributionen liefern häufig eine ältere Kernel-Linie aus und pflegen sie selbst weiter, sodass die Versionsnummer allein nicht aussagt, welche Korrekturen enthalten sind. Die Zahlen veralten schnell, prüfen Sie sie bei Bedarf auf `kernel.org`.

Die folgenden Befehle machen die Trennung sichtbar. Führen Sie sie nacheinander in einem Terminal aus und beobachten Sie, welche Informationen vom Kernel und welche vom Userspace stammen.

```bash
uname -r                  # Version des laufenden Kernels
ps -p 1 -o pid,comm       # Prozess 1: das Init-System
ls /proc | head -n 15     # vom Kernel erzeugte Pseudo-Dateien
lsmod | head -n 5         # geladene Kernelmodule
cat /proc/version         # Kernel-Version samt Compiler-Angabe
dmesg | tail -n 5         # letzte Kernel-Meldungen (evtl. mit sudo)
```

`uname -r` gibt die Kernelversion aus, zum Beispiel `6.8.0-45-generic`. `ps -p 1` zeigt den Prozess mit der Nummer 1; auf modernen Systemen heißt er `systemd`. Er ist der Vorfahre aller anderen Prozesse. Das Verzeichnis `/proc` ist ein virtuelles Dateisystem, das der Kernel zur Laufzeit erzeugt: Jede Zahl darin entspricht einem laufenden Prozess, daneben gibt es Dateien wie `cpuinfo`. `lsmod` listet die geladenen Module. `dmesg` gibt den Kernel-Ringpuffer aus, in dem Treibermeldungen und Hardwareerkennung stehen. Auf manchen Systemen darf nur `root` `dmesg` lesen; dann hilft `sudo dmesg`.

### Typische Fehler und Stolperfallen.

Ein klassischer Fehler: Kernel und Distribution zu verwechseln. Falsch: „Ich habe Linux 6.8 installiert, also habe ich Ubuntu 6.8.“ Richtig: Kernel und Distribution haben unabhängige Versionsnummern. Ebenso falsch ist die Annahme, `/proc` belege Plattenplatz; es existiert nur im Arbeitsspeicher. Und: Wer Dateien in `/proc` oder `/sys` „aus Versehen“ beschreibt, kann Kernel-Parameter ändern, deshalb nur mit Bedacht und als `root`.

### Praxisbezug.

Beim Troubleshooting entscheidet die Frage „liegt das Problem im Kernel oder im Userspace?“ über die nächsten Schritte. Meldet `dmesg` Hardwarefehler, ist es ein Treiber- oder Hardwareproblem; stürzt nur eine Anwendung ab, schaut man in deren Logs. Auch Updates trennen beide Welten: Kernel-Updates verlangen einen Neustart (oder Live-Patching), die meisten Userspace-Updates nicht.

## 1.5 GNU-Tools und POSIX

Ein Kernel allein nützt wenig, man braucht Werkzeuge, um mit ihm zu arbeiten. Diese kamen größtenteils aus dem *GNU-Projekt*, das Richard Stallman 1983 startete, um ein vollständig freies, Unix-ähnliches Betriebssystem zu schaffen. Der Kernel fehlte dem GNU-Projekt lange; als Linus Torvalds Anfang der 1990er-Jahre den Linux-Kernel veröffentlichte, ergänzten sich beide Teile. Deshalb sprechen manche Quellen von „GNU/Linux“. Zu den GNU-Werkzeugen gehören die Bash, die Sammlung der Coreutils (`ls`, `cp`, `mv`, `cat` und viele mehr), `grep`, `sed`, `tar`, der Compiler GCC und die C-Bibliothek glibc.

Diese Werkzeuge folgen einer Philosophie, die aus der Unix-Tradition stammt: Jedes Programm erledigt *eine* Aufgabe gut, Programme sprechen über Textströme miteinander und lassen sich zu Ketten verbinden. Diese Idee wird uns in Modul 6 (Pipes) wieder begegnen.

**POSIX** (Portable Operating System Interface) ist eine von IEEE und The Open Group gepflegte Familie von Standards. Sie legt fest, welche Programmierschnittstellen, welche Shell-Syntax und welche Kommandozeilenwerkzeuge ein Unix-artiges System bieten soll. Das Ziel ist *Portabilität*: Ein Skript oder Programm, das sich an POSIX hält, läuft auf verschiedenen Systemen, etwa Linux, BSD und macOS, ohne Änderungen. In der Praxis sind Linux-Distributionen weitgehend, aber nicht vollständig POSIX-konform. Wichtig für Skripte ist die Unterscheidung zwischen der POSIX-Shell (`sh`) und Erweiterungen der Bash (sogenannte „Bashismen“), zum Beispiel doppelte eckige Klammern `[[ ]]` oder Arrays.

Ob ein Werkzeug von GNU stammt oder aus einer anderen Quelle (etwa BusyBox oder BSD), erkennen Sie oft an den Optionen. Das folgende Beispiel untersucht, welche Programme hinter einem Befehl stecken.

```bash
type ls                       # Alias, Builtin oder Programm?
command -v grep               # Pfad des Programms
ls --version | head -n 1      # GNU coreutils meldet sich so
readlink -f /bin/sh           # worauf zeigt sh?
echo 'x=1; [[ $x -eq 1 ]] && echo ja' | sh   # Bashismus in sh
echo 'x=1; [ "$x" -eq 1 ] && echo ja' | sh   # POSIX-konform
```

`type ls` verrät, ob `ls` ein Alias, ein Shell-Builtin oder eine Datei auf der Platte ist. `command -v` liefert den vollen Pfad. Die Ausgabe von `ls --version` beginnt auf GNU-Systemen mit „ls (GNU coreutils)“; auf BSD-Systemen schlägt die Option fehl. `readlink -f /bin/sh` zeigt, welche Shell hinter `sh` steckt: Auf Debian und Ubuntu ist es die schlanke `dash`, auf Red Hat die Bash im POSIX-Modus. Die beiden letzten Zeilen zeigen den Unterschied: Der Test mit doppelten Klammern ist eine Bash-Erweiterung und kann in einer strengen POSIX-Shell scheitern, der Test mit einfachen Klammern funktioniert überall.

### Typische Fehler und Stolperfallen.

Ein oft gemachter Fehler: ein Skript mit `#!/bin/sh` beginnen, aber Bash-Funktionen nutzen. Auf Ubuntu führt das zu Meldungen wie „\[\[: not found“. Die Lösung lautet: entweder `#!/bin/bash` verwenden oder sich an POSIX halten. Ein zweiter Fehler: Auf macOS oder BusyBox-Systemen funktionieren GNU-Optionen nicht, zum Beispiel `sed -i` verhält sich dort anders.

### Praxisbezug.

In Container-Images auf Basis von Alpine Linux steckt BusyBox statt der GNU Coreutils. Wer dort ein Skript ausführen will, das GNU-Optionen voraussetzt, erlebt Überraschungen. Deshalb gilt in der Automatisierung: Zielumgebung kennen und entweder portabel (POSIX) schreiben oder die Voraussetzungen dokumentieren.

## 1.6 Linux in Virtualisierung und Cloud

Mit *Virtualisierung* lässt man mehrere voneinander getrennte Systeme auf einem physischen Rechner laufen. Eine **virtuelle Maschine (VM)** simuliert einen kompletten Rechner mit eigenem Kernel. Ein *Hypervisor* (zum Beispiel KVM, VMware, Hyper-V oder VirtualBox) verteilt die Hardware auf die VMs. Der Vorteil: starke Isolation und die Möglichkeit, völlig verschiedene Betriebssysteme parallel zu betreiben. Der Nachteil: Jede VM bringt einen eigenen Kernel mit und braucht entsprechend Speicher und Startzeit.

**Container** gehen einen anderen Weg. Sie teilen sich den Kernel des Hosts und trennen Prozesse nur mithilfe von Kernelfunktionen: *Namespaces* sorgen dafür, dass ein Prozess nur „seine“ Prozesse, Netzwerke und Dateisysteme sieht, und *Control Groups (cgroups)* begrenzen Ressourcen wie CPU und Speicher. Ein Container startet in Sekundenbruchteilen und ist sehr leichtgewichtig, bietet aber eine schwächere Isolation als eine VM, weil alle Container denselben Kernel nutzen. Typische Werkzeuge sind Docker und Podman. Wichtig: Ein Linux-Container braucht einen Linux-Kernel; auf Windows oder macOS läuft dahinter im Hintergrund eine kleine Linux-VM.

Ein **Cloud-Image** ist ein vorbereitetes Abbild eines Systems (zum Beispiel ein Ubuntu-Server-Image), aus dem der Cloud-Anbieter beim Klick auf „Instanz erstellen“ in Sekunden eine laufende VM erzeugt. Beim ersten Start konfiguriert ein Werkzeug wie `cloud-init` Rechnername, Benutzer und SSH-Schlüssel. Weil Instanzen jederzeit neu erstellt werden können, behandelt man sie zunehmend als austauschbar („Cattle, not Pets“). Für Labs und Testumgebungen ist das ideal: Man baut ein System, probiert aus, löscht es und startet frisch.

Das folgende Beispiel zeigt, wie Sie auf dem eigenen Rechner feststellen, in welcher Umgebung Sie sich befinden, und wie ein Container Kernel und Dateisystem mit dem Host teilt. Der zweite Teil setzt eine installierte Docker- oder Podman-Umgebung voraus.

```bash
# Wo laufe ich?
systemd-detect-virt            # none, kvm, vmware, docker, wsl ...
systemd-detect-virt --container
cat /proc/1/cgroup | head -n 3

# Ein Container teilt den Kernel des Hosts (Docker oder Podman noetig)
uname -r
docker run --rm alpine uname -r      # gleiche Kernelversion wie oben
docker run --rm alpine cat /etc/os-release | head -n 2
```

`systemd-detect-virt` gibt `none` auf echter Hardware zurück und andernfalls die erkannte Technik; die Option `--container` fragt gezielt nach Containern. Der Blick in `/proc/1/cgroup` zeigt die Zugehörigkeit des ersten Prozesses zu Kontrollgruppen. Die `docker run`-Zeilen starten einen kurzlebigen Alpine-Container (`--rm` löscht ihn danach): Die Kernelversion stimmt mit der des Hosts überein, die `os-release` dagegen zeigt Alpine. Genau das ist das Merkmal von Containern: eigene Userspace-Umgebung, gemeinsamer Kernel.

### Typische Fehler und Stolperfallen.

Falsch ist die Aussage „Ein Container ist eine kleine VM“. Richtig: Ein Container ist ein isolierter Prozess auf dem Host-Kernel. Daraus folgt, dass ein Kernel-Sicherheitsproblem alle Container auf dem Host betreffen kann. Ein weiterer Stolperstein ist Datenverlust: Daten im Dateisystem eines Containers verschwinden mit ihm, wenn man sie nicht in einem Volume ablegt. Auch bei Cloud-Instanzen gilt: Wer ein „Standard-Image“ ohne Härtung ins Internet stellt, wird schnell angegriffen.

### Praxisbezug.

In der Ausbildung und im Entwicklungsalltag nutzt man VMs und Container, um gefahrlos zu üben. Eine VM mit Snapshot lässt sich nach einem Fehlversuch in Sekunden zurücksetzen. In der Cloud bezahlt man nach Nutzung; vergessene Instanzen kosten Geld, deshalb gehört das Aufräumen zum Lab-Betrieb.

> **Merke**
>
> VM: eigener Kernel, starke Isolation, schwerer. Container: gemeinsamer Kernel, leichtgewichtig, schwächere Isolation. Cloud-Image: vorbereitete Vorlage, aus der Instanzen erzeugt werden.

## 1.7 Dokumentation und Communities

Niemand kennt alle Optionen aller Befehle auswendig, und das ist auch nicht nötig. Entscheidend ist, schnell zuverlässige Dokumentation zu finden. Linux bringt dafür viele Quellen direkt mit. Die klassische ist die *Handbuchseite* (man page), aufgerufen mit `man`. Handbuchseiten sind in nummerierte Abschnitte (Sections) gegliedert: 1 für Benutzerbefehle, 5 für Dateiformate und Konfigurationsdateien, 8 für Administrationsbefehle, daneben gibt es unter anderem Abschnitt 2 (Systemaufrufe), 3 (Bibliotheksfunktionen) und 7 (Überblicke). Daher schreibt man etwa `passwd(1)` für den Befehl und `passwd(5)` für die Datei `/etc/passwd`. Das Format *info* bietet teils ausführlichere, verlinkte Handbücher der GNU-Werkzeuge. Im Verzeichnis `/usr/share/doc` legen viele Pakete zusätzliche Dokumente, Beispiele und Lizenzhinweise ab. Außerdem zeigen die meisten Programme mit `--help` eine Kurzübersicht.

Daneben gibt es Online-Quellen: die offiziellen Dokumentationen der Distributionen und Projekte, Wikis, Foren, Frage-und-Antwort-Seiten und Mailinglisten. Sie sind oft aktueller und anschaulicher, aber ihre Qualität schwankt. Zur *Einschätzung von Quellen* helfen einfache Fragen: Stammt die Information vom Projekt oder Hersteller selbst? Wann wurde sie zuletzt aktualisiert und passt sie zu meiner Version? Ist erklärt, *warum* etwas funktioniert, oder wird nur ein Befehl zum Kopieren angeboten? Und: Würde ich den Befehl auch dann ausführen, wenn ich ihn nicht verstehe? Letzteres sollte man verneinen; besonders Befehle mit `sudo`, `rm` oder Pipes in eine Shell bedürfen vorheriger Prüfung.

Die *Community* bildet das soziale Rückgrat von Open Source. Gute Fragen enthalten die Distribution und Version, den exakten Befehl, die vollständige Fehlermeldung und eine Beschreibung dessen, was man bereits versucht hat. Wer so fragt, bekommt schneller hilfreiche Antworten. Ebenso gehört es zur Kultur, Fehler zu melden, Dokumentation zu verbessern und Antworten zu teilen.

```bash
man ls                    # Handbuchseite von ls (mit q beenden)
man 5 passwd              # Abschnitt 5: Dateiformat von /etc/passwd
man -k partition          # Stichwortsuche in den Kurzbeschreibungen
apropos "copy files"      # wie man -k
ls --help | less          # Kurzhilfe des Programms
info coreutils            # ausfuehrliches GNU-Handbuch
ls /usr/share/doc | head  # zusaetzliche Paketdokumentation
```

Mit `man ls` öffnet sich die Seite in einem Pager; Sie blättern mit Leertaste, suchen mit `/Begriff`, springen mit `n` zum nächsten Treffer und beenden mit `q`. Der Zusatz `5` wählt einen bestimmten Abschnitt, was nötig ist, wenn ein Name in mehreren Abschnitten vorkommt. `man -k` und `apropos` durchsuchen die Kurzbeschreibungen aller Seiten, ideal, wenn man den Befehlsnamen nicht kennt; fehlt die Datenbank, erzeugt `sudo mandb` sie. Falls `man` nicht installiert ist (in minimalen Container-Images üblich), installieren Sie das Paket `man-db`.

### Typische Fehler und Stolperfallen.

Ein häufiger Fehler ist, Anleitungen für eine andere Version zu befolgen. Falsch: Eine Forenantwort von vor zehn Jahren für `ifconfig` unbesehen übernehmen, obwohl das Paket auf dem System gar nicht mehr installiert ist. Richtig: Neuere Befehle wie `ip` nutzen und Handbuchseiten der *eigenen* Version lesen. Ein zweiter Fehler ist, `man`-Seiten nur zu überfliegen: Das Wichtigste steht oft im Abschnitt „Examples“ oder „Notes“ am Ende. Wie man die Syntaxzeile einer Handbuchseite liest, erklärt Abschnitt 2.8 ausführlich.

### Praxisbezug.

Im Betrieb sind Handbuchseiten oft die einzige Quelle, die ohne Internetzugang verfügbar ist, etwa auf einem abgeschotteten Server. Im Support-Team vereinbart man außerdem, Fehlerberichte vollständig zu halten, denn eine gute Problembeschreibung spart Stunden.

## 1.8 Zertifikatsrahmen Linux Essentials

Das *Linux Professional Institute (LPI)* ist eine herstellerunabhängige Organisation, die Zertifizierungen für Linux-Kenntnisse anbietet. *Linux Essentials* ist die Einstiegsprüfung und richtet sich an Personen ohne Vorkenntnisse. Sie belegt grundlegendes Verständnis von Linux, Open Source, Kommandozeile, Systemadministration und Sicherheit und bildet eine Brücke zur weiterführenden Zertifizierungsreihe LPIC.

> **Ergänzung aus der Nachrecherche**
>
> Stand der Abfrage am 24.10.2026: Auf der LPI-Seite zu den Prüfungszielen ist **Version 2.0 mit dem Prüfungscode 010-200** als aktuelle Fassung angegeben; die Version 1.6 (Code 010-160) wird nur noch als Verweis geführt. Die Prüfung umfasst laut dieser Seite 40 Fragen in 60 Minuten. Die Ziele sind in fünf Themengebiete mit insgesamt 40 Gewichtungspunkten gegliedert: 011 *Das Linux-Betriebssystem und Open-Source-Software* (7), 012 *Grundlagen der Kommandozeile* (9), 013 *Datenverarbeitung* (9), 014 *Grundlagen der Linux-Systemadministration* (8) und 015 *Sicherheit und Dateisystemberechtigungen* (7). Der Lehrplan dieses Kurses deckt diese Gebiete inhaltlich ab; die Zuordnung ist zu Beginn jedes Moduls nachvollziehbar. Bestehensgrenze und Preis stehen auf der abgerufenen Seite nicht und sind beim Prüfungsanbieter zu erfragen. Benennen Sie bei der Lernplanung bitte die Prüfungsversion, für die Sie lernen: Neuere Materialien orientieren sich an 2.0.

Wie bereitet man sich sinnvoll vor? Linux lernt man nicht durch Lesen allein, sondern durch Tun. Eine bewährte Strategie für Einsteiger besteht aus vier Bausteinen. Erstens ein eigenes Übungssystem: eine virtuelle Maschine mit einer gängigen Distribution, in der Fehler folgenlos sind. Zweitens regelmäßiges kurzes Üben statt seltener Marathons, denn Befehle prägen sich durch Wiederholung ein. Drittens die offiziellen Prüfungsziele als Checkliste: Zu jedem Punkt sollten Sie erklären *und* praktisch vorführen können. Viertens Probeprüfungen gegen Ende, um das Format und die Zeitplanung zu üben.

Wie sich die Prüfungsgebiete auf die Module dieses Kurses verteilen, zeigt eine einfache Übersicht, die Sie als persönlichen Lernplan nutzen können. Erstellen Sie sich eine Datei mit Fortschrittsmarkern, die Sie selbst ergänzen:

```bash
#!/bin/bash
# lernplan.sh - einfache Fortschrittsuebersicht
cat > lernplan.txt <<'EOF'
[ ] 011 Linux-Betriebssystem und Open Source   (Modul 1)
[ ] 012 Kommandozeile                          (Module 3, 4)
[ ] 013 Datenverarbeitung                      (Module 6, 11)
[ ] 014 Systemadministration                   (Module 2, 7, 8, 9)
[ ] 015 Sicherheit und Rechte                  (Module 5, 10)
EOF
# Thema 011 als erledigt markieren
sed -i 's/^\[ \] 011/[x] 011/' lernplan.txt
cat lernplan.txt
```

Das Skript legt mit einem sogenannten Here-Document (`<{}<'EOF'`) eine Textdatei an; die Anführungszeichen um `EOF` verhindern, dass die Shell Variablen im Text ersetzt. Der `sed`-Befehl ersetzt am Zeilenanfang (`^`) die Zeichenfolge „\[ \] 011“ durch „\[x\] 011“; die Klammern werden mit Rückstrich maskiert, weil sie in regulären Ausdrücken eine eigene Bedeutung haben. Zum Schluss gibt `cat` die Datei aus. Das Beispiel nimmt Techniken vorweg, die in späteren Modulen genau erklärt werden, und zeigt, dass sich Lernfortschritt selbst mit einfachen Mitteln dokumentieren lässt.

### Typische Fehler und Stolperfallen.

Viele Einsteiger lernen Befehle auswendig, ohne sie je anzuwenden, und scheitern dann an praxisnahen Fragen. Ein zweiter Fehler: nur ein einziges Material zu verwenden und die offiziellen Prüfungsziele zu ignorieren. Und: Die Prüfungsversion nicht zu beachten kann dazu führen, dass man für veraltete Ziele lernt.

### Praxisbezug.

Zertifikate sind kein Ersatz für Erfahrung, aber ein anerkannter Nachweis des Grundlagenwissens, der bei Bewerbungen und beim Berufseinstieg hilft. Für Unternehmen dienen sie als Orientierung bei der Weiterbildung.

## Übungsaufgaben zu Modul 1

**Aufgabe 1.** Nennen Sie fünf Einsatzbereiche von Linux und jeweils ein konkretes Beispiel.

**Aufgabe 2.** Erklären Sie in eigenen Worten den Unterschied zwischen *freier Software* und *kostenloser Software*.

**Aufgabe 3.** Ordnen Sie die Lizenzen GPL, MIT und Apache 2.0 nach der Frage, ob sie Copyleft verlangen. Welche Pflicht haben alle drei gemeinsam?

**Aufgabe 4.** Ordnen Sie die Distributionen Debian, Fedora, openSUSE und Arch Linux jeweils Paketformat und Paketmanager zu.

**Aufgabe 5.** Erklären Sie, warum ein Absturz einer Anwendung nicht den Kernel mitreißt. Verwenden Sie die Begriffe *Userspace* und *Systemaufruf*.

**Aufgabe 6.** Praktisch: Schreiben Sie ein Skript `system.sh`, das Distribution (aus `/etc/os-release`), Kernelversion und Zahl der CPU-Kerne ausgibt.

**Aufgabe 7.** Praktisch: Finden Sie mit Hilfe von `man -k` einen Befehl, der Dateien *komprimiert*, und lesen Sie in dessen Handbuchseite die Option für höchste Kompressionsstufe nach.

**Aufgabe 8.** Praktisch und anspruchsvoll: Erweitern Sie das Skript aus Aufgabe 6 so, dass es zusätzlich ausgibt, ob das System in einer VM, in einem Container oder auf echter Hardware läuft, und bei fehlendem Hilfsprogramm eine verständliche Meldung zeigt.

## Lösungen zu Modul 1

**Lösung 1.** Beispielhafte Antwort: Server (Webserver), Desktop (Entwicklerarbeitsplatz), Embedded (Router), Cloud (virtuelle Maschinen und Container), Mobilgeräte (Kernel von Android). Auch Supercomputer oder Netzwerkgeräte sind richtig.

**Lösung 2.** Frei bezieht sich auf Freiheiten (nutzen, studieren, ändern, weitergeben), nicht auf den Preis. Freie Software kann kostenpflichtig sein; kostenlose Software (Freeware) kann proprietär sein, wenn der Quellcode fehlt oder Rechte eingeschränkt sind.

**Lösung 3.** Copyleft verlangt die GPL. MIT und Apache 2.0 sind permissiv. Gemeinsame Pflicht: Der Urheberrechtsvermerk und der Lizenztext müssen erhalten bleiben (bei Apache zusätzlich Hinweise auf Änderungen).

**Lösung 4.** Debian: `.deb` mit `apt`/`dpkg`. Fedora: `.rpm` mit `dnf`/`rpm`. openSUSE: `.rpm` mit `zypper`. Arch Linux: Pakete für `pacman`.

**Lösung 5.** Der Kernel läuft in einem privilegierten Modus, Anwendungen im Userspace. Anwendungen greifen nur über Systemaufrufe auf Ressourcen zu; der Kernel prüft und isoliert diese Zugriffe. Ein Fehler in einer Anwendung betrifft nur deren Prozess.

**Lösung 6.** Eine mögliche Lösung:

```bash
#!/bin/bash
. /etc/os-release
echo "Distribution: $PRETTY_NAME"
echo "Kernel:       $(uname -r)"
echo "CPU-Kerne:    $(nproc)"
```

Das Einlesen von `/etc/os-release` mit dem Punktbefehl stellt `PRETTY_NAME` bereit; `uname -r` und `nproc` liefern die übrigen Werte.

**Lösung 7.** `man -k compress` oder `apropos compress` nennt unter anderem `gzip`. In `man gzip` steht `-9` (oder `--best`) für die höchste Kompressionsstufe; `-1` oder `--fast` steht für die schnellste.

**Lösung 8.** Eine mögliche Lösung:

```bash
#!/bin/bash
. /etc/os-release
echo "Distribution: $PRETTY_NAME"
echo "Kernel:       $(uname -r)"
echo "CPU-Kerne:    $(nproc)"
if command -v systemd-detect-virt >/dev/null 2>&1; then
    v=$(systemd-detect-virt)
    c=$(systemd-detect-virt --container)
    echo "Umgebung:     VM/Typ=$v, Container=$c"
else
    echo "Umgebung:     nicht ermittelbar (systemd-detect-virt fehlt)"
fi
```

Die Ausgabe `none` bedeutet jeweils „keine Virtualisierung beziehungsweise kein Container erkannt“. Die Prüfung mit `command -v` verhindert eine Fehlermeldung, wenn das Hilfsprogramm fehlt.
