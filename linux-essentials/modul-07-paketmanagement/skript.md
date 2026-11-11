# Modul 07 - Softwareverwaltung und Paketmanagement

> **Hinweis zu diesem Kapitel:** Das ist das Kapitel des Skripts „Linux Essentials – Lernmodule“, aus der LaTeX-Quelle in Markdown umgewandelt (Text und Listings unverändert, farbige Boxen als Zitatblöcke mit fettem Titel, Aufgaben und Lösungen als fortlaufend nummerierte Absätze). Laut Skript wurden die Beispiele, soweit es in einer Testumgebung möglich war, auf einem Ubuntu-24.04-System mit Bash ausprobiert; systemabhängige Ausgaben (Datum, Benutzernamen, Kernelversionen) sind Beispielausgaben. Für dieses Repository wurden die Listings **nicht erneut ausgeführt**. Befehle, die Daten löschen oder Systembereiche verändern, sind im Text gekennzeichnet; führen Sie sie nur in einer Übungsumgebung (zum Beispiel einer virtuellen Maschine) aus. Übersicht zum Modul: [README](README.md).

**Geplante Dauer:** 6 Stunden, **Priorität:** 2 (1 = höchste)

Software unter Linux wird in aller Regel nicht von einzelnen Webseiten heruntergeladen und per Doppelklick installiert, sondern über ein *Paketverwaltungssystem* bezogen. Es kennt alle installierten Programme, löst Abhängigkeiten auf, prüft Signaturen und spielt Sicherheitsupdates zentral ein. Wer dieses System versteht, kann Server zuverlässig und nachvollziehbar pflegen; wer es umgeht, baut Systeme, die niemand mehr durchschaut. Dieses Modul behandelt beide großen Familien: Debian/Ubuntu mit `apt` und `dpkg` sowie Red Hat/Fedora mit `dnf` und `rpm`.

## Lerneinheiten dieses Moduls

| **Nr.** | **Lerneinheit**                            | **Dauer (h)** | **Prio** |
|--------:|:-------------------------------------------|--------------:|---------:|
|     7.1 | Paketkonzepte                              |           0,8 |        2 |
|     7.2 | Debian/Ubuntu Paketmanagement              |           0,8 |        2 |
|     7.3 | RHEL/Fedora Paketmanagement                |           0,8 |        2 |
|     7.4 | Updates und Patches                        |           0,8 |        2 |
|     7.5 | Repositories verwalten                     |           0,8 |        2 |
|     7.6 | Software suchen                            |           0,8 |        2 |
|     7.7 | Installation aus Archiven                  |           0,8 |        2 |
|     7.8 | Paket-Troubleshooting                      |           0,8 |        2 |
|         | **Summe der Lerneinheiten**                |       **6,4** |          |
|         | **Dauer laut Blatt „Lehrplan in Modulen“** |       **6,0** |          |

**Hinweis zur Stundensumme:** Die acht Lerneinheiten ergeben im Detailblatt 6,4 Stunden, das Modulblatt nennt 6 Stunden. Die Differenz von 0,4 Stunden ist eine Unstimmigkeit im Lehrplan; die Detaillierung ist die genauere Angabe.

**Zur Testgrundlage:** Alle `apt`- und `dpkg`-Beispiele wurden auf einem Ubuntu-24.04-System ausprobiert (apt 2.8.3, dpkg 1.22.6); Versionsnummern in Ausgaben stammen von dort und werden bei Ihnen abweichen. Für `dnf` und `rpm` stand kein Testsystem zur Verfügung; die Beispiele dieser Befehle sind aus der Syntax der Werkzeuge abgeleitet und nicht ausgeführt worden. Sie sind entsprechend als „Beispielausgabe“ gekennzeichnet.

## 7.1 Paketkonzepte

Ein *Paket* ist ein Archiv, das alles enthält, was zur Installation eines Programms nötig ist: die Dateien selbst (Programme, Bibliotheken, Dokumentation, Konfigurationsvorlagen) und *Metadaten*, also Name, Version, Beschreibung, Hersteller, Prüfsummen und die Liste der Abhängigkeiten. Optional enthält es Skripte, die vor oder nach der Installation laufen, etwa um einen Dienst anzulegen. Debian-Systeme verwenden Pakete im Format `.deb`, Red-Hat-Systeme das Format `.rpm`.

Der große Vorteil gegenüber „irgendwo heruntergeladenen Installern“ ist, dass das System *Buch führt*. Eine Datenbank speichert, welches Paket welche Datei installiert hat. Deshalb lässt sich jede Datei einem Paket zuordnen, ein Paket sauber wieder entfernen und prüfen, ob Dateien verändert wurden. Fast alle Programme benötigen außerdem fremde Teile, zum Beispiel gemeinsam genutzte Bibliotheken. Diese Beziehung heißt *Abhängigkeit* (englisch *dependency*): Paket A funktioniert nur, wenn Paket B in passender Version installiert ist. Gemeinsame Bibliotheken sparen Speicherplatz und ermöglichen es, einen Fehler an einer Stelle zu beheben, statt in jedem Programm einzeln. Dem steht gegenüber, dass Abhängigkeiten ein Geflecht bilden, das ein Werkzeug automatisch auflösen muss.

Genau das übernimmt der *Paketmanager*. Man unterscheidet zwei Ebenen. Das *Low-Level-Werkzeug* (bei Debian `dpkg`, bei Red Hat `rpm`) arbeitet auf einzelnen Paketdateien, installiert sie, entfernt sie und fragt die Datenbank ab, kümmert sich aber nicht um das Besorgen fehlender Abhängigkeiten. Das *High-Level-Werkzeug* (`apt`, `dnf`) kennt *Repositories*, also Paketquellen im Netz, lädt die benötigten Pakete samt Abhängigkeiten herunter und ruft darunter das Low-Level-Werkzeug auf. Ein *Repository* (Paketquelle, Archiv) ist ein Server mit Paketen und einem signierten Index, der beschreibt, welche Pakete in welcher Version verfügbar sind.

Zuletzt der Unterschied zwischen *Binärpaketen* und *Quellpaketen*. Ein Binärpaket enthält fertig übersetzte Programme und ist sofort lauffähig. Ein Quellpaket (oder ein *Tarball* mit Quellcode, Abschnitt 7.7) enthält den Programmtext, den man erst *kompilieren* muss, also mit einem Übersetzer in ausführbare Programme verwandeln. Distributionen kompilieren die Quellen zentral, prüfen sie und liefern das Ergebnis als Binärpaket aus; Anwender installieren daher fast immer Binärpakete.

