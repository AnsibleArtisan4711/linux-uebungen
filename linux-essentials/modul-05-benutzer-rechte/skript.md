# Modul 05 - Benutzer, Gruppen und Rechte

> **Hinweis zu diesem Kapitel:** Das ist das Kapitel des Skripts „Linux Essentials – Lernmodule“, aus der LaTeX-Quelle in Markdown umgewandelt (Text und Listings unverändert, farbige Boxen als Zitatblöcke mit fettem Titel, Aufgaben und Lösungen als fortlaufend nummerierte Absätze). Laut Skript wurden die Beispiele, soweit es in einer Testumgebung möglich war, auf einem Ubuntu-24.04-System mit Bash ausprobiert; systemabhängige Ausgaben (Datum, Benutzernamen, Kernelversionen) sind Beispielausgaben. Für dieses Repository wurden die Listings **nicht erneut ausgeführt**. Befehle, die Daten löschen oder Systembereiche verändern, sind im Text gekennzeichnet; führen Sie sie nur in einer Übungsumgebung (zum Beispiel einer virtuellen Maschine) aus. Übersicht zum Modul: [README](README.md).

**Geplante Dauer:** 8 Stunden, **Priorität:** 1 (1 = höchste)

Linux ist von Grund auf ein Mehrbenutzersystem. Jeder Prozess und jede Datei gehört einem Benutzer und einer Gruppe, und bei jedem Zugriff prüft der Kernel, ob die Rechte ausreichen. Diese Rechteverwaltung ist die Grundlage der Sicherheit: Sie verhindert, dass ein Benutzer die Daten eines anderen liest, dass ein abgestürztes Programm das System beschädigt und dass ein eingeschleuster Schadcode mehr Schaden anrichtet, als seine Rechte erlauben. Dieses Modul erklärt Konten, Gruppen, Passwortspeicherung, das Lesen und Setzen von Dateirechten, Eigentümerwechsel, die Sonderrechte SUID, SGID und Sticky Bit sowie die kontrollierte Rechteerhöhung mit `su` und `sudo`.

## Lerneinheiten dieses Moduls

| **Nr.** | **Lerneinheit**                            | **Dauer (h)** | **Prio** |
|--------:|:-------------------------------------------|--------------:|---------:|
|     5.1 | Benutzerkonten                             |             1 |        1 |
|     5.2 | Gruppenverwaltung                          |             1 |        1 |
|     5.3 | Passwörter und Shadow-Datei                |             1 |        1 |
|     5.4 | Dateirechte lesen                          |             1 |        1 |
|     5.5 | Rechte setzen                              |             1 |        1 |
|     5.6 | Eigentümer ändern                          |             1 |        1 |
|     5.7 | Sonderrechte                               |             1 |        1 |
|     5.8 | Privilege Escalation Basics                |             1 |        1 |
|         | **Summe der Lerneinheiten**                |         **8** |          |
|         | **Dauer laut Blatt „Lehrplan in Modulen“** |         **8** |          |

Die Stundensumme stimmt mit dem Modulblatt überein. Viele Beispiele in diesem Modul benötigen Administratorrechte. Führen Sie sie ausschließlich in einer Übungs-VM aus, nicht auf einem produktiv genutzten System. Die Beispielnamen `anna`, `ben` und `projekt` sind frei gewählt.

## 5.1 Benutzerkonten

Für den Kernel ist ein Benutzer vor allem eine Zahl: die *Benutzerkennung* (User ID, *UID*). Der Name wie `anna` ist nur ein Etikett für Menschen. Der Benutzer mit der UID 0 ist der Administrator `root`; für ihn überspringt der Kernel die meisten Rechteprüfungen. Daneben gibt es *Systembenutzer*, unter deren Konto Dienste laufen (etwa `www-data` für Webserver oder `sshd`), damit ein kompromittierter Dienst nur begrenzten Zugriff hat. Sie haben keine Anmeldung, ihre Shell ist `/usr/sbin/nologin` oder `/bin/false`. Die UIDs gewöhnlicher Benutzer beginnen auf modernen Systemen bei 1000; der Wert steht in `/etc/login.defs` (Variable `UID_MIN`). Systemkonten liegen darunter.

Die Konten stehen in der Textdatei `/etc/passwd`, die für alle Benutzer lesbar ist. Jede Zeile hat sieben, durch Doppelpunkte getrennte Felder: Benutzername, ein Platzhalter für das Passwort (heute ein `x`, weil die Hashes in `/etc/shadow` liegen), UID, Gruppen-ID der primären Gruppe, ein Kommentarfeld (oft der volle Name), das Home-Verzeichnis und die Anmelde-Shell. Ein Beispiel:

```text
anna:x:1001:1001:Anna Muster:/home/anna:/bin/bash
www-data:x:33:33:www-data:/var/www:/usr/sbin/nologin
```

Die Datei bearbeitet man nicht von Hand, sondern mit den Werkzeugen. `useradd` legt ein Konto an, `usermod` ändert eines, `userdel` löscht eines. Auf Debian und Ubuntu gibt es zusätzlich das freundlichere `adduser`, das Fragen stellt und das Home-Verzeichnis automatisch erzeugt. Beim Anlegen kopiert das System den Inhalt von `/etc/skel` (Vorlagen für Home-Verzeichnisse) in das neue Home-Verzeichnis. Die Auskunft über Benutzer geben `id` (UID, GID und Gruppen), `whoami` (Name des aktuellen Benutzers) und `getent passwd name` (liest auch zentrale Verzeichnisse wie LDAP, nicht nur die lokale Datei).

```bash
sudo useradd -m -s /bin/bash anna      # -m: Home-Verzeichnis anlegen, -s: Shell
sudo passwd anna                       # Passwort setzen (interaktiv)
id anna                                # UID, GID, Gruppen
getent passwd anna                     # Zeile aus passwd
ls -la /home/anna | head -n 6          # Dateien aus /etc/skel

# Normale Benutzer (UID >= 1000) auflisten
awk -F: '$3 >= 1000 && $3 < 65534 {printf "%-10s UID=%s Home=%s Shell=%s\n", $1, $3, $6, $7}' /etc/passwd

sudo usermod -s /usr/sbin/nologin anna  # Anmeldung sperren (Shell aendern)
sudo userdel -r anna                    # Konto UND Home-Verzeichnis loeschen
```