Die Ausgabe der folgenden Befehle zeigt diese Konzepte an einem echten Paket. Sie fragt zuerst die Metadaten ab, dann die Abhängigkeiten, dann die enthaltenen Dateien.

```bash
$ apt-cache show curl | grep -E '^(Package|Version|Depends|Description)'
Package: curl
Version: 8.5.0-2ubuntu10.16
Depends: libc6 (>= 2.34), libcurl4t64 (= 8.5.0-2ubuntu10.16), zlib1g (>= 1:1.1.4)
Description: command line tool for transferring data with URL syntax
$ dpkg -L curl | head -4
/.
/usr
/usr/bin
/usr/bin/curl
$ dpkg -S /usr/bin/curl
curl: /usr/bin/curl
```

Die erste Abfrage zeigt Metadaten aus dem Paketindex. Interessant ist die Zeile `Depends`: Das Paket `curl` benötigt die C-Bibliothek in mindestens Version 2.34, die Bibliothek `libcurl4t64` in exakt derselben Version und `zlib1g`. Installiert man `curl`, zieht `apt` diese Pakete automatisch nach. `dpkg -L paket` listet alle Dateien eines Pakets, `dpkg -S pfad` beantwortet umgekehrt die Frage, zu welchem Paket eine Datei gehört. Letzteres ist unschätzbar, wenn man eine unbekannte Datei auf dem System findet.

### Typische Fehler und Stolperfallen.

Falsch: Pakete verschiedener Distributionen oder Versionen zu mischen (ein Ubuntu-Paket auf Debian, ein Fedora-Paket auf RHEL). Abhängigkeiten passen dann nicht, und das System kann instabil werden. Falsch: Dateien eines Pakets von Hand zu ändern, ohne zu bedenken, dass Updates sie überschreiben können; Konfigurationsdateien sind besonders gekennzeichnet (Abschnitt 7.4). Falsch: Paket und Programm zu verwechseln; das Paket `openssh-server` liefert das Programm `sshd`, der Paketname ist nicht immer der Programmname.

### Praxisbezug.

In Containerbauanleitungen und Automatisierung steht fast immer als Erstes eine Paketinstallation. Wer die Begriffe Paket, Abhängigkeit und Repository sicher einordnet, versteht auch die Fehlermeldungen, die später in Abschnitt 7.8 auftauchen.

> **Merke**
>
> Paket = Dateien + Metadaten + Abhängigkeiten. `dpkg`/`rpm` arbeiten mit einzelnen Paketdateien, `apt`/`dnf` besorgen Pakete samt Abhängigkeiten aus Repositories. Binärpakete sind fertig übersetzt, Quellcode muss kompiliert werden.

## 7.2 Debian/Ubuntu Paketmanagement

Auf Debian, Ubuntu, Linux Mint und verwandten Systemen ist `apt` (Advanced Package Tool) das Werkzeug der Wahl. Für den interaktiven Gebrauch gibt es den Befehl `apt` mit übersichtlicher Ausgabe; für Skripte nutzt man `apt-get` und `apt-cache`, deren Ausgabeformat stabil bleibt, während sich die von `apt` ändern darf. Für alle Schreibzugriffe (Installieren, Entfernen, Indexaktualisierung) braucht man Administratorrechte, also `sudo`.

Die wichtigsten Befehle bilden einen festen Arbeitsablauf. `apt update` lädt die aktuellen *Paketlisten* der konfigurierten Repositories; es installiert nichts, sondern aktualisiert nur das Wissen darüber, was verfügbar ist. `apt upgrade` installiert die neueren Versionen der bereits installierten Pakete. `apt install paket` installiert ein Paket mit seinen Abhängigkeiten. `apt remove paket` entfernt das Programm, lässt aber Konfigurationsdateien zurück; `apt purge paket` entfernt auch diese. `apt autoremove` entfernt Pakete, die nur als Abhängigkeit installiert wurden und nicht mehr gebraucht werden. `apt search begriff` sucht in Namen und Beschreibungen, `apt show paket` zeigt Details, `apt list --installed` listet installierte Pakete, `apt list --upgradable` die aktualisierbaren.

Das `dpkg`-Werkzeug braucht man für lokale Pakete. `sudo dpkg -i datei.deb` installiert eine heruntergeladene Datei, `dpkg -l` listet Pakete, `dpkg -s paket` zeigt Status und Version, `dpkg -L paket` die Dateien, `dpkg -S pfad` das zugehörige Paket. Fehlen Abhängigkeiten, bricht `dpkg -i` ab; dann hilft `sudo apt install -f` oder von vornherein `sudo apt install ./datei.deb`, wodurch `apt` die fehlenden Pakete nachlädt.

Das Ausprobieren eines Installationsvorgangs ist gefahrlos möglich, wenn man die Simulation `-s` nutzt. Sie zeigt, was `apt` tun *würde*, ohne etwas zu verändern.

```bash
$ sudo apt update
$ apt-get -s install htop
Reading package lists...
Building dependency tree...
Reading state information...
The following additional packages will be installed:
  libnl-3-200 libnl-genl-3-200
Suggested packages:
  lm-sensors
The following NEW packages will be installed:
  htop libnl-3-200 libnl-genl-3-200
```

Die Ausgabe (hier gekürzt) macht die Abhängigkeitsauflösung sichtbar: Wer `htop` installiert, bekommt zwei Bibliotheken automatisch dazu. Die „Suggested packages“ sind optionale Ergänzungen, die `apt` nicht von selbst installiert. Echte Installation und Entfernung laufen so:

```bash
$ sudo apt install htop            # installieren
$ dpkg -s htop | grep -E '^(Status|Version)'
$ sudo apt remove htop             # Programm entfernen, Konfiguration bleibt
$ sudo apt purge htop              # auch Konfiguration entfernen
$ sudo apt autoremove              # nicht mehr benoetigte Abhaengigkeiten
$ apt-mark showmanual | head -3    # bewusst installierte Pakete
```

Die Befehle sind in der sinnvollen Reihenfolge angeordnet: installieren, prüfen, entfernen, bereinigen. `apt-mark showmanual` unterscheidet zwischen bewusst gewünschten Paketen und solchen, die nur als Abhängigkeit hinzugekommen sind; diese Unterscheidung nutzt `autoremove`, und sie ist bei Migrationen nützlich (Abschnitt 12.6). Mit der Option `-y` beantwortet `apt` Rückfragen automatisch mit „ja“, was in Skripten üblich ist, aber vorher sorgfältig getestet werden sollte.