`useradd -m -s /bin/bash anna` erzeugt das Konto mit Home-Verzeichnis und Shell; ohne `-m` fehlt je nach Konfiguration das Verzeichnis. Das Passwort setzt man separat mit `passwd`. `id anna` zeigt, was der Kernel über das Konto weiß, zum Beispiel `uid=1001(anna) gid=1001(anna) groups=1001(anna)`. Das `awk`-Beispiel liest `/etc/passwd` mit Doppelpunkt als Trennzeichen (`-F:`), wählt Zeilen aus, deren drittes Feld (UID) mindestens 1000 und kleiner als 65534 ist (der Benutzer `nobody` liegt meist bei 65534), und gibt formatiert Name, UID, Home und Shell aus. `usermod -s` ändert die Shell, `userdel -r` entfernt das Konto samt Home-Verzeichnis; ohne `-r` bleiben die Dateien liegen.

Zwei Fähigkeiten ergänzen das Bild. `who` und `w` zeigen, wer gerade angemeldet ist, `last` listet frühere Anmeldungen aus `/var/log/wtmp`. Und die Datei `/etc/shells` enthält die erlaubten Anmelde-Shells; eine Shell, die dort fehlt, kann je nach Dienst die Anmeldung verhindern.

### Typische Fehler und Stolperfallen.

Falsch: `useradd anna` ohne `-m` und ohne Shell und dann zu wundern, dass es kein Home-Verzeichnis gibt oder die Shell `/bin/sh` ist. Richtig: Optionen angeben oder `adduser` nutzen. Ein weiterer Fehler: Konten für Dienste mit Login-Shell anlegen; ein Dienstkonto braucht keine Shell (`-s /usr/sbin/nologin`). Ein dritter: Einen Benutzer zu löschen, dessen Dateien noch gebraucht werden, ohne sie zu sichern; die Dateien behalten die nackte UID und fallen später einem neuen Benutzer mit gleicher UID zu. Zudem vermeiden Administratoren, die UID 0 an einen zweiten Benutzer zu vergeben, weil das ein zweiter Administrator wäre.

### Praxisbezug.

Bei Mitarbeiterwechseln gehört das Sperren (nicht Löschen) von Konten zum Standardprozess: Konto sperren, Daten sichern, später entfernen. In größeren Umgebungen stammen Benutzer aus einem zentralen Verzeichnisdienst (LDAP, Active Directory); `getent passwd` zeigt sie unabhängig vom Speicherort an.

## 5.2 Gruppenverwaltung

Würde man Rechte nur einzelnen Benutzern zuweisen, wäre die Verwaltung bei mehreren Personen unübersichtlich. Deshalb fasst man Benutzer zu *Gruppen* zusammen und vergibt Rechte an die Gruppe. Jede Gruppe hat eine *Gruppenkennung* (GID). Jeder Benutzer hat genau eine *primäre Gruppe*, die im vierten Feld von `/etc/passwd` steht und mit der neue Dateien standardmäßig angelegt werden, und beliebig viele *sekundäre Gruppen* (supplementary groups) für zusätzliche Zugriffe. Auf Debian und Ubuntu erhält jeder neue Benutzer standardmäßig eine eigene gleichnamige primäre Gruppe.

Die Gruppen stehen in `/etc/group` mit vier Feldern: Gruppenname, Passwortplatzhalter, GID und eine Liste der sekundären Mitglieder. Das Werkzeug `groups` zeigt die Gruppen eines Benutzers, `id` zeigt zusätzlich die Zahlen. `groupadd` erstellt eine Gruppe, `groupdel` löscht sie. Mitglieder fügt man mit `usermod -aG gruppe benutzer` hinzu oder mit `gpasswd -a benutzer gruppe`; entfernen kann man sie mit `gpasswd -d benutzer gruppe`. Auf Debian und Ubuntu gibt es außerdem `adduser benutzer gruppe`.

```bash
sudo groupadd projekt                  # neue Gruppe
sudo usermod -aG projekt anna          # anna zur Gruppe hinzufuegen (a = append!)
id anna                                # zeigt die neue Gruppe
groups anna                            # Kurzform
getent group projekt                   # projekt:x:1005:anna
sudo gpasswd -d anna projekt           # wieder entfernen
getent group projekt                   # Mitgliederliste leer
newgrp projekt                         # Sitzung mit primaerer Gruppe projekt
```

Beispielausgabe von `id anna` nach dem Hinzufügen: `uid=1001(anna) gid=1001(anna) groups=1001(anna),1005(projekt)`. Die Option `-a` (append) bei `usermod -aG` ist entscheidend: Ohne `-a` *ersetzt* `-G` die gesamte Liste der sekundären Gruppen durch die angegebenen, was Benutzer unbemerkt aus anderen Gruppen wirft. Eine Gruppenänderung wirkt nicht in bereits laufenden Sitzungen: Der Kernel kennt die Gruppen eines Prozesses ab dem Anmeldezeitpunkt. Der Benutzer muss sich neu anmelden; als schneller Weg zum Testen startet `newgrp projekt` eine Shell mit der neuen Gruppe als primärer Gruppe (der Benutzer muss Mitglied sein).

Das Gruppenmodell erklärt Gruppen wie `sudo` (Administratorrechte auf Debian und Ubuntu) oder `wheel` (bei Red Hat), `adm` (Lesen von Logdateien), `docker` (Zugriff auf Docker, faktisch Administratorrechte), `dialout` (serielle Schnittstellen) oder `video` (Zugriff auf Grafikgeräte). Das Hinzufügen zu einer Gruppe ist also ein Rechtegewinn.

### Typische Fehler und Stolperfallen.

Falsch: `usermod -G projekt anna`. Das Weglassen von `-a` entfernt anna aus allen anderen sekundären Gruppen, etwa `sudo`, und sperrt sie unter Umständen aus. Richtig: `usermod -aG projekt anna`. Falsch ist außerdem, nach dem Hinzufügen sofort zu testen und sich zu wundern, dass der Zugriff nicht klappt; die Sitzung muss neu gestartet werden. Und: Wer `docker` oder `sudo` an unbedarfte Benutzer vergibt, vergibt de facto `root`-Rechte.

### Praxisbezug.

Projektgruppen sind das Standardinstrument für gemeinsame Verzeichnisse: Alle Mitglieder des Teams gehören zur Gruppe `projekt`, das Verzeichnis gehört der Gruppe (Abschnitt 5.7 zeigt, wie das SGID-Bit dafür sorgt, dass neue Dateien die Gruppe erben). Bei der Rechteprüfung in Audits fragt man deshalb als Erstes: Wer ist in welcher privilegierten Gruppe?

## 5.3 Passwörter und Shadow-Datei

Früher stand das Passwort-Hash im vierten Feld der lesbaren Datei `/etc/passwd`. Weil jeder Benutzer diese Datei lesen darf (sie ist für die Namensauflösung nötig), konnte jeder die Hashes kopieren und offline knacken. Deshalb liegen die Hashes heute in `/etc/shadow`, die nur `root` und eine besondere Gruppe lesen dürfen (typisch Rechte `640`, Eigentümer `root`, Gruppe `shadow`). In `/etc/passwd` steht an der Stelle nur ein `x` als Verweis.

Ein *Hash* ist das Ergebnis einer Einwegfunktion: Aus dem Passwort lässt sich der Hash berechnen, aber aus dem Hash nicht das Passwort. Das System speichert nie das Passwort selbst. Beim Anmelden hasht es die Eingabe und vergleicht. Damit zwei Benutzer mit demselben Passwort nicht denselben Hash haben und vorberechnete Tabellen (Rainbow Tables) nutzlos werden, wird dem Passwort ein zufälliger Wert beigemischt, das *Salt*. Moderne Verfahren sind zusätzlich absichtlich rechenintensiv, damit das Durchprobieren vieler Passwörter teuer ist.

Jede Zeile in `/etc/shadow` hat neun Felder, durch Doppelpunkte getrennt: Benutzername, Passwort-Hash, Datum der letzten Änderung (in Tagen seit dem 1. 1. 1970), minimale Tage zwischen Änderungen, maximale Gültigkeit, Warnzeit vor Ablauf, Tage der Gnadenfrist nach Ablauf, Ablaufdatum des Kontos und ein reserviertes Feld. Das Hash-Feld hat die Form `$ID$Salt$Hash`; die ID nennt das Verfahren: `$6$` steht für SHA-512, `$5$` für SHA-256, `$y$` für yescrypt, `$1$` für das veraltete MD5. Ein `!` am Anfang oder ein `*` anstelle des Hashes bedeutet, dass kein Passwort-Login möglich ist (gesperrt oder Konto ohne Passwort).

> **Ergänzung aus der Nachrecherche**
>
> Stand der Abfrage am 24.10.2026: Laut der Ubuntu-Sicherheitsdokumentation nutzt Ubuntu seit 22.04 LTS standardmäßig *yescrypt* für Passwort-Hashes; frühere LTS-Versionen (14.04 bis 20.04) verwendeten SHA-512. Das Fedora-Projekt hat yescrypt mit Fedora 35 zum Standard gemacht; dort erkennt man die Hashes am Präfix `$y$` und bestehende SHA-512-Hashes bleiben gültig. Auf dem Testsystem für dieses Skript (Ubuntu 24.04) steht in `/etc/login.defs` allerdings noch `ENCRYPT_METHOD SHA512`; das tatsächlich verwendete Verfahren wird auf manchen Distributionen in der PAM-Konfiguration festgelegt. Prüfen Sie daher stets die Präfixe in `/etc/shadow` und die Dokumentation Ihrer Distribution.

Das Werkzeug `passwd` setzt Passwörter und sperrt Konten: `passwd -l anna` sperrt (stellt ein `!` vor den Hash), `passwd -u anna` entsperrt, `passwd -S anna` zeigt den Status. Mit `chage` verwaltet man die Alterungsregeln: `chage -l anna` zeigt sie, `chage -M 90 anna` setzt die maximale Gültigkeit auf 90 Tage, `chage -d 0 anna` erzwingt eine Änderung beim nächsten Login.

```bash
sudo grep '^anna' /etc/shadow | cut -c1-30     # nur Anfang anzeigen
sudo chage -l anna                             # Altersdaten
sudo passwd -S anna                            # Status: L=gesperrt, P=Passwort
sudo passwd -l anna                            # sperren
sudo passwd -u anna                            # entsperren
sudo chage -M 90 -W 7 anna                     # 90 Tage gueltig, 7 Tage Warnung
ls -l /etc/passwd /etc/shadow                  # Rechte vergleichen

# Salt-Effekt: gleiches Passwort, verschiedenes Salt -> anderer Hash
openssl passwd -6 -salt Salz1234 geheim
openssl passwd -6 -salt Anders99 geheim
```

Die Ausgabe der ersten Zeile zeigt zum Beispiel `anna:$y$j9T$...` oder `anna:!:20750:0:99999:7:::`; ein Ausrufezeichen alleine bedeutet „noch kein Passwort gesetzt“. Die letzten zwei Befehle erzeugen SHA-512-Hashes für dasselbe Passwort mit unterschiedlichem Salt. Das Ergebnis beginnt jeweils mit `$6$Salz1234$` beziehungsweise `$6$Anders99$` und die Hashwerte unterscheiden sich vollständig, obwohl das Passwort gleich ist. Mit gleichem Salt entsteht stets derselbe Hash, was zeigt, dass es sich um eine Berechnung handelt und nicht um Verschlüsselung. Ein Zählbeispiel für die Prüfung gesperrter Konten:

```bash
sudo awk -F: '$2 ~ /^[!*]/ {n++} END {print n " Konten ohne Passwort-Login"}' /etc/shadow
sudo awk -F: '$2 == "" {print "OHNE PASSWORT: " $1}' /etc/shadow
```

Die erste Zeile zählt die Konten, deren Hash-Feld mit `!` oder `*` beginnt (Systemkonten und gesperrte Konten). Die zweite Zeile findet Konten mit *leerem* Hash-Feld, die sich ohne Passwort anmelden könnten, ein ernstes Sicherheitsproblem, das normalerweise nicht vorkommen darf.

### Typische Fehler und Stolperfallen.

Falsch: `/etc/shadow` mit einem normalen Editor bearbeiten oder Zugriffsrechte lockern. Richtig: ausschließlich `passwd`, `chage` und `usermod` nutzen; in Ausnahmefällen `vipw -s`, das die Datei sperrt. Falsch: Passwörter in Skripten oder Befehlszeilen mitschreiben, etwa `echo "anna:geheim" | chpasswd` in einem Skript, das jeder lesen kann; der Befehl steht dann auch in der History. Außerdem: Ein „gesperrtes“ Konto per `passwd -l` verhindert nur die Passwort-Anmeldung, nicht die Anmeldung mit SSH-Schlüssel. Wer ein Konto wirklich stilllegen will, setzt auch ein Ablaufdatum (`chage -E 0`) oder die Shell `nologin`.

### Praxisbezug.

Richtlinien zur Passwortqualität und Ablaufdauer setzt man in `/etc/login.defs` und im PAM-Modul `pam_pwquality`. Bei Datenschutzvorfällen mit gestohlenen Hash-Datenbanken zeigt sich der Wert von Salt und rechenintensiven Verfahren. Moderne Umgebungen setzen für Administratoren ohnehin auf Schlüsselanmeldung und Mehrfaktor-Verfahren statt auf Passwörter (Modul 9 und 10).