> **Ergänzung aus der Nachrecherche**
>
> Zur Paketquellen-Konfiguration (Stand der Abfrage 24.10.2026): Die Handbuchseite `sources.list(5)` von APT (Debian trixie) beschreibt das *deb822-Format* mit Dateiendung `.sources` als empfohlenes Format für neue Systeme, mit Dateinamen wie `/etc/apt/sources.list.d/anbieter.sources`. Das alte einzeilige Format sei veraltet; es könne irgendwann entfernt werden, aber „nicht vor 2029“. Das Ubuntu-24.04-Testsystem dieses Skripts enthielt unter `/etc/apt/sources.list.d/` entsprechend eine Datei im neuen Format. Welches Format Ihr System nutzt, hängt von Distribution und Version ab; prüfen Sie `/etc/apt/sources.list` und `/etc/apt/sources.list.d/`.

### Typische Fehler und Stolperfallen.

Falsch: `apt install` ohne vorheriges `apt update`. Das System kennt dann nur alte Paketlisten und meldet „Unable to locate package“ oder installiert veraltete Versionen. Falsch: `apt upgrade` und `apt update` zu verwechseln. Falsch: `apt remove` zu verwenden und anzunehmen, alle Spuren seien weg; Konfigurationsdateien bleiben, bis man `purge` nutzt. Falsch: `apt autoremove` blind mit `-y` auszuführen, ohne die Liste der zu entfernenden Pakete zu lesen. Falsch: Pakete mit `dpkg -i` zu installieren, wenn Abhängigkeiten fehlen, und dann mit `--force-*`-Optionen zu erzwingen; das hinterlässt ein inkonsistentes System.

### Praxisbezug.

Auf jedem Debian- oder Ubuntu-Server steht ein fester Ablauf: Paketlisten aktualisieren, Änderungen ansehen (`apt list --upgradable`), einspielen, bei Bedarf Dienste neu starten. In Dockerfiles und Skripten schreibt man `apt-get update && apt-get install -y paket`, und zwar in *einer* Zeile, damit der Zwischenspeicher nicht veraltete Paketlisten konserviert.

## 7.3 RHEL/Fedora Paketmanagement

In der Red-Hat-Familie (Red Hat Enterprise Linux, Rocky Linux, AlmaLinux, Fedora, CentOS Stream) heißt das High-Level-Werkzeug `dnf`, früher `yum`; das Low-Level-Werkzeug ist `rpm`. Der Befehl `yum` existiert auf neueren Systemen meist als Verweis auf `dnf`, sodass alte Anleitungen weiter funktionieren. Die Grundlogik gleicht `apt`: Es gibt Repositories mit signierten Indizes, Abhängigkeitsauflösung und eine Paketdatenbank.

Wichtige `dnf`-Befehle: `sudo dnf install paket` installiert, `sudo dnf remove paket` entfernt, `sudo dnf upgrade` (auch `update`) spielt verfügbare Aktualisierungen ein, `dnf search begriff` sucht, `dnf info paket` zeigt Details, `dnf list installed` listet installierte Pakete, `dnf provides /pfad` findet das Paket, das eine Datei liefert (entspricht `dpkg -S`, funktioniert aber auch für nicht installierte Pakete), `dnf history` zeigt vergangene Transaktionen, die sich teilweise zurücknehmen lassen. Ein Unterschied zu `apt`: `dnf` aktualisiert die Paketmetadaten bei Bedarf selbst; ein eigener Schritt wie `apt update` ist nicht nötig, eine Aktualisierung des Zwischenspeichers erzwingt `dnf makecache`.

`rpm` arbeitet mit einzelnen Paketdateien und der lokalen Datenbank. Wichtig sind `rpm -qa` (alle installierten Pakete), `rpm -qi paket` (Informationen), `rpm -ql paket` (Dateiliste), `rpm -qf /pfad` (zu welchem Paket gehört die Datei), `rpm -qR paket` (Abhängigkeiten) und `rpm -V paket` (prüft, ob Dateien gegenüber dem Paket verändert wurden). Die Abfragen mit `-q` („query“) sind lesend und ungefährlich. Lokale Dateien installiert man am besten mit `sudo dnf install ./datei.rpm`, damit Abhängigkeiten aufgelöst werden; `rpm -i` löst keine Abhängigkeiten.

```bash
# Beispielausgabe (auf dem Testsystem nicht ausgefuehrt)
$ sudo dnf install htop
$ rpm -qi htop | head -4
Name        : htop
Version     : 3.3.0
...
$ rpm -ql htop | head -3
/usr/bin/htop
...
$ rpm -qf /usr/bin/htop
htop-3.3.0-1.fc41.x86_64
$ dnf provides '*/bin/dig'              # welches Paket liefert dig?
$ rpm -V openssh-server                 # Dateien veraendert? (leere Ausgabe = unveraendert)
```

Das Beispiel zeigt die Entsprechungen zu den `dpkg`-Befehlen: `rpm -ql` entspricht `dpkg -L`, `rpm -qf` entspricht `dpkg -S`. Die Versionsangaben in der Ausgabe sind frei gewählte Beispielwerte. Bei `dnf provides` dient das Muster in Anführungszeichen als Suchmuster, damit die Shell es nicht vorzeitig auflöst. Die Ausgabe von `rpm -V` ist leer, wenn alles unverändert ist; sonst zeigen Kürzel an, welche Eigenschaften (Größe, Prüfsumme, Rechte, Besitzer) abweichen.

> **Ergänzung aus der Nachrecherche**
>
> Stand der Abfrage 24.10.2026: Ein Artikel von OSTechnix zur Einführung von DNF5 nennt, dass **DNF5** seit **Fedora 41** das Standard-Paketwerkzeug der Distribution ist. Derselbe Artikel weist darauf hin, dass `dnf` (die ältere Version 4) und `dnf5` getrennte Transaktionsdatenbanken führen, sodass die Historie der jeweils anderen Version nicht sichtbar ist; gemischte Verwendung könne zu fehlenden Informationen oder Fehlern führen. Welche Version der Befehl `dnf` auf Ihrem System startet, prüfen Sie mit `dnf --version`. Auf Enterprise-Distributionen wie RHEL kann die Version abweichen; maßgeblich ist die Dokumentation des Herstellers für Ihre Version. Diese Angaben stammen aus einer einzelnen Sekundärquelle; die Primärdokumentation des Projekts wurde nicht abgerufen.