## 5.4 Dateirechte lesen

Jede Datei hat einen *Eigentümer* (Owner) und eine *Gruppe*, und für drei Klassen von Zugreifenden werden Rechte vergeben: den Eigentümer (*u* wie user), die Gruppe (*g*) und alle anderen (*o* wie others). Für jede Klasse gibt es drei Rechte: Lesen (*r*), Schreiben (*w*) und Ausführen (*x*). Das ergibt die neun Zeichen, die `ls -l` nach dem Typzeichen anzeigt.

```text
-rwxr-x---  1 anna projekt  412 Oct 24 10:12 backup.sh
 \_/\_/\_/    |   |   |       |        |        |
  |  |  |     |   |   |       |        |        Name
  |  |  |     |   |   |       |        Aenderungsdatum
  |  |  |     |   |   |       Groesse in Bytes
  |  |  |     |   |   Gruppe
  |  |  |     |   Eigentuemer
  |  |  |     Anzahl der Hardlinks
  |  |  Rechte fuer alle anderen (o)
  |  Rechte fuer die Gruppe (g)
  Rechte fuer den Eigentuemer (u)
```

Hier darf der Eigentümer `anna` lesen, schreiben und ausführen (`rwx`), Mitglieder der Gruppe `projekt` lesen und ausführen (`r-x`) und alle anderen gar nichts (`---`). Die Bedeutung der Rechte unterscheidet sich bei Dateien und Verzeichnissen. Bei einer *Datei* bedeutet `r` den Inhalt lesen, `w` den Inhalt ändern und `x` die Datei als Programm ausführen. Bei einem *Verzeichnis* bedeutet `r` die Namen der enthaltenen Einträge auflisten, `w` Einträge anlegen, umbenennen und löschen (und zwar *unabhängig* vom Recht an der Datei selbst) und `x` das Verzeichnis betreten und auf enthaltene Dateien zugreifen. Ein Verzeichnis ohne `x` ist also nicht zu durchsuchen, auch wenn man darin Dateinamen lesen darf.

Die Rechte werden auch als Zahl in *Oktaldarstellung* geschrieben. Jedes Recht hat einen Wert: `r` = 4, `w` = 2, `x` = 1. Die Werte werden pro Klasse addiert, sodass `rwx` = 7, `r-x` = 5, `rw-` = 6, `r--` = 4 und `---` = 0. Das Beispiel `rwxr-x---` entspricht also der Zahl `750`. Wichtig ist die Prüfreihenfolge: Der Kernel prüft zuerst, ob der Zugreifende der Eigentümer ist; dann gelten *nur* die Eigentümerrechte. Ist er nicht Eigentümer, aber in der Gruppe, gelten die Gruppenrechte. Sonst gelten die Rechte für andere. Die Rechte werden also nicht addiert: Ist der Eigentümer `---` gesetzt und die Gruppe `rwx`, kann der Eigentümer trotzdem nicht lesen, obwohl er Mitglied der Gruppe ist. `root` unterliegt diesen Prüfungen in der Regel nicht.

```bash
echo geheim > f.txt
sudo chown anna:projekt f.txt
chmod 640 f.txt
ls -l f.txt                             # -rw-r----- 1 anna projekt 7 ... f.txt
stat -c '%A  %a  %U:%G  %n' f.txt       # -rw-r-----  640  anna:projekt  f.txt

sudo -u anna cat f.txt                  # Eigentuemer: darf lesen
sudo -u ben  cat f.txt                  # ben: nicht in Gruppe -> Permission denied

namei -l /srv/projekt/f.txt             # Rechte jedes Pfadbestandteils
[ -r f.txt ] && echo "lesbar" || echo "nicht lesbar"
```

Die erste Gruppe von Befehlen erzeugt eine Datei, setzt Eigentümer und Gruppe, vergibt `640` und zeigt das Ergebnis auf zwei Arten: `ls -l` und `stat` mit eigenem Format (`%A` symbolisch, `%a` oktal, `%U:%G` Eigentümer und Gruppe). `sudo -u benutzer befehl` führt einen Befehl als anderer Benutzer aus; so lässt sich prüfen, was `anna` und `ben` sehen. Bei `ben` scheitert der Zugriff mit „Permission denied“, weil er weder Eigentümer noch Gruppenmitglied ist. `namei -l` zeigt die Rechte aller Verzeichnisse entlang des Pfads; das ist das Werkzeug der Wahl, wenn ein Zugriff scheitert, obwohl die Datei selbst offen scheint, denn jedes übergeordnete Verzeichnis braucht das `x`-Recht. Die Testklammer `[ -r f.txt ]` prüft, ob der aktuelle Benutzer lesen darf.

### Typische Fehler und Stolperfallen.

Falsch: aus `rwxrwxrwx` („alle dürfen alles“) abzuleiten, das sei „einfach“. Das ist fast nie richtig und ein Sicherheitsproblem. Falsch ist auch die Annahme, die Rechte der Gruppe würden zu den Rechten des Eigentümers addiert; es gilt die erste passende Klasse. Ein dritter Irrtum: Zum *Löschen* einer Datei braucht man nicht das Schreibrecht an der Datei, sondern das Schreibrecht (und `x`) am *Verzeichnis*. Wer in einem Verzeichnis schreiben darf, kann fremde Dateien darin löschen, außer das Sticky Bit ist gesetzt (Abschnitt 5.7).

### Praxisbezug.

Die häufigste Fehlermeldung im Administrationsalltag ist „Permission denied“. Die Diagnose folgt immer demselben Weg: Wer bin ich (`id`)? Wem gehört die Datei (`ls -l`)? Gelten die Rechte aller Verzeichnisse im Pfad (`namei -l`)? Bei Webservern ist der Dienstbenutzer (etwa `www-data`) derjenige, dessen Rechte zählen, nicht der eigene Benutzer.

> **Merke**
>
> Drei Klassen (u, g, o), drei Rechte (r=4, w=2, x=1). Es gilt die erste zutreffende Klasse: Eigentümer, sonst Gruppe, sonst andere. Bei Verzeichnissen bedeutet `r` auflisten, `w` anlegen und löschen, `x` betreten.

## 5.5 Rechte setzen

Rechte ändert man mit `chmod` (change mode). Er kennt zwei Schreibweisen. In der *symbolischen Schreibweise* gibt man an, *wen* man ändert (`u`, `g`, `o` oder `a` für alle), *wie* (`+` hinzufügen, `-` entfernen, `=` exakt setzen) und *was* (`r`, `w`, `x`). Beispiele: `chmod u+x skript.sh` gibt dem Eigentümer das Ausführungsrecht, `chmod go-w datei` entzieht Gruppe und anderen das Schreibrecht, `chmod a=r datei` setzt für alle exakt nur Leserecht. Mehrere Angaben trennt man mit Kommas: `chmod u=rwx,g=rx,o= datei`. In der *oktalen Schreibweise* setzt man alle Rechte auf einmal mit einer Zahl: `chmod 640 datei`. Die symbolische Form eignet sich für kleine Änderungen, die oktale für das vollständige Festlegen. Mit `-R` wirkt `chmod` rekursiv auf ganze Verzeichnisbäume.

Das große `X` ist besonders hilfreich: Es setzt das Ausführungsrecht nur bei Verzeichnissen und bei Dateien, die bereits für irgendjemanden ausführbar sind. So lässt sich mit `chmod -R u=rwX,go=rX baum` ein ganzer Baum sinnvoll freigeben, ohne alle normalen Dateien ausführbar zu machen.

Welche Rechte neu angelegte Dateien erhalten, bestimmt die *umask*. Neue Dateien starten mit `666`, neue Verzeichnisse mit `777`; die umask nennt, welche Bits davon abgezogen (maskiert) werden. Bei der üblichen umask `022` ergibt das Dateien mit `644` und Verzeichnisse mit `755`; bei der strengeren `077` Dateien mit `600` und Verzeichnisse mit `700`. Die aktuelle umask zeigt der Befehl `umask`. Das Ausführungsrecht erhalten Dateien beim Anlegen nie automatisch, weil die Startbasis `666` ist.

```bash
touch skript.sh
chmod u+x skript.sh              # nur der Eigentuemer darf ausfuehren
ls -l skript.sh                  # -rwxr--r--
chmod 640 daten.txt              # rw- r-- ---
chmod g+w,o-r daten.txt          # symbolisch aendern
chmod a=r hinweis.txt            # alle nur lesen
stat -c '%a %A %n' skript.sh daten.txt hinweis.txt

mkdir -p web/bilder && touch web/index.html web/bilder/logo.png
chmod -R u=rwX,go=rX web         # Verzeichnisse mit x, Dateien ohne x
ls -lR web

umask                            # 0022
( umask 077; touch privat.txt; mkdir privat-ordner )
ls -ld privat.txt privat-ordner  # -rw------- und drwx------
touch normal.txt; ls -l normal.txt   # -rw-r--r--
```

In den ersten Zeilen wird ein Skript ausführbar gemacht, was für Skripte Voraussetzung ist (Modul 11). Die Beispiele mit Zahlen und Symbolen zeigen beide Schreibweisen für dasselbe Ziel. `chmod -R u=rwX,go=rX web` setzt für den Eigentümer Lesen und Schreiben, für alle anderen nur Lesen, und das `X` liefert zusätzlich überall dort das Betreten-Recht, wo es ein Verzeichnis ist. Die Zeile mit der umask in Klammern startet eine Unter-Shell, damit die strengere umask nur dort gilt; die darin angelegte Datei erhält `600`, das Verzeichnis `700`. Zum Vergleich entsteht außerhalb mit `022` eine Datei mit `644`.

Einige bewährte Richtwerte nach dem Prinzip der geringsten Rechte: private Schlüssel und Passwortdateien `600`; Skripte `755` oder `700`; Konfigurationsdateien mit Geheimnissen `640` mit passender Gruppe; persönliche Verzeichnisse `700` oder `750`; gemeinsame Verzeichnisse `2770` (mit SGID, Abschnitt 5.7). Der SSH-Client weigert sich übrigens, einen privaten Schlüssel zu verwenden, dessen Rechte zu offen sind.

### Typische Fehler und Stolperfallen.

Der klassische Fehler ist `chmod 777` als „Lösung“ für jedes Rechteproblem. Das öffnet die Datei für alle Benutzer und alle Dienste und ist eine Sicherheitslücke. Richtig: die Ursache finden (falscher Eigentümer? fehlende Gruppe?) und gezielt korrigieren. Falsch: `chmod -R 644 verzeichnis`; Verzeichnisse brauchen `x`, sonst ist der Inhalt nicht mehr erreichbar. Richtig: `X` nutzen oder mit `find` getrennt für Dateien und Verzeichnisse vorgehen: `find baum -type d -exec chmod 755 {} +` und `find baum -type f -exec chmod 644 {} +`. Falsch ist außerdem `chmod -R` auf `/` oder auf Systemverzeichnisse; das kann ein System unbrauchbar machen.

### Praxisbezug.

Nach dem Hochladen einer Website prüft man, dass Verzeichnisse `755` und Dateien `644` haben und dass Konfigurationsdateien mit Datenbankpasswörtern nur für den Webserver-Benutzer lesbar sind. In Audits ist die Suche nach weltweit beschreibbaren Dateien mit `find / -xdev -perm -0002 -type f` ein Standardtest (Modul 10).

## 5.6 Eigentümer ändern

Rechte sind nur so gut wie die Zuordnung von Eigentümer und Gruppe. Nach dem Kopieren von Dateien, dem Entpacken von Archiven als `root` oder dem Wiederherstellen eines Backups stimmt die Zuordnung oft nicht. Zwei Befehle korrigieren sie: `chown` (change owner) setzt Eigentümer und/oder Gruppe, `chgrp` ändert nur die Gruppe. Die Schreibweise `chown benutzer:gruppe datei` setzt beides, `chown benutzer datei` nur den Eigentümer, `chown :gruppe datei` nur die Gruppe. Mit `-R` wirkt es rekursiv.

Wer darf das? Den *Eigentümer* einer Datei darf nur `root` ändern. Die *Gruppe* darf der Eigentümer ändern, aber nur auf eine Gruppe, in der er selbst Mitglied ist. Diese Einschränkung verhindert, dass Benutzer Dateien „verschenken“ und damit Kontingente oder Prüfungen umgehen.

```bash
sudo mkdir -p /srv/projekt
sudo chown anna:projekt /srv/projekt         # Eigentuemer und Gruppe
sudo chmod 2770 /srv/projekt                 # Gruppe darf alles, andere nichts
ls -ld /srv/projekt                          # drwxrws--- 2 anna projekt ...

sudo touch /srv/projekt/bericht.txt
sudo chown ben /srv/projekt/bericht.txt      # nur Eigentuemer aendern
sudo chgrp projekt /srv/projekt/bericht.txt  # nur Gruppe
sudo chown :projekt /srv/projekt/bericht.txt # gleiches wie chgrp
sudo chown -R anna:projekt /srv/projekt      # rekursiv, inklusive Inhalt
ls -l /srv/projekt

# Eigentuemer, Gruppe und Rechte beim Anlegen gleich richtig setzen:
sudo install -d -o anna -g projekt -m 2750 /srv/projekt/archiv
```