### Typische Fehler und Stolperfallen.

Falsch: Anleitungen für `apt` wörtlich auf eine Red-Hat-Distribution zu übertragen (`apt install` gibt es dort nicht). Falsch: `rpm -i` für Pakete mit Abhängigkeiten zu verwenden; richtig ist `dnf install ./datei.rpm`. Falsch: zu übersehen, dass Paketnamen zwischen den Familien abweichen (`apache2` bei Debian, `httpd` bei Red Hat; `openssh-server` gleich, aber `bind9-dnsutils` gegenüber `bind-utils`). Falsch: dem Namen eines Dienstes blind zu trauen; `dnf provides` oder `apt-file` klärt es.

### Praxisbezug.

Im Firmenumfeld treffen Sie beide Familien an. Für Linux Essentials sollten Sie die Entsprechungen sicher nennen können: Paketlisten, installieren, suchen, Datei zu Paket, Paketinformationen. Die Tabelle am Ende dieses Abschnitts hilft beim Einprägen.

| **Aufgabe**               | **Debian/Ubuntu** | **RHEL/Fedora**               |
|:--------------------------|:------------------|:------------------------------|
| Paketlisten holen         | `apt update`         | `dnf makecache` (meist automatisch) |
| Installieren              | `apt install p`         | `dnf install p`                     |
| Entfernen                 | `apt remove p`         | `dnf remove p`                     |
| Alles aktualisieren       | `apt upgrade`         | `dnf upgrade`                     |
| Suchen                    | `apt search x`         | `dnf search x`                     |
| Datei zu Paket            | `dpkg -S pfad`         | `rpm -qf pfad`                     |
| Dateien eines Pakets      | `dpkg -L p`         | `rpm -ql p`                     |
| Lokale Datei installieren | `apt install ./p.deb`         | `dnf install ./p.rpm`                     |

## 7.4 Updates und Patches

Software hat Fehler, und manche davon sind Sicherheitslücken. Ein *Patch* ist eine Korrektur, die einen Fehler in einer bestimmten Version behebt. Ein *Update* ist die Installation einer neueren Paketversion. Man unterscheidet grob zwei Arten: *Sicherheits- und Fehlerkorrekturen* innerhalb einer Distributionsversion und *Versionssprünge*, also neue Hauptversionen von Programmen oder der ganzen Distribution. Distributionen mit langem Support wie Debian stable, Ubuntu LTS oder RHEL liefern innerhalb einer Version bewusst vor allem Korrekturen aus: Die Versionsnummer des Programms bleibt oft gleich, der Fehler wird in die alte Version zurückportiert (*Backporting*). Deshalb sagt die Versionsnummer allein nicht, ob eine Lücke geschlossen ist; man muss in das Änderungsprotokoll des Pakets schauen.

Die Risiken von Updates liegen in dem, was sich unerwartet ändert: Ein neuer Kernel kann Hardware nicht mehr starten, eine neue Bibliotheksversion ein Programm brechen, ein Dienst nach dem Update nicht mehr starten, weil sich eine Konfigurationsoption geändert hat. Das Risiko *nicht* zu aktualisieren ist meist größer, denn Angreifer nutzen bekannte Lücken oft binnen Tagen. Deshalb ist die Frage nicht „Updates ja oder nein“, sondern „wie bringe ich sie kontrolliert ein“. Bewährt hat sich folgender Weg: Sicherheitsupdates zeitnah einspielen, größere Versionssprünge zuerst auf einem Testsystem prüfen, vor Änderungen einen Schnappschuss oder ein Backup anlegen (Abschnitt 12.5), ein Wartungsfenster wählen und nach dem Update prüfen, ob die Dienste laufen. Wo Neustarts nötig sind (Kernel, zentrale Bibliotheken), sollte man sie einplanen.

```bash
$ sudo apt update
$ apt list --upgradable                      # was waere zu aktualisieren?
$ apt-get -s upgrade | grep -c '^Inst'       # wie viele Pakete wuerden installiert?
$ apt changelog openssl | head -20           # Aenderungen ansehen
$ sudo apt upgrade                           # einspielen
$ [ -f /var/run/reboot-required ] && echo "Neustart noetig"
```

Der Ablauf geht schrittweise vor: erst die Liste ansehen, dann simulieren (die Zeilen, die mit `Inst` beginnen, sind die geplanten Installationen), dann gegebenenfalls das Änderungsprotokoll lesen, dann einspielen. Die letzte Zeile prüft, ob die Datei `/var/run/reboot-required` existiert, die Ubuntu und Debian-Systeme mit dem passenden Hilfspaket anlegen, wenn ein Neustart nötig ist. Eine Unterscheidung bietet `apt`: `apt upgrade` installiert nur Aktualisierungen, die keine Pakete entfernen und keine neuen Abhängigkeiten erzwingen, während `apt full-upgrade` auch das darf (Kernel-Metapakete brauchen das gelegentlich). Auf Red-Hat-Systemen bietet `dnf upgrade --security` an, ausschließlich Sicherheitskorrekturen einzuspielen.

Für den laufenden Betrieb lassen sich Sicherheitsaktualisierungen automatisieren. Bei Debian und Ubuntu übernimmt das Paket `unattended-upgrades` diese Aufgabe, bei Red Hat gibt es `dnf-automatic`. Die Automatik erspart manuelle Arbeit, verlangt aber Vertrauen in die Quelle und Überwachung des Ergebnisses; Fehler erscheinen in den Protokollen unter `/var/log`.

Bei Konfigurationsdateien kann ein Update eine Rückfrage auslösen: Haben Sie eine Datei verändert und liefert das neue Paket eine geänderte Version mit, fragt `dpkg`, ob die eigene Fassung behalten oder die neue installiert werden soll. Mit der Option, beide zu vergleichen (`D` im Dialog), sieht man das Diff (Abschnitt 6.6). Im Zweifel behält man die eigene Version und übernimmt neue Optionen später gezielt.

### Typische Fehler und Stolperfallen.