Der `chmod`-Aufruf mit `2770` setzt neben den Rechten das SGID-Bit (erklärt in Abschnitt 5.7); die Ausgabe `drwxrws---` zeigt es als `s` anstelle des `x` der Gruppe. Der Befehl `install -d` legt das Verzeichnis in einem Schritt mit richtigen Besitzverhältnissen an. Das ist besonders bei Skripten robust, weil es zwischen Anlegen und Korrigieren keine Zeitspanne mit falschen Rechten gibt. `chown -R` verändert den gesamten Baum; prüfen Sie vorher mit `ls -lR`, wen Sie damit treffen.

### Typische Fehler und Stolperfallen.

Falsch: `sudo chown -R anna /home` (mit dem falschen Pfad) oder ein Leerzeichen zu viel wie `chown -R anna /`. Falsch: bei `-R` *symbolischen Links* zu folgen und fremde Bereiche zu ändern; GNU `chown` behandelt Links standardmäßig sicher (`-P`), mit `-L` oder `-H` folgt es ihnen, was gefährlich sein kann. Richtig: im Zweifel vorher mit `ls -l` und `find -type l` prüfen. Typisch ist ferner, dass nach dem Entpacken eines Archivs als `root` die Dateien der Benutzer-UID des Archivs gehören, die auf dem Zielsystem jemand anderes ist.

### Praxisbezug.

Dienste verlangen eine genaue Zuordnung: Die Webseite unter `/var/www` gehört einem Deployment-Benutzer und der Gruppe `www-data`, Datenbankdateien nur dem Datenbankbenutzer, Zertifikatsschlüssel `root` mit Gruppe für den Dienst. Bei Migrationen (Modul 12) ist das Wiederherstellen der Eigentümer ein eigener Prüfschritt.

## 5.7 Sonderrechte

Neben `rwx` gibt es drei besondere Bits, die in einer vierten Oktalstelle vorangestellt werden: **SUID** (4), **SGID** (2) und das **Sticky Bit** (1).

Das **SUID-Bit** (Set User ID) bei einer ausführbaren Datei bewirkt, dass das Programm mit den Rechten seines *Eigentümers* läuft, nicht mit denen des Aufrufers. Das typische Beispiel ist `/usr/bin/passwd`: Jeder Benutzer darf damit sein Passwort ändern, obwohl er die Datei `/etc/shadow` nicht beschreiben darf. Das Programm gehört `root` und läuft dank SUID mit `root`-Rechten, ändert aber nur das Passwort des Aufrufers. Erkennbar ist SUID an einem `s` an der Stelle des Eigentümer-`x` (`-rwsr-xr-x`).

Das **SGID-Bit** (Set Group ID) wirkt bei Programmen analog mit der Gruppe des Programms. Auf *Verzeichnissen* hat es eine andere, sehr nützliche Wirkung: Neue Dateien und Unterverzeichnisse darin erhalten automatisch die *Gruppe des Verzeichnisses* statt der primären Gruppe des Erstellers. Das ist das Standardmittel für gemeinsame Projektverzeichnisse. Man erkennt es an einem `s` beim Gruppen-`x` (`drwxrws---`).

Das **Sticky Bit** verhindert bei Verzeichnissen, in die viele Benutzer schreiben dürfen, dass jemand fremde Dateien löscht oder umbenennt. Löschen darf dann nur der Eigentümer der Datei, der Eigentümer des Verzeichnisses oder `root`. Es steht als `t` an der letzten Stelle (`drwxrwxrwt`). Das bekannteste Beispiel ist `/tmp`. Ein großes `S` oder `T` bedeutet, dass das jeweilige Bit gesetzt ist, aber das darunterliegende `x` fehlt, was meist unbeabsichtigt ist.

```bash
ls -l /usr/bin/passwd /usr/bin/sudo      # -rwsr-xr-x : SUID
ls -ld /tmp                              # drwxrwxrwt : Sticky Bit

# Gemeinsames Verzeichnis mit SGID
sudo mkdir /srv/gemeinsam
sudo chown root:projekt /srv/gemeinsam
sudo chmod 2770 /srv/gemeinsam
sudo -u anna touch /srv/gemeinsam/von-anna.txt
ls -l /srv/gemeinsam                     # Gruppe: projekt (geerbt!)

# Sticky Bit
sudo mkdir /srv/tausch
sudo chmod 1777 /srv/tausch
sudo -u anna touch /srv/tausch/a.txt
sudo -u ben  rm /srv/tausch/a.txt        # rm: Operation not permitted

# Alle SUID-Programme im Wurzel-Dateisystem finden (Audit)
sudo find / -xdev -perm -4000 -type f 2>/dev/null
sudo find / -xdev -perm -2000 -type f 2>/dev/null   # SGID
```

Im ersten Block sehen Sie das `s` bei `passwd` und `sudo` und das `t` bei `/tmp`. Im zweiten legt `anna`, deren primäre Gruppe nicht `projekt` ist, eine Datei in `/srv/gemeinsam` an; wegen SGID gehört sie trotzdem der Gruppe `projekt` (auf dem Testsystem so beobachtet), was die Zusammenarbeit ohne Nacharbeit ermöglicht. Im dritten Block verhindert das Sticky Bit, dass `ben` die Datei von `anna` löscht, obwohl das Verzeichnis für alle beschreibbar ist; die Meldung lautet „Operation not permitted“. Die `find`-Befehle listen alle Dateien mit gesetztem SUID- beziehungsweise SGID-Bit (`-perm -4000` heißt „Bit 4000 ist gesetzt“); ein solcher Bericht gehört zu jeder Sicherheitsprüfung, da jedes unbekannte SUID-Programm ein möglicher Weg zur Rechteausweitung ist.

### Typische Fehler und Stolperfallen.

Falsch: `chmod u+s` auf Skripte oder beliebige Programme setzen, um sie „mit root-Rechten laufen zu lassen“. Linux ignoriert SUID bei Shell-Skripten aus Sicherheitsgründen, und bei Binärprogrammen mit Fehlern kann es zur vollständigen Übernahme des Systems führen. Falsch ist außerdem, SUID-Programme in Verzeichnissen zu haben, die jeder beschreiben kann; Dateisysteme für `/tmp` oder `/home` werden daher häufig mit der Mountoption `nosuid` eingebunden (Abschnitt 4.5). Ein weiterer Stolperstein: SGID wirkt auf bereits vorhandene Dateien nicht rückwirkend, sie behalten ihre Gruppe, bis man `chgrp -R` anwendet.

### Praxisbezug.