Falsch: Updates über Monate aufzuschieben und dann alles auf einmal einzuspielen; das Risiko steigt mit der Menge. Falsch: Produktivsysteme ohne Test und Sicherung zu aktualisieren. Falsch: Rückfragen zu Konfigurationsdateien mit „Enter“ wegzuklicken. Falsch: nach einem Kernelupdate den Neustart zu verschieben; bis dahin läuft der alte, verwundbare Kernel weiter. Falsch: aus der Versionsnummer („OpenSSL 3.0.2 ist veraltet“) auf Verwundbarkeit zu schließen, ohne Backports zu bedenken.

### Praxisbezug.

Patchmanagement gehört zu den Grundpflichten des Betriebs und wird in Sicherheitsrichtlinien verlangt (Abschnitt 10.7, keine Rechtsberatung). Üblich sind Wartungsfenster, ein Testsystem, das dem Produktivsystem gleicht, und eine dokumentierte Liste, was wann eingespielt wurde.

## 7.5 Repositories verwalten

Ein Repository ist nur so vertrauenswürdig wie sein Betreiber, denn Pakete laufen bei der Installation mit Administratorrechten; Installationsskripte dürfen alles. Wer eine Paketquelle hinzufügt, erlaubt ihrem Betreiber faktisch, Code mit Root-Rechten auf dem System auszuführen. Deshalb gehört das Verständnis von Quellen und Signaturen zu den Sicherheitsgrundlagen.

Die Konfiguration steht bei Debian-Systemen in `/etc/apt/sources.list` und in Dateien unter `/etc/apt/sources.list.d/`. Eine Quelle besteht im klassischen Format aus dem Typ (`deb` für Binärpakete, `deb-src` für Quellpakete), der Adresse, dem *Suite*-Namen (zum Beispiel dem Release-Namen `noble`) und den *Komponenten* (zum Beispiel `main`, `universe`). Zusätzliche Suiten wie `-updates` und `-security` liefern Korrekturen. Im neueren `.sources`-Format stehen dieselben Angaben als beschriftete Felder (`Types:`, `URIs:`, `Suites:`, `Components:`, `Signed-By:`), was lesbarer ist. Bei Red Hat liegen die Quellen als `.repo`-Dateien unter `/etc/yum.repos.d/`, jeweils mit Name, Adresse (`baseurl` oder `mirrorlist`), Schalter `enabled` und `gpgcheck`.

*Signaturen* sichern ab, dass die Pakete tatsächlich vom Hersteller stammen und unterwegs nicht verändert wurden. Der Hersteller signiert die Indexdateien (und bei RPM auch die Pakete) mit einem privaten Schlüssel; das System prüft sie mit dem zugehörigen öffentlichen Schlüssel, den es vorher erhalten haben muss. Der öffentliche Schlüssel liegt in einer Schlüsselbund-Datei. Bei Drittanbieter-Quellen legt man diese Datei nach heutiger Empfehlung in ein eigenes Verzeichnis und weist sie genau *dieser* Quelle zu, mit der Option `Signed-By`. So kann der Schlüssel eines Anbieters nur dessen Quelle beglaubigen und nicht beliebige andere.

> **Ergänzung aus der Nachrecherche**
>
> Stand der Abfrage 24.10.2026: Laut der APT-Handbuchseite `sources.list(5)` (Debian trixie) bezeichnet `Signed-By` die Schlüssel, mit denen ein Repository die Prüfung nach `apt-secure(8)` bestehen muss. Die Schlüsseldateien müssen für den Systembenutzer `_apt` lesbar sein. Als Ablageort empfiehlt die Seite `/usr/share/keyrings` für Schlüssel, die von Paketen verwaltet werden, und `/etc/apt/keyrings` für Schlüssel, die der Betreiber selbst verwaltet. Ist keine Angabe gemacht, gilt als Rückfall der Standard-Schlüsselbund `trusted.gpg` samt `trusted.gpg.d`, dem dann alle Quellen vertrauen. Ob und seit wann der Befehl `apt-key` als veraltet gilt, konnte aus der abgerufenen Seite nicht belegt werden und wird hier deshalb nicht behauptet. Das Ubuntu-Testsystem dieses Skripts enthielt unter `/etc/apt/keyrings` die Schlüsseldateien von zwei Drittanbieter-Quellen.

Das Hinzufügen einer Drittanbieter-Quelle folgt einem festen Muster, das man bei jedem Hersteller antrifft. Das folgende Beispiel zeigt es mit einem erfundenen Anbieter `example.org`; die Adresse ist ein reservierter Platzhalter und führt nirgendwohin.

```bash
# Beispiel mit erfundenem Anbieter (nicht ausfuehren)
$ sudo install -d -m 0755 /etc/apt/keyrings
$ curl -fsSL https://example.org/repo/key.asc | sudo tee /etc/apt/keyrings/example.asc > /dev/null
$ sudo tee /etc/apt/sources.list.d/example.sources > /dev/null <<'EOF'
Types: deb
URIs: https://example.org/repo
Suites: stable
Components: main
Signed-By: /etc/apt/keyrings/example.asc
EOF
$ sudo apt update
$ apt-cache policy beispielpaket
```

Zuerst wird das Verzeichnis für Schlüssel angelegt. Dann lädt `curl` den öffentlichen Schlüssel, und `tee` schreibt ihn mit Administratorrechten in die Datei (so umgeht man das Problem, dass die Umleitung nicht mit `sudo` läuft, Abschnitt 6.2). Danach beschreibt die `.sources`-Datei die Quelle und verweist mit `Signed-By` auf genau diesen Schlüssel. `apt update` liest die neue Quelle; bei einem Signaturfehler bricht es mit einer Warnung ab. `apt-cache policy` zeigt, aus welcher Quelle ein Paket in welcher Version käme und welche Priorität gilt. Wichtig ist, den Schlüssel über einen *vertrauenswürdigen Kanal* zu beziehen (Herstellerseite per HTTPS) und, wo angeboten, den Fingerabdruck zu vergleichen.

### Typische Fehler und Stolperfallen.

Falsch: Quellen aus Foren und Blogs ungeprüft einzutragen und Schlüssel mit `--allow-unauthenticated` oder `[trusted=yes]` zu übergehen; damit entfällt die Prüfung. Falsch: Skripte der Form `curl ... | sudo bash` blind auszuführen; sie laufen mit Root-Rechten ohne jede Prüfung. Falsch: so viele Quellen und *PPAs* (persönliche Paketarchive bei Ubuntu) einzutragen, dass Konflikte entstehen und niemand mehr weiß, woher ein Paket stammt. Falsch: Quellen einer anderen Distributionsversion einzutragen; Pakete passen dann nicht zu den Bibliotheken.

### Praxisbezug.

Firmen betreiben oft eigene Spiegelserver oder Repository-Manager, damit Server nur geprüfte Pakete beziehen und Updates reproduzierbar sind. Für jede zusätzliche Quelle sollte dokumentiert sein, wer sie freigegeben hat und warum.

## 7.6 Software suchen

Bevor man Software installiert, muss man sie finden. Die erste Anlaufstelle ist die Suche in den Paketquellen, denn Pakete der Distribution sind geprüft, werden mit Sicherheitsupdates versorgt und lassen sich sauber entfernen. Bei Debian/Ubuntu dienen `apt search` und `apt-cache search` dazu, bei Red Hat `dnf search`. Gesucht wird in Paketnamen und -beschreibungen; deshalb funktionieren englische Stichwörter in der Regel am besten. Hilfreich ist, Suchen mit `grep` zu verengen, denn die Trefferlisten sind lang.

```bash
$ apt-cache search "directory tree" | head -3
$ apt-cache search tree | grep -E '^tree '
tree - displays an indented directory tree, in color
$ apt show tree | grep -E '^(Package|Version|Homepage|Description)'
$ apt-cache policy tree | head -3
$ dpkg -S $(which tree)                   # nach der Installation: woher kommt es?
```

Die Suche nach einem Begriff liefert viele Pakete; mit `grep -E '^tree '` schränkt man auf Zeilen ein, die mit dem genauen Namen beginnen. `apt show` zeigt Version, Webseite und Beschreibung, aus denen man erkennt, ob das Paket das Gesuchte tut; bei Zweifeln liest man zusätzlich die Handbuchseite nach der Installation. `apt-cache policy` zeigt die verfügbare Version und die Quelle. Wer einen Befehl kennt, aber nicht das Paket, nutzt `apt-file search /pfad/befehl` (Paket `apt-file`) oder bei Ubuntu die Rückmeldung der Shell: Gibt man einen nicht installierten Befehl ein, schlägt `command-not-found` oft das passende Paket vor. Bei Red Hat leistet `dnf provides '*/befehl'` dasselbe.

Beim Bewerten von Treffern lohnt ein prüfender Blick. Wer pflegt das Paket? Ist es aktuell, oder wurde es seit Jahren nicht gepflegt? Kommt es aus den offiziellen Quellen der Distribution oder von einem Drittanbieter? Welche Abhängigkeiten zieht es mit sich? Eine kleine Aufgabe kann oft mit Bordmitteln gelöst werden, die längst installiert sind (Abschnitt 6.8); ein weiteres Paket erhöht auch die Angriffsfläche, denn jede installierte Software ist potenziell verwundbar. Neben den Distributionspaketen gibt es zusätzliche Verteilformate wie Snap, Flatpak oder AppImage; sie bringen ihre Abhängigkeiten mit und laufen teils isoliert, werden aber unabhängig von der Paketverwaltung der Distribution aktualisiert. Für Linux Essentials genügt es, deren Existenz einzuordnen.

### Typische Fehler und Stolperfallen.

Falsch: Software auf gut Glück aus den ersten Treffern einer Websuche zu installieren. Falsch: Pakete zu installieren, weil der Name passt, ohne die Beschreibung zu lesen: Ähnliche Namen bezeichnen oft ganz verschiedene Programme. Falsch: deutsche Suchbegriffe in englisch beschriebenen Paketlisten. Falsch: Entwickler-Pakete (`-dev`, `-devel`) mit dem Programm zu verwechseln; sie enthalten Programmierhilfen.

### Praxisbezug.

Im Alltag sucht man Werkzeuge für konkrete Aufgaben, etwa Netzwerkdiagnose oder Archivierung. Eine Positivliste freigegebener Software, die in Unternehmen auf Servern erlaubt ist, ersetzt freies Suchen durch geprüfte Auswahl.

## 7.7 Installation aus Archiven

Nicht jede Software gibt es als Paket. Gelegentlich liefert ein Hersteller ein *Archiv*, meist einen *Tarball* (eine mit `tar` gebündelte und komprimierte Datei, Endung wie `.tar.gz` oder `.tar.xz`; Abschnitt 4.7), das entweder fertige Programme oder Quellcode enthält. Solche Installationen laufen *an der Paketverwaltung vorbei*: Das System weiß nichts davon, es gibt keine Abhängigkeitsprüfung, keine automatischen Updates, keine saubere Deinstallation.

Das Vorgehen beginnt mit Sorgfalt. Zuerst prüft man die *Herkunft* und die *Integrität*: Stammt das Archiv von der offiziellen Seite? Bietet der Hersteller eine Prüfsumme (zum Beispiel SHA-256) oder eine Signatur an? Dann sieht man sich den *Inhalt an, bevor man entpackt*, damit nichts unerwartet in das aktuelle Verzeichnis geschrieben wird. Anschließend entpackt man in ein eigenes Verzeichnis und liest die Dateien `README` und `INSTALL`, die den vorgesehenen Weg beschreiben.

```bash
$ sha256sum proj-1.0.tar.gz                  # Pruefsumme mit Herstellerangabe vergleichen
9c3ec6d309dcd4f60599...  proj-1.0.tar.gz
$ tar -tzf proj-1.0.tar.gz                   # Inhalt ansehen, nichts entpacken
proj-1.0/
proj-1.0/run.sh
proj-1.0/README
$ mkdir -p ~/src && tar -xzf proj-1.0.tar.gz -C ~/src   # in eigenes Verzeichnis
$ less ~/src/proj-1.0/README                 # Anleitung lesen
```

Der Befehl `sha256sum` berechnet eine Prüfsumme, die man mit der Angabe des Herstellers vergleicht (hier gekürzt; Ihre Zeichenfolge hängt von der Datei ab). `tar -t` listet nur den Inhalt, `-x` entpackt, `-z` verarbeitet gzip, `-f` nennt die Datei, `-C` wählt das Zielverzeichnis. Die Beispieldatei wurde auf dem Testsystem aus einem winzigen Verzeichnis erzeugt. Enthält ein Archiv Quellcode, folgt häufig der Dreischritt `./configure`, `make`, `sudo make install`: Der erste Schritt prüft die Voraussetzungen und erzeugt Bauanleitungen, der zweite übersetzt, der dritte kopiert die Ergebnisse, standardmäßig nach `/usr/local`. Dafür müssen Entwicklerwerkzeuge (Compiler, `make`, Header-Pakete) installiert sein. Fehlende Bibliotheken meldet `configure`, und man installiert die zugehörigen `-dev`-Pakete nach.