SUID-Programme begegnen Ihnen als Werkzeuge wie `passwd`, `su`, `sudo`, `mount` und `ping` (oder dessen Ersatz durch Capabilities). Bei der Systemhärtung werden unnötige SUID-Bits entfernt und eine Liste erlaubter Programme geführt. Gemeinsame Verzeichnisse für Teams (SGID) und Austauschverzeichnisse (Sticky Bit) gehören zum Handwerkszeug jedes Dateiserver-Administrators.

## 5.8 Privilege Escalation Basics

Im Alltag arbeitet man mit einem normalen Konto, für administrative Aufgaben braucht man vorübergehend mehr Rechte. Diese *Rechteerhöhung* (Privilege Escalation) soll kontrolliert, nachvollziehbar und möglichst eng begrenzt sein. Zwei Werkzeuge stehen dafür zur Verfügung: `su` und `sudo`.

`su` (substitute user) wechselt in das Konto eines anderen Benutzers, standardmäßig `root`. Dazu muss man das *Passwort des Zielkontos* kennen. Mit `su -` (Bindestrich) startet man eine vollständige Login-Shell des Zielbenutzers mit dessen Umgebung, ohne den Bindestrich bleibt die Umgebung großteils erhalten. Damit teilt jeder Administrator ein gemeinsames `root`-Passwort, und man weiß nach der Tat nicht, wer es war. `sudo` (superuser do) wählt einen anderen Weg: Ein berechtigter Benutzer führt *einzelne Befehle* mit den Rechten eines anderen Benutzers (meist `root`) aus und gibt dazu *sein eigenes* Passwort ein. Jede Ausführung wird protokolliert. Wer `sudo` nutzen darf, steht in der Konfiguration `/etc/sudoers` und den Dateien in `/etc/sudoers.d/`; die Datei bearbeitet man ausschließlich mit `visudo`, das die Syntax prüft, bevor es speichert. Auf Debian und Ubuntu genügt die Mitgliedschaft in der Gruppe `sudo`, bei Red Hat in der Gruppe `wheel`.

```bash
sudo apt update                    # einzelner Befehl mit root-Rechten
sudo -l                            # was darf ich per sudo?
sudo -u ben ls /home/ben           # als anderer Benutzer ausfuehren
sudo -i                            # interaktive root-Login-Shell (sparsam!)
su - anna                          # Login-Shell als anna (anna-Passwort noetig)
sudo !!                            # letzten Befehl mit sudo wiederholen

# FALSCH: die Umleitung laeuft in der eigenen Shell, nicht mit root-Rechten
sudo echo "neu" > /etc/test.conf        # Permission denied
# RICHTIG: tee schreibt mit den erhoehten Rechten
echo "neu" | sudo tee /etc/test.conf
echo "mehr" | sudo tee -a /etc/test.conf   # -a: anhaengen
```

`sudo -l` listet die erlaubten Befehle auf, was bei der Fehlersuche hilft. `sudo -u ben` wechselt zu `ben` statt zu `root`. `sudo -i` startet eine Root-Shell, in der man ohne Unterbrechung arbeitet, ein Komfort, den man sparsam nutzen sollte, weil jeder Fehler dort mit voller Macht wirkt. `sudo !!` wiederholt den vorherigen Befehl mit `sudo`. Die beiden Beispiele am Ende zeigen eine klassische Falle: Die Umleitung `>` wird von der *aufrufenden* Shell ausgeführt, die nur Benutzerrechte hat; `sudo` greift erst beim Befehl `echo`. Daher `tee`, das als Programm mit `sudo`-Rechten in die Datei schreibt.

Die Stärke von `sudo` liegt in der feinen Steuerung. Die Regeln der Datei `/etc/sudoers` haben die Form *wer* *wo*=(*als wer*) *was*. Man erlaubt gezielt einzelne Befehle statt alles:

```bash
# /etc/sudoers.d/webteam  (nur mit visudo -f bearbeiten!)
# ben darf genau einen Dienst neu starten
ben ALL=(root) /usr/bin/systemctl restart nginx
# Mitglieder der Gruppe projekt duerfen ein Logfile mit less ansehen
%projekt ALL=(root) /usr/bin/less /var/log/syslog
```

```bash
sudo visudo -f /etc/sudoers.d/webteam   # bearbeiten mit Syntaxpruefung
sudo visudo -cf /etc/sudoers.d/webteam  # nur pruefen: "parsed OK"
sudo -l -U ben                          # Rechte von ben anzeigen
```

In der ersten Regel darf `ben` auf jedem Rechner (`ALL`) als `root` (`(root)`) genau den angegebenen Befehl ausführen. Das Prozentzeichen kennzeichnet eine Gruppe. `visudo -f` bearbeitet die Datei und prüft vor dem Speichern, ob die Syntax stimmt; ein Syntaxfehler in `/etc/sudoers` kann sonst `sudo` lahmlegen. `visudo -cf` prüft nur, ohne zu bearbeiten, und meldet bei Erfolg „parsed OK“. Wichtig: Erlaubt man Programme wie `less` oder Editoren, kann man aus ihnen oft eine Shell starten und die Einschränkung umgehen („Shell Escape“); Regeln sind nur so streng wie die erlaubten Befehle.

> **Ergänzung aus der Nachrecherche**
>
> Stand der Abfrage am 24.10.2026: Ubuntu verwendet ab Version 25.10 laut den offiziellen Release Notes `sudo-rs`, eine in Rust geschriebene Neuimplementierung, als Standard-`sudo`; das klassische `sudo` bleibt unter dem Namen `sudo.ws` installiert. Eine Drittquelle (Fachartikel zu Ubuntu 26.04) nennt Unterschiede: eine andere Passwortaufforderung, Sternchen als Eingaberückmeldung, die Ablage der Zeitstempel unter `/run/sudo-rs/`, nicht unterstützte Sonderfälle in der `sudoers`-Syntax und ein `visudo`, das nur `/etc/sudoers` prüft. Dieselben Konfigurationsdateien werden gelesen. Die Rückumstellung gelingt dort mit `sudo update-alternatives --set sudo /usr/bin/sudo.ws`. Für die Prüfung und die Praxis gilt: Die Grundkonzepte bleiben dieselben; auf neueren Ubuntu-Systemen kann die Anzeige abweichen.

### Typische Fehler und Stolperfallen.