Per Konvention gehört selbst installierte Software nach `/usr/local` oder `/opt` (Abschnitt 4.1), damit sie nicht mit Paketen kollidiert. Selbst übersetzte Programme verwaltet man idealerweise als eigenes Paket oder mit Werkzeugen wie `checkinstall`, sodass das System wieder Buch führt.

### Typische Fehler und Stolperfallen.

Falsch: Archive aus unbekannter Quelle zu entpacken und Skripte auszuführen; sie laufen mit Ihren Rechten, `make install` sogar mit Root-Rechten. Falsch: ein Tarball ohne vorherige Inhaltsliste im Home-Verzeichnis zu entpacken, sodass Hunderte Dateien verstreut werden (sogenannte „Tar-Bombe“). Falsch: nach `/usr` statt nach `/usr/local` zu installieren und damit Paketdateien zu überschreiben. Falsch: nicht zu dokumentieren, was manuell installiert wurde; später weiß niemand, warum eine Version veraltet ist. Falsch: Prüfsummen zu ignorieren, wenn eine angegeben ist.

### Praxisbezug.

Manche Spezialsoftware, Forschungsprogramme oder neue Versionen erscheinen zuerst als Archiv. In Unternehmen sind solche Installationen genehmigungspflichtig, werden dokumentiert und möglichst in Container oder eigene Pakete überführt, damit sie wartbar bleiben.

## 7.8 Paket-Troubleshooting

Paketverwaltung scheitert aus wenigen, immer wiederkehrenden Gründen. Wer sie kennt, löst die meisten Probleme in Minuten. Wichtig ist dabei, *die Fehlermeldung genau zu lesen*: Sie nennt meist das Paket und den Grund.

Der erste Klassiker ist die *Sperrdatei*. Verwaltungsprogramme sperren die Paketdatenbank, damit nie zwei Vorgänge gleichzeitig schreiben. Meldungen wie „Could not get lock /var/lib/dpkg/lock-frontend“ bedeuten, dass ein anderer Prozess die Datenbank hält, oft ein automatisches Update im Hintergrund oder eine zweite Terminalsitzung. Auf dem Testsystem existierten die Sperrdateien `/var/lib/dpkg/lock`, `/var/lib/dpkg/lock-frontend` und `/var/lib/apt/lists/lock`. Richtig ist: erst herausfinden, wer die Sperre hält, und warten oder den Vorgang beenden.

```bash
$ sudo lsof /var/lib/dpkg/lock-frontend       # wer haelt die Sperre?
$ ps aux | grep -E 'apt|dpkg|unattended' | grep -v grep
$ sudo dpkg --configure -a                    # unterbrochene Konfiguration abschliessen
$ sudo apt install -f                         # kaputte Abhaengigkeiten reparieren
$ sudo apt update                             # Paketlisten erneuern
$ apt-cache policy paket                      # welche Version kommt woher?
```

Die ersten beiden Befehle identifizieren den Prozess, der die Sperre hält. Wartet man, bis er fertig ist, verschwindet das Problem meist von selbst. Nur wenn sicher kein Prozess mehr läuft und die Sperrdatei zurückgeblieben ist (zum Beispiel nach einem Absturz), kommt ein Eingriff in Betracht, und auch dann zuerst `dpkg --configure -a`, um halb abgeschlossene Installationen zu beenden. `apt install -f` („fix broken“) versucht, kaputte Abhängigkeiten zu reparieren, indem es fehlende Pakete nachinstalliert oder störende entfernt; lesen Sie die vorgeschlagenen Aktionen. Das Löschen von Sperrdateien von Hand ist ein letzter Ausweg und zu vermeiden.

Weitere häufige Fehlerbilder: *„Unable to locate package“* heißt, dass die Paketlisten fehlen oder das Paket in den aktivierten Quellen nicht existiert (Tippfehler, `apt update` vergessen, Komponente wie `universe` nicht aktiviert). *„Unmet dependencies“* oder *„held broken packages“* bedeutet, dass die verlangte Version eines Pakets nicht zu den installierten passt, häufig durch Mischen von Quellen oder Versionen; `apt-cache policy` zeigt die Herkunft. *Signaturfehler* (NO_PUBKEY, „GPG error“) deuten auf einen fehlenden oder abgelaufenen Schlüssel der Quelle hin (Abschnitt 7.5). *„404 Not Found“* beim Herunterladen bedeutet meist veraltete Paketlisten: `apt update` wiederholen. *Platzmangel* (Abschnitt 12.3) bricht Installationen ab. Zusätzlich hilft `apt-mark hold paket`, ein Paket vor einem Update zu bewahren, bis man es prüfen konnte (rückgängig mit `unhold`).

Auf Red-Hat-Systemen entsprechen dem: `dnf` meldet Konflikte und fehlende Abhängigkeiten im Klartext, `sudo dnf clean all` räumt den Zwischenspeicher, `dnf history undo` nimmt eine Transaktion zurück (Beispiele nicht auf dem Testsystem ausgeführt), und `rpm --rebuilddb` ist die Reparatur einer beschädigten Datenbank. Bei allen Reparaturen gilt: nicht mehrere Dinge gleichzeitig ändern (Abschnitt 12.1), vorher Zustand notieren und, wo möglich, einen Schnappschuss anlegen.

### Typische Fehler und Stolperfallen.

Falsch: bei der Sperrmeldung die Sperrdatei sofort mit `rm` zu löschen, während ein Update läuft; das kann die Datenbank beschädigen. Falsch: `--force-depends` oder ähnliche Optionen als Abkürzung zu nutzen; sie erzeugen Systeme, in denen Programme beim Start abstürzen. Falsch: Pakete aus verschiedenen Releases mit `apt install paket/release` zu mischen, ohne die Folgen zu bedenken. Falsch: Fehlermeldungen nicht zu lesen und stattdessen wahllos Reparaturbefehle zu probieren.

### Praxisbezug.

Typische Einsatzsituation: Ein nächtliches automatisches Update läuft noch, während der Administrator morgens eine Installation startet und die Sperrmeldung sieht. Wer die Ursache versteht, wartet fünf Minuten. In Pipelines von Containern scheitern Bauläufe an veralteten Paketlisten (404), was durch `apt-get update` in derselben Zeile wie `install` verhindert wird.