Falsch: dauerhaft als `root` angemeldet bleiben oder `NOPASSWD: ALL` für Benutzer eintragen, weil es bequem ist; dadurch fehlt jede Schutzwirkung. Richtig: möglichst enge Regeln, `sudo` nur für den einzelnen Befehl. Falsch: `sudo` mit einem Befehl, den man nicht versteht, etwa kopierte Skripte aus dem Internet. Falsch ist auch, `/etc/sudoers` mit einem normalen Editor zu bearbeiten. Weiterhin gilt: Wenn die Redirect-Falle nicht beachtet wird, bleibt die Datei unverändert und man sucht die Ursache an der falschen Stelle. Schließlich: `su` ohne Bindestrich übernimmt Teile der Umgebung des Aufrufers, was zu verwirrenden Fehlern führt (zum Beispiel ein falscher `PATH`).

### Praxisbezug.

In Unternehmen hat meist niemand das `root`-Passwort; Administratoren arbeiten mit `sudo`, und die Protokolle (`/var/log/auth.log` oder das Journal) belegen, wer wann was getan hat. Bei Audits ist die Frage „Wer darf `sudo`?“ eine der ersten. Das Prinzip dahinter heißt *Least Privilege*: Jeder erhält nur die Rechte, die er für seine Aufgabe braucht, und nur so lange, wie er sie braucht. Modul 10 vertieft das im Kontext der Systemhärtung.

> **Merke**
>
> `su` braucht das Passwort des Zielkontos, `sudo` das eigene und ist protokolliert und fein steuerbar. `sudoers` nur mit `visudo` bearbeiten. Umleitungen mit `>` laufen nicht mit `sudo`-Rechten, hier hilft `tee`. Prinzip: Least Privilege.

## Übungsaufgaben zu Modul 5

**Aufgabe 1.** Erklären Sie die sieben Felder der Zeile `anna:x:1001:1001:Anna Muster:/home/anna:/bin/bash`.

**Aufgabe 2.** Worin unterscheiden sich primäre und sekundäre Gruppen? Warum ist `usermod -G` ohne `-a` gefährlich?

**Aufgabe 3.** Warum stehen Passwort-Hashes in `/etc/shadow` und nicht in `/etc/passwd`? Wozu dient das Salt?

**Aufgabe 4.** Eine Datei hat `-rwxr-x--x`. Wer darf was? Geben Sie die Rechte auch oktal an.

**Aufgabe 5.** Welche Rechte brauchen Sie an einem Verzeichnis, um darin eine Datei zu *löschen*, und welche, um den Inhalt *aufzulisten*?

**Aufgabe 6.** Praktisch: Legen Sie die Benutzer `anna` und `ben` und die Gruppe `team` an. Fügen Sie beide zur Gruppe hinzu und zeigen Sie das Ergebnis mit `id` an.

**Aufgabe 7.** Praktisch: Erstellen Sie `/srv/team` so, dass nur Mitglieder der Gruppe `team` dort lesen, schreiben und Dateien anlegen dürfen und neue Dateien automatisch die Gruppe `team` erhalten. Beweisen Sie die Wirkung mit `sudo -u anna touch`.

**Aufgabe 8.** Praktisch und anspruchsvoll: Erstellen Sie unter `/srv/team/tausch` ein Verzeichnis, in dem alle Teammitglieder schreiben dürfen, aber niemand die Dateien anderer löschen kann. Legen Sie eine `sudoers`-Regel an, die `ben` erlaubt, ausschließlich `systemctl restart cron` als `root` auszuführen, und prüfen Sie die Syntax ohne Installation.

## Lösungen zu Modul 5

**Lösung 1.** Benutzername `anna`; Passwortplatzhalter `x` (Hash in `/etc/shadow`); UID 1001; GID der primären Gruppe 1001; Kommentarfeld „Anna Muster“; Home-Verzeichnis `/home/anna`; Shell `/bin/bash`.

**Lösung 2.** Die primäre Gruppe steht in `/etc/passwd` und wird für neue Dateien verwendet, sekundäre Gruppen sind zusätzliche Zugehörigkeiten aus `/etc/group`. `usermod -G` ohne `-a` ersetzt die komplette Liste der sekundären Gruppen und entfernt den Benutzer aus allen nicht genannten, etwa aus `sudo`.

**Lösung 3.** `/etc/passwd` ist für alle lesbar; Hashes dort könnten kopiert und offline geknackt werden. `/etc/shadow` ist nur für `root` und die Gruppe `shadow` lesbar. Das Salt ist ein Zufallswert, der gleiche Passwörter zu verschiedenen Hashes macht und vorberechnete Tabellen unbrauchbar macht.

**Lösung 4.** Eigentümer: `rwx` (7), Gruppe: `r-x` (5), andere: nur `x` (1). Oktal: `751`. Der Eigentümer darf alles, die Gruppe lesen und ausführen, alle anderen nur ausführen (bei einem Verzeichnis: betreten, ohne den Inhalt aufzulisten).

**Lösung 5.** Zum Löschen braucht man `w` und `x` am Verzeichnis (am Datei-Recht liegt es nicht, solange das Sticky Bit nicht gesetzt ist). Zum Auflisten braucht man `r` (zum Zugreifen auf einzelne Einträge zusätzlich `x`).

**Lösung 6.** Eine mögliche Lösung:

```bash
sudo useradd -m -s /bin/bash anna
sudo useradd -m -s /bin/bash ben
sudo groupadd team
sudo usermod -aG team anna
sudo usermod -aG team ben
id anna; id ben
```

Die Ausgabe von `id` zeigt `team` unter den `groups`.

**Lösung 7.** Eine mögliche Lösung:

```bash
sudo mkdir /srv/team
sudo chown root:team /srv/team
sudo chmod 2770 /srv/team
sudo -u anna touch /srv/team/test.txt
ls -l /srv/team                  # Gruppe: team
```

`2770` bedeutet SGID (2) plus `rwxrwx---`. Das SGID-Bit vererbt die Gruppe `team`, `others` haben keinen Zugriff.

**Lösung 8.** Eine mögliche Lösung:

```bash
sudo mkdir /srv/team/tausch
sudo chown root:team /srv/team/tausch
sudo chmod 3770 /srv/team/tausch        # 1 = Sticky, 2 = SGID, 770 = rwxrwx---
sudo -u anna touch /srv/team/tausch/a.txt
sudo -u ben rm /srv/team/tausch/a.txt   # Operation not permitted

echo 'ben ALL=(root) /usr/bin/systemctl restart cron' > /tmp/cron-regel
visudo -cf /tmp/cron-regel              # parsed OK
```

`3770` kombiniert Sticky Bit (1) und SGID (2). Die `sudoers`-Regel erlaubt genau einen Befehl; `visudo -cf` prüft eine Datei, ohne sie zu aktivieren. Zum Aktivieren würde sie nach `/etc/sudoers.d/` kopiert (Rechte `440`, Eigentümer `root`).