## Übungsaufgaben zu Modul 7

**Aufgabe 1.** Erklären Sie mit eigenen Worten die Begriffe Paket, Abhängigkeit und Repository. Warum gibt es zwei Ebenen von Werkzeugen (`dpkg`/`rpm` und `apt`/`dnf`)?

**Aufgabe 2.** Was ist der Unterschied zwischen `apt update` und `apt upgrade`? Was bewirken `remove`, `purge` und `autoremove`?

**Aufgabe 3.** Ordnen Sie zu: Welche `dpkg`- und welche `rpm`-Befehle beantworten (a) „Welche Dateien gehören zu einem Paket?“ und (b) „Zu welchem Paket gehört diese Datei?“

**Aufgabe 4.** Praktisch: Finden Sie heraus, zu welchem Paket `/usr/bin/curl` gehört, welche Version installiert ist und von welchen Paketen es abhängt.

**Aufgabe 5.** Praktisch: Ermitteln Sie per Simulation (ohne Installation), welche Pakete zusätzlich installiert würden, wenn Sie `htop` installieren, und wie viele Pakete derzeit aktualisierbar sind.

**Aufgabe 6.** Erklären Sie, warum man Pakete aus Drittanbieter-Repositories nur mit größter Vorsicht installiert, und beschreiben Sie, wie `Signed-By` das Risiko begrenzt.

**Aufgabe 7.** Praktisch: Entpacken Sie ein selbst erzeugtes Archiv sicher. Legen Sie ein Verzeichnis mit zwei Dateien an, packen Sie es als `.tar.gz`, bilden Sie eine SHA-256-Prüfsumme, sehen Sie den Inhalt an, ohne zu entpacken, und entpacken Sie es dann in ein Zielverzeichnis.

**Aufgabe 8.** Praktisch und anspruchsvoll: Schreiben Sie ein Skript `update-check.sh`, das (1) die Paketlisten aktualisiert, (2) die Zahl der aktualisierbaren Pakete ausgibt, (3) anzeigt, ob ein Neustart erforderlich ist, und (4) mit Exit Code 1 endet, wenn Aktualisierungen anstehen, sonst mit 0.

## Lösungen zu Modul 7

**Lösung 1.** Ein Paket bündelt Dateien und Metadaten. Eine Abhängigkeit ist ein anderes Paket, das für das Funktionieren nötig ist. Ein Repository ist ein signierter Paketserver mit Index. Das Low-Level-Werkzeug verarbeitet einzelne Paketdateien und die lokale Datenbank, das High-Level-Werkzeug besorgt Pakete aus Repositories und löst Abhängigkeiten auf, bevor es das Low-Level-Werkzeug aufruft.

**Lösung 2.** `update` lädt nur die Paketlisten, `upgrade` installiert neuere Versionen der installierten Pakete. `remove` löscht ein Paket, behält aber Konfigurationsdateien; `purge` löscht auch diese; `autoremove` entfernt nicht mehr benötigte automatisch installierte Abhängigkeiten.

**Lösung 3.** (a) `dpkg -L paket` beziehungsweise `rpm -ql paket`; (b) `dpkg -S pfad` beziehungsweise `rpm -qf pfad`.

**Lösung 4.** `dpkg -S /usr/bin/curl` nennt das Paket `curl`; `dpkg -s curl | grep Version` zeigt die Version; `apt-cache depends --no-recommends --no-suggests curl` listet `libc6`, `libcurl4t64` und `zlib1g` (Stand des Testsystems).

**Lösung 5.** `apt-get -s install htop` zeigt die Simulation mit den zusätzlichen Paketen (auf dem Testsystem `libnl-3-200` und `libnl-genl-3-200`); `apt list --upgradable 2>/dev/null | tail -n +2 | wc -l` zählt die aktualisierbaren Pakete (die erste Zeile „Listing...“ wird übersprungen).

**Lösung 6.** Paketskripte laufen mit Root-Rechten; wer die Quelle kontrolliert, kann beliebigen Code auf Ihrem System ausführen. `Signed-By` bindet einen Schlüssel an genau eine Quelle, sodass Pakete nur dann akzeptiert werden, wenn ihr Index mit diesem Schlüssel signiert ist; der Schlüssel eines Anbieters kann so keine fremden Quellen beglaubigen. Es ersetzt aber nicht die Frage, ob dem Anbieter zu trauen ist.

**Lösung 7.** Eine mögliche Lösung:

```bash
mkdir -p proj-1.0 && echo 'echo hi' > proj-1.0/run.sh && echo README > proj-1.0/README
tar -czf proj-1.0.tar.gz proj-1.0
sha256sum proj-1.0.tar.gz > proj-1.0.tar.gz.sha256
tar -tzf proj-1.0.tar.gz
mkdir -p ziel && sha256sum -c proj-1.0.tar.gz.sha256 && tar -xzf proj-1.0.tar.gz -C ziel
ls ziel/proj-1.0
```

Die Prüfsummendatei wird mit `sha256sum -c` geprüft, bevor entpackt wird; die Verkettung mit `&&` sorgt dafür, dass bei einer Abweichung nichts entpackt wird. Der Inhalt wurde zuvor mit `-t` angesehen.

**Lösung 8.** Eine mögliche Lösung:

```bash
#!/bin/bash
# update-check.sh - prueft, ob Aktualisierungen anstehen
set -u
sudo apt-get update -qq || { echo "apt update fehlgeschlagen" >&2; exit 2; }
anzahl=$(apt list --upgradable 2>/dev/null | tail -n +2 | wc -l)
echo "Aktualisierbare Pakete: $anzahl"
if [ -f /var/run/reboot-required ]; then
    echo "Neustart erforderlich"
else
    echo "Kein Neustart erforderlich"
fi
[ "$anzahl" -eq 0 ]
```

Die letzte Zeile ist ein Test, dessen Ergebnis zum Exit Code des Skripts wird: 0, wenn keine Aktualisierungen anstehen, sonst 1. Das Skript lässt sich so in ein Monitoring oder in Cron einbinden. Der Rückgabewert 2 kennzeichnet einen Fehler beim Aktualisieren der Paketlisten. `apt list` gibt für Skripte eine Warnung aus, weil seine Ausgabe nicht stabil ist; deshalb wird sie hier nach `/dev/null` umgeleitet, in der Praxis ist `apt-get -s upgrade` die stabilere Alternative.
