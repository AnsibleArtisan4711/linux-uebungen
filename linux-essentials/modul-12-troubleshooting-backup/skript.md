# Modul 12 - Troubleshooting, Backup, Migration und Prüfungsvorbereitung

> **Hinweis zu diesem Kapitel:** Das ist das Kapitel des Skripts „Linux Essentials – Lernmodule“, aus der LaTeX-Quelle in Markdown umgewandelt (Text und Listings unverändert, farbige Boxen als Zitatblöcke mit fettem Titel, Aufgaben und Lösungen als fortlaufend nummerierte Absätze). Laut Skript wurden die Beispiele, soweit es in einer Testumgebung möglich war, auf einem Ubuntu-24.04-System mit Bash ausprobiert; systemabhängige Ausgaben (Datum, Benutzernamen, Kernelversionen) sind Beispielausgaben. Für dieses Repository wurden die Listings **nicht erneut ausgeführt**. Befehle, die Daten löschen oder Systembereiche verändern, sind im Text gekennzeichnet; führen Sie sie nur in einer Übungsumgebung (zum Beispiel einer virtuellen Maschine) aus. Übersicht zum Modul: [README](README.md).

**Geplante Dauer:** 10 Stunden, **Priorität:** 1 (1 = höchste)

Dieses Abschlussmodul führt zusammen, was Sie in den früheren Modulen einzeln gelernt haben. Fehlersuche ist das Handwerk, bei dem alle Kenntnisse zugleich gebraucht werden: Dateisystem, Rechte, Boot, Netzwerk, Protokolle. Backups und Wiederherstellung sind die Versicherung für den Fall, dass die Fehlersuche scheitert. Migration verlangt, ein System vollständig zu verstehen, bevor man es umzieht. Am Ende stehen die Konsolidierung des Stoffs und die gezielte Vorbereitung auf die Zertifikatsprüfung.

## Lerneinheiten dieses Moduls

| **Nr.** | **Lerneinheit**                            | **Dauer (h)** | **Prio** |
|--------:|:-------------------------------------------|--------------:|---------:|
|    12.1 | Troubleshooting-Methodik                   |           1,2 |        1 |
|    12.2 | Boot- und Login-Probleme                   |           1,2 |        1 |
|    12.3 | Dateisystem- und Rechtefehler              |           1,2 |        1 |
|    12.4 | Netzwerkfehler                             |           1,2 |        1 |
|    12.5 | Backup-Grundlagen                          |           1,2 |        1 |
|    12.6 | Migration Basics                           |           1,2 |        1 |
|    12.7 | BCDR-Grundlagen                            |           1,2 |        1 |
|    12.8 | Prüfungsvorbereitung                       |           1,2 |        1 |
|         | **Summe der Lerneinheiten**                |       **9,6** |          |
|         | **Dauer laut Blatt „Lehrplan in Modulen“** |      **10,0** |          |

**Hinweis zur Stundensumme:** Die acht Lerneinheiten ergeben im Detailblatt zusammen 9,6 Stunden, das Modulblatt nennt 10 Stunden. Die Differenz von 0,4 Stunden entsteht durch Rundung im Lehrplan; sie lässt sich für eine Abschlussübung oder Probeprüfung nutzen.

Vieles in diesem Modul sind Notfallverfahren. Üben Sie sie ausschließlich in einer virtuellen Maschine mit Snapshot. Befehle, die Daten überschreiben oder Systemdateien verändern, sind ausdrücklich gekennzeichnet.

## 12.1 Troubleshooting-Methodik

Fehlersuche ist kein Raten, sondern ein strukturiertes Vorgehen. Wer planlos Befehle ausprobiert, verändert das System, ohne zu wissen, was gewirkt hat, und verbaut sich die Rückkehr zum Ausgangszustand. Bewährt hat sich ein Kreislauf aus fünf Schritten. Erstens das **Symptom** genau beschreiben: Was geschieht, was wird erwartet, seit wann, wie oft, bei wem? „Die Webseite geht nicht“ ist kein Symptom; „Aufruf von `/shop` liefert seit 10:15 Uhr Fehler 502, `/` funktioniert“ ist eines. Zweitens eine **Hypothese** aufstellen: Was könnte die Ursache sein, und was folgt daraus? Drittens **testen**: eine kleine, möglichst lesende Prüfung, die die Hypothese bestätigt oder widerlegt. Viertens die **Maßnahme** umsetzen, und zwar immer nur *eine Änderung auf einmal*. Fünftens **prüfen und dokumentieren**: Ist das Symptom weg, was war die Ursache, was wurde geändert?

Einige Leitfragen helfen immer. *Was hat sich zuletzt geändert?* Updates, Konfigurationsänderungen, neue Software, ein Neustart, ein Ablaufdatum eines Zertifikats. *Ist das Problem reproduzierbar?* Ein Fehler, der sich auslösen lässt, lässt sich auch eingrenzen. *Wie weit reicht es?* Betrifft es einen Benutzer, einen Rechner, ein Netz? Dieses Eingrenzen halbiert den Suchraum, ähnlich wie bei der binären Suche. *Funktioniert die Basis?* Bevor man exotische Ursachen sucht, prüft man die Klassiker: voller Datenträger, falsche Uhrzeit, ausgefallene Namensauflösung, abgelaufenes Passwort, ein gestoppter Dienst, fehlende Rechte.

Das wichtigste Werkzeug sind *Protokolle*. Systemmeldungen stehen im Journal (`journalctl`) und in den Dateien unter `/var/log`; Kernelmeldungen in `dmesg`. Man beginnt mit den jüngsten Fehlern und arbeitet sich zeitlich rückwärts zum ersten Auftreten vor, denn der *erste* Fehler ist meist die Ursache, die späteren sind Folgen. Dazu kommen Dienstzustand (`systemctl status`), Ressourcen (`df`, `free`, `uptime`) und Netzwerk (`ip`, `ss`).

Das folgende Skript bündelt die „Erste-Hilfe“-Abfragen, die man bei fast jedem Problem als Erstes benötigt. Es ist rein lesend, enthält Schutz gegen fehlende Werkzeuge und lässt sich auf jedem Server einsetzen.

```bash
#!/bin/bash
# erste-hilfe.sh - lesende Standardabfragen bei Stoerungen
abschnitt() { printf '\n===== %s =====\n' "$1"; }

abschnitt "System"
uptime
echo "Kernel: $(uname -r)"

abschnitt "Speicherplatz und Inodes"
df -h -x tmpfs -x devtmpfs 2>/dev/null
df -i / 2>/dev/null | tail -n 1

abschnitt "Arbeitsspeicher"
free -h

abschnitt "Fehlgeschlagene Dienste"
if command -v systemctl >/dev/null 2>&1; then
    systemctl --failed --no-pager 2>/dev/null | head -n 15
else
    echo "systemctl nicht vorhanden"
fi

abschnitt "Letzte Fehler im Journal (30 Minuten)"
if command -v journalctl >/dev/null 2>&1; then
    journalctl -p err --since "30 min ago" --no-pager 2>/dev/null | tail -n 15
fi

abschnitt "Kernelmeldungen (Fehler/Warnungen)"
dmesg --level=err,warn 2>/dev/null | tail -n 10

abschnitt "Uhrzeit"
date
```

Die kleine Funktion `abschnitt` gibt eine Überschrift aus und macht das Ergebnis lesbar. `uptime` zeigt Laufzeit und Last, `df -h` mit den Optionen `-x tmpfs -x devtmpfs` blendet virtuelle Dateisysteme aus und zeigt die Belegung, `df -i` die Inodes (Abschnitt 4.6). `systemctl --failed` listet Dienste im Fehlerzustand, `journalctl -p err --since` die Fehlermeldungen der letzten halben Stunde, `dmesg --level` Kernelwarnungen (benötigt je nach System Administratorrechte). Alle Abschnitte tolerieren fehlende Werkzeuge, damit das Skript auch in minimalen Umgebungen läuft. Das Ergebnis gibt oft schon die Richtung vor: ein Dateisystem mit 100 % Belegung, ein gestoppter Dienst oder Meldungen über Hardwarefehler.

### Typische Fehler und Stolperfallen.

Falsch: mehrere Änderungen gleichzeitig vorzunehmen („ich habe Dienst neu gestartet, Konfiguration geändert und das Paket aktualisiert“). Erfolgt Besserung, weiß niemand, welche Maßnahme geholfen hat, bei Verschlechterung ist die Rückkehr unklar. Richtig: eine Änderung, ein Test. Falsch: Fehlermeldungen nur zu überfliegen; der exakte Wortlaut ist der beste Suchbegriff. Falsch: vor Änderungen keine Sicherung der Konfiguration anzulegen (Abschnitt 10.7). Und: Verdächtigungen („Das war bestimmt das Update“) ohne Belege führen auf falsche Fährten.

### Praxisbezug.

In Support- und Betriebsteams ist ein Ticket mit Symptom, Zeitpunkt, bereits geprüften Dingen und relevanten Logauszügen die halbe Lösung. Nach größeren Störungen wertet man den Vorfall in einer *Nachbetrachtung* (Postmortem) aus, ohne Schuldzuweisungen, mit dem Ziel, dass derselbe Fehler nicht noch einmal auftritt.

> **Merke**
>
> Symptom beschreiben, Hypothese bilden, gezielt testen, eine Änderung auf einmal, Ergebnis dokumentieren. Zuerst die Basis prüfen (Platz, Zeit, DNS, Rechte, Dienste), im Protokoll den ersten Fehler suchen, jede Änderung rückgängig machen können.

## 12.2 Boot- und Login-Probleme

Bootprobleme lassen sich der Reihenfolge der Startkette zuordnen, die Abschnitt 2.3 vorgestellt hat: Firmware, Bootloader, Kernel mit initramfs, Init-System. Je früher die Kette abbricht, desto grundlegender ist das Problem. Erscheint gar nichts oder die Meldung „no bootable device“, liegt es an Firmware oder Datenträger. Erscheint kein Menü, aber eine GRUB-Eingabeaufforderung, fehlt oder beschädigt ist die Bootloader-Konfiguration. Meldet der Kernel „unable to mount root fs“ oder landet man in einer Shell des initramfs, findet er das Wurzeldateisystem nicht (falsche Kernelparameter, fehlender Treiber, defekte Platte, geänderte UUID). Bleibt der Start in systemd hängen oder landet im „emergency mode“, scheitert meist das Einbinden eines Dateisystems aus `/etc/fstab` oder ein wichtiger Dienst.

Die *Rettungsmittel* folgen derselben Ordnung. Im GRUB-Menü wählt man unter „Advanced options“ einen *älteren Kernel*, wenn ein Update nicht startet. Mit der Taste `e` lassen sich die Startparameter einmalig bearbeiten, etwa durch Anhängen von `systemd.unit=rescue.target` oder `systemd.unit=emergency.target` an die Kernelzeile; die Handbuchseite `bootup(7)` nennt diese beiden Ziele ausdrücklich als Rückfallebenen. Das *Rescue-Ziel* startet eine Minimalumgebung mit eingebundenen Dateisystemen, das *Emergency-Ziel* noch weniger, nur mit der Wurzel, oft schreibgeschützt. In beiden Fällen verlangt das System meist das Root-Passwort. Reicht das nicht, bootet man von einem *Live-System* (Abschnitt 2.1), bindet das beschädigte System ein, wechselt mit `chroot` hinein und repariert.

```bash
# NOTFALL-VERFAHREN (nur in einer Uebungs-VM ausprobieren!)
# Von einem Live-System gebootet; Zielsystem liegt auf /dev/sda2, ESP auf /dev/sda1
lsblk -f                                   # Datentraeger und Dateisysteme erkennen
sudo mount /dev/sda2 /mnt                  # Wurzeldateisystem einbinden
sudo mount /dev/sda1 /mnt/boot/efi         # EFI-Partition (bei UEFI)
for d in dev proc sys run; do sudo mount --bind /$d /mnt/$d; done
sudo chroot /mnt                           # in das System hineinwechseln

# --- jetzt im reparierten System ---
update-grub                                # Debian/Ubuntu: Konfiguration neu erzeugen
grub-install /dev/sda                      # Bootloader neu schreiben (BIOS)
# RHEL: grub2-mkconfig -o /boot/grub2/grub.cfg
exit
for d in run sys proc dev; do sudo umount /mnt/$d; done
sudo umount -R /mnt
```

Der erste Befehl identifiziert die Partitionen. Dann wird das Zielsystem unter `/mnt` eingebunden. Die Schleife mit `mount --bind` macht die virtuellen Verzeichnisse des Live-Systems (`/dev`, `/proc`, `/sys`, `/run`) im Ziel verfügbar, ohne die `chroot` nicht funktionieren würde. Nach `chroot /mnt` arbeitet die Shell so, als wäre das Zielsystem gestartet; dort kann man mit den üblichen Mitteln den Bootloader neu erzeugen, Pakete reparieren, Passwörter setzen oder die `/etc/fstab` korrigieren. Zum Schluss verlässt man die `chroot`-Umgebung und hängt alles wieder aus. Dateisystemfehler prüft `fsck`, und zwar *nur auf nicht eingebundenen Dateisystemen*, zum Beispiel `sudo fsck -f /dev/sda2` aus dem Live-System.

*Login-Probleme* haben eine eigene Fehlerliste. Das Passwort ist falsch oder der Benutzer schreibt falsch (Tastaturbelegung! Abschnitt 2.7). Das Konto ist gesperrt (`passwd -S benutzer` zeigt `L`) oder abgelaufen (`chage -l benutzer`), nach mehreren Fehlversuchen kann `pam_faillock` es zeitweise sperren (`faillock --user benutzer` zeigt den Zähler, `--reset` setzt ihn zurück). Die Shell ist ungültig oder `nologin` (`getent passwd benutzer`). Das Home-Verzeichnis fehlt oder hat falsche Rechte. Das Dateisystem ist voll, sodass Sitzungsdateien nicht angelegt werden können. Die Datei `/etc/nologin` existiert und erlaubt nur `root` die Anmeldung. Bei SSH liegt es oft an der Konfiguration (`AllowUsers`), an falschen Rechten auf `~/.ssh` oder an der Firewall; das Protokoll des Servers (`journalctl -u ssh`) nennt meist den Grund.

```bash
# Login-Diagnose fuer einen Benutzer (Administratorrechte noetig)
benutzer=anna
getent passwd "$benutzer"              # existiert das Konto, welche Shell, welches Home?
sudo passwd -S "$benutzer"             # L = gesperrt, P = Passwort gesetzt
sudo chage -l "$benutzer"              # Ablauf von Passwort und Konto
sudo faillock --user "$benutzer"       # Fehlversuche (falls pam_faillock aktiv)
ls -ld "$(getent passwd "$benutzer" | cut -d: -f6)"    # Home vorhanden, Rechte?
grep -c "$(getent passwd "$benutzer" | cut -d: -f7)" /etc/shells   # Shell erlaubt?
ls -l /etc/nologin 2>/dev/null         # globale Anmeldesperre?
df -h /home /tmp /var | tail -n +2     # Platz fuer Sitzungsdaten?
sudo journalctl -u ssh --since "1 hour ago" | grep -i "$benutzer" | tail   # SSH-Meldungen
```

Die Befehle fragen der Reihe nach alle genannten Ursachen ab. `getent passwd` zeigt Home und Shell, `passwd -S` und `chage -l` den Kontenzustand, `faillock` den Zähler der Fehlversuche, `ls -ld` das Home-Verzeichnis. Die `grep`-Zeile zählt, ob die Shell des Benutzers in `/etc/shells` steht (Ergebnis 0 bedeutet: nicht erlaubt). `df` zeigt, ob wichtige Dateisysteme voll sind, und das Journal enthält die Gründe für abgelehnte SSH-Anmeldungen. Bei einem vergessenen *Root-Passwort* lässt sich der Zugang mit physischem oder Konsolenzugriff über das Rescue-Verfahren oder eine `chroot`-Umgebung wiederherstellen, was zugleich zeigt, warum der physische Zugriff auf Server und die Absicherung von Bootloader und Firmware (Passwort, Festplattenverschlüsselung) ein Sicherheitsthema ist.

### Typische Fehler und Stolperfallen.

Falsch: `fsck` auf einem eingebundenen Dateisystem auszuführen; das kann es zerstören. Richtig: erst aushängen oder vom Live-System prüfen. Falsch: eine Änderung an `/etc/fstab` ohne `mount -a`-Test; ein Tippfehler verhindert den nächsten Start (Abschnitt 2.2; die Option `nofail` hilft bei nicht kritischen Laufwerken). Falsch: beim Reparieren die virtuellen Dateisysteme nicht einzubinden, sodass `update-grub` fehlschlägt. Und: Nach einer Reparatur nicht testen, ob der Neustart tatsächlich klappt.

### Praxisbezug.

Zum Betrieb gehört die Vorsorge: ein getestetes Rettungsmedium, Konsolenzugang (Hypervisor, ILO/iDRAC, Cloud-Seriell-Konsole), Snapshots vor Updates und eine dokumentierte Reihenfolge der Schritte. Die meisten Bootprobleme nach Updates löst der Wechsel auf den vorherigen Kernel in wenigen Minuten, wenn man ihn kennt.

## 12.3 Dateisystem- und Rechtefehler

Drei Fehlermeldungen tauchen im Alltag besonders häufig auf: „Permission denied“, „No space left on device“ und „Read-only file system“. Sie klingen ähnlich, haben aber völlig unterschiedliche Ursachen, und eine geordnete Diagnose führt jeweils schnell zum Ziel. Die nötigen Bausteine kennen Sie aus Modul 4 und Modul 5; hier werden sie zu Verfahren zusammengesetzt.

**Permission denied** (Zugriff verweigert) meldet der Kernel, wenn die Rechtekontrolle scheitert. Die Diagnose folgt der Frage: *Wer* greift auf *was* zu? Man ermittelt den ausführenden Benutzer (`id`; bei Diensten der Dienstbenutzer), die Rechte der Zieldatei (`ls -l`), die Rechte *aller* Verzeichnisse im Pfad (`namei -l`, jedes braucht `x`) und besondere Umstände: Dateiattribute wie *immutable* (`lsattr`), Mountoptionen wie `ro` oder `noexec`, Access Control Lists (`getfacl`) oder Sicherheitsmodule wie SELinux und AppArmor, die zusätzliche Regeln durchsetzen. Der Zusatz *Operation not permitted* weist eher auf Attribute, Sticky Bit oder fehlende Privilegien hin.

**No space left on device** bedeutet nicht zwingend, dass die Platte voll ist. Mögliche Ursachen: Der Speicherplatz ist aufgebraucht (`df -h`), die *Inodes* sind aufgebraucht (`df -i`), eine gelöschte, aber noch geöffnete Datei hält Platz (`lsof +L1`), oder ein Kontingent (Quota) ist erreicht. Dann sucht man mit `du` die Verbraucher (Abschnitt 4.6) und räumt auf; bei Logs mit `truncate -s 0` statt `rm`, wenn ein Dienst sie offen hält.

**Read-only file system** entsteht, wenn das Dateisystem schreibgeschützt eingebunden ist, entweder gewollt (Option `ro`) oder weil der Kernel es nach Fehlern auf der Platte zur Sicherheit auf Nur-Lesen umgestellt hat. Letzteres ist ein ernstes Warnzeichen: In `dmesg` stehen dann Ein-/Ausgabefehler oder Dateisystemfehler. Man prüft die Mountoptionen (`findmnt`), sichert zuerst die Daten, repariert danach vom ausgehängten Zustand aus mit `fsck` und stellt nur bei harmlosen Ursachen mit `mount -o remount,rw /` wieder auf Schreiben um.

Das folgende Skript automatisiert die Erstdiagnose für einen übergebenen Pfad und kombiniert die genannten Prüfungen. Es verändert nichts.

```bash
#!/bin/bash
# fs-diagnose.sh - Erstdiagnose fuer Zugriffsprobleme auf einen Pfad
pfad="${1:?Pfad angeben}"
echo "== Wer bin ich? =="
id
echo
echo "== Rechte entlang des Pfads =="
namei -l "$pfad" 2>&1
echo
echo "== Dateiattribute (immutable?) =="
lsattr -d "$pfad" 2>&1 | head -n 3
echo
echo "== Dateisystem und Mountoptionen =="
findmnt -T "$pfad" -o TARGET,SOURCE,FSTYPE,OPTIONS 2>&1
echo
echo "== Platz und Inodes =="
df -h "$pfad" 2>&1 | tail -n 1
df -i "$pfad" 2>&1 | tail -n 1
echo
echo "== Probe: Schreiben moeglich? =="
ziel="$pfad"; [ -f "$pfad" ] && ziel=$(dirname "$pfad")
if touch "$ziel/.schreibtest.$$" 2>/dev/null; then
    echo "Schreiben in $ziel: OK"; rm -f "$ziel/.schreibtest.$$"
else
    echo "Schreiben in $ziel: FEHLGESCHLAGEN"
fi
```

`id` zeigt den Kontext, `namei -l` die Rechte jedes Pfadbestandteils, `lsattr -d` die Attribute (ein `i` bedeutet unveränderlich). `findmnt -T` nennt das Dateisystem, in dem der Pfad liegt, mit seinen Mountoptionen (achten Sie auf `ro` und `noexec`). `df` zeigt Platz und Inodes. Die Schreibprobe legt eine kurzlebige Testdatei an; die Prozessnummer `$$` im Namen verhindert Kollisionen, und `rm -f` räumt auf. Nutzen Sie das Skript, indem Sie es als der betroffene Benutzer ausführen, beispielsweise mit `sudo -u www-data ./fs-diagnose.sh /var/www/upload`, denn nur dann zeigt die Probe das Verhalten des Dienstes.

Zwei weitere Fehlerbilder treten ebenfalls regelmäßig auf. „*No such file or directory*“ bei einem Skript, das eindeutig existiert, deutet auf eine *falsche Shebang-Zeile* oder Windows-Zeilenenden (CRLF) hin: Das Betriebssystem sucht dann einen Interpreter namens `bash^M`. `file skript.sh` zeigt „with CRLF line terminators“, `sed -i 's/\r$//' skript.sh` beseitigt das Problem. „*Text file busy*“ erscheint, wenn man ein laufendes Programm überschreiben will. „*Too many open files*“ weist auf Grenzen für geöffnete Dateien hin (`ulimit -n`).

### Typische Fehler und Stolperfallen.

Falsch: bei Permission denied sofort `chmod 777` oder `chmod -R` zu setzen. Das beseitigt das Symptom, schafft aber eine Sicherheitslücke und verschleiert die Ursache (meist falscher Eigentümer, fehlende Gruppe oder ein fehlendes `x` an einem Verzeichnis). Falsch: bei „No space left“ blind Dateien zu löschen, ohne zu prüfen, ob Inodes oder gelöschte, geöffnete Dateien die Ursache sind. Falsch: `fsck -y` auf einem Dateisystem mit Hardwarefehlern ohne vorherige Sicherung; die Reparatur kann Daten verwerfen. Und: den Fehler nur als `root` zu testen; `root` umgeht Rechteprüfungen und zeigt das Problem nicht.

### Praxisbezug.

Nach Deployments sind falsche Eigentümer und Rechte die häufigste Störungsursache (Webserver kann Dateien nicht lesen, Dienst kann nicht schreiben). Monitoring warnt vor vollen Dateisystemen, bevor sie zum Problem werden; die Meldung „Read-only file system“ auf einem Datenbankserver wird dagegen sofort als Notfall behandelt.

## 12.4 Netzwerkfehler

Wenn *nichts mehr geht*, wird oft zuerst „das Netzwerk“ verdächtigt. Netzwerkfehler lassen sich aber in wenigen Schritten systematisch eingrenzen, wenn man sie von unten nach oben prüft. Das Schichtenmodell und die einzelnen Werkzeuge (`ip`, `ping`, `ss`, `dig`, `curl`) erklärt Abschnitt 9.8 ausführlich; hier steht die Kombination zu einem Ablauf und das Zusammenspiel mit Firewall und Namensauflösung im Vordergrund.

Die Logik des Ablaufs: Zuerst die *lokale Schnittstelle*: Ist die Netzwerkkarte aktiv, hat sie eine Adresse? Dann das *Gateway*: Ist der Router im eigenen Netz erreichbar? Dann ein *externer Rechner per IP-Adresse*: Funktioniert das Routing ins Internet? Dann die *Namensauflösung*: Wird ein Name in eine Adresse übersetzt? Zuletzt der *Dienst*: Antwortet der Zielport, und blockiert keine Firewall? Die Ergebnisse grenzen die Ursache präzise ein. Funktioniert `ping 8.8.8.8`, aber `ping example.com` nicht, liegt das Problem bei DNS und nicht beim Routing. Funktioniert das Gateway nicht, liegt es lokal (Kabel, WLAN, VLAN, Adresse). Funktioniert die Adresse, aber der Dienstport nicht, deutet das auf einen gestoppten Dienst oder eine Firewall (lokal oder davor) hin.

```bash
#!/bin/bash
# netz-diagnose.sh - Schritt-fuer-Schritt-Eingrenzung (lesend)
ziel="${1:-example.com}"
port="${2:-443}"
pruefe() { # Beschreibung, Befehl...
    local text="$1"; shift
    if "$@" >/dev/null 2>&1; then echo "[ OK ] $text"; return 0
    else echo "[FAIL] $text"; return 1; fi
}

echo "--- 1. Schnittstelle und Adresse ---"
ip -br address | grep -v '^lo'
echo "--- 2. Gateway ---"
gw=$(ip route | awk '/^default/ {print $3; exit}')
echo "Gateway: ${gw:-keines}"
[ -n "$gw" ] && pruefe "Gateway $gw erreichbar" ping -c 2 -W 2 "$gw"
echo "--- 3. Routing ins Internet (per IP) ---"
pruefe "Internet-IP 1.1.1.1 erreichbar" ping -c 2 -W 2 1.1.1.1
echo "--- 4. Namensaufloesung ---"
echo "DNS-Server: $(awk '/^nameserver/ {printf "%s ", $2}' /etc/resolv.conf)"
pruefe "Name $ziel aufloesbar" getent hosts "$ziel"
echo "--- 5. Dienstport ---"
pruefe "TCP $ziel:$port erreichbar" timeout 5 bash -c "exec 3<>/dev/tcp/$ziel/$port"
echo "--- 6. Lokale Firewall (Hinweis) ---"
command -v ufw >/dev/null && sudo ufw status | head -n 3
command -v firewall-cmd >/dev/null && sudo firewall-cmd --state
```

Die Hilfsfunktion `pruefe` führt einen Befehl still aus und meldet `[ OK ]` oder `[FAIL]` anhand des Exit Codes (Abschnitt 3.7). Schritt 1 zeigt die Adressen der Schnittstellen ohne Loopback. Schritt 2 liest mit `awk` das Standardgateway aus der Routingtabelle (die Zeile, die mit `default` beginnt) und prüft es per `ping`. Schritt 3 prüft die Erreichbarkeit einer festen Internetadresse, unabhängig von DNS. Schritt 4 listet die eingetragenen DNS-Server und löst den Namen mit `getent hosts` auf, was dieselbe Auflösung nutzt wie normale Programme (Abschnitt 9.4). Schritt 5 testet den Dienstport mit einem Trick der Bash: `/dev/tcp/host/port` ist ein eingebauter Pseudo-Pfad, der eine TCP-Verbindung aufbaut, `timeout 5` begrenzt die Wartezeit. Schritt 6 erinnert daran, die lokale Firewall zu prüfen. Auf dem Testsystem für dieses Skript war nur der lokale Teil auswertbar, da die Testumgebung keine freie Internetverbindung hat; die Logik lässt sich aber in einer eigenen VM jederzeit nachvollziehen.

Typische Fehlerbilder und ihre Zuordnung: *„Network is unreachable“* deutet auf fehlendes Gateway oder fehlende Route. *„Temporary failure in name resolution“* oder *„Name or service not known“* deutet auf DNS. *„Connection refused“* bedeutet: Der Rechner ist erreichbar, aber auf dem Port lauscht niemand (Dienst gestoppt oder falscher Port). *„Connection timed out“* bedeutet: Es kommt keine Antwort, meist verwirft eine Firewall die Pakete. *„No route to host“* deutet auf Probleme im lokalen Netz oder eine Firewall mit Reject-Antwort. *Zertifikatsfehler* bei HTTPS bedeuten Verbindung vorhanden, aber Vertrauensproblem, häufig durch falsche Uhrzeit oder abgelaufene Zertifikate. Der Unterschied zwischen „refused“ und „timed out“ ist einer der nützlichsten Hinweise überhaupt.

### Typische Fehler und Stolperfallen.

Falsch: die Diagnose mit dem Dienst zu beginnen („Der Webserver spinnt“), statt unten bei der Verbindung. Falsch: Tests nur mit Namen durchzuführen; dann bleibt unklar, ob DNS oder Routing fehlt. Richtig: erst per IP, dann per Name. Falsch: `ping` als alleinigen Beweis zu nehmen: Viele Systeme filtern ICMP, ein ausbleibender Ping beweist nicht, dass der Port blockiert ist; ein Test des eigentlichen Ports ist aussagekräftiger. Ein weiterer Stolperstein: Eine falsche Uhrzeit verursacht Zertifikatsfehler; die Zeitsynchronisierung (Abschnitt 2.7) gehört zu den Prüfungen.

### Praxisbezug.

Bei Störungen im Rechenzentrum entscheidet diese Reihenfolge, ob das Netzwerkteam, das DNS-Team oder das Anwendungsteam gerufen wird. Wer Befund (`[ OK ]` oder `[FAIL]` je Stufe) im Ticket beilegt, beschleunigt die Bearbeitung erheblich.

## 12.5 Backup-Grundlagen

Ein Backup ist nur dann ein Backup, wenn man die Daten *nachweislich wiederherstellen* kann. Dieser Satz gehört an den Anfang jeder Sicherungsplanung. Viele Organisationen entdecken erst im Ernstfall, dass die Sicherungen unvollständig, beschädigt oder nicht lesbar waren. Deshalb gehört zu jedem Backup-Verfahren ein regelmäßiger *Restore-Test*.

Man unterscheidet drei Arten der Sicherung. Eine **Vollsicherung** kopiert alle Daten; sie ist einfach und schnell wiederherzustellen, braucht aber viel Platz und Zeit. Eine **inkrementelle Sicherung** kopiert nur, was sich seit der *letzten Sicherung* (voll oder inkrementell) geändert hat; sie spart Platz und Zeit, aber für die Wiederherstellung benötigt man die letzte Vollsicherung und *alle* folgenden Inkremente in der richtigen Reihenfolge. Eine **differenzielle Sicherung** kopiert, was sich seit der letzten *Vollsicherung* geändert hat; sie wächst über die Zeit, aber zur Wiederherstellung genügen die Vollsicherung und die letzte Differenz. Dazu kommt die gängige Faustregel *3-2-1*: mindestens **drei** Kopien der Daten, auf **zwei** verschiedenen Medien, davon **eine** an einem anderen Ort (Offsite, Cloud, Tresor). Ergänzend gilt: Eine Kopie sollte vor Änderung oder Löschung geschützt (unveränderlich oder offline) sein, denn Schadsoftware verschlüsselt erreichbare Backups mit.

Unter Linux genügen für einfache Fälle `tar` und `rsync`. `tar` (Abschnitt 4.7) kann mit `--listed-incremental` inkrementell sichern; eine Statusdatei (`.snar`) merkt sich den Stand. `rsync` kopiert nur Änderungen und kann mit `--link-dest` platzsparende *Schnappschuss-Verzeichnisse* erzeugen, bei denen unveränderte Dateien als Hardlinks (Abschnitt 4.4) auf den vorigen Stand verweisen. So sieht jede Sicherung wie ein Vollbackup aus, braucht aber nur Platz für Änderungen.

```bash
mkdir -p daten/unter && echo eins > daten/a.txt && echo zwei > daten/unter/b.txt

# --- tar: Vollsicherung und Inkrement mit Statusdatei ---
tar --listed-incremental=snap.snar -czf voll.tar.gz daten    # Stand 0 = voll
echo neu > daten/c.txt; echo eins-geaendert > daten/a.txt    # Aenderungen
tar --listed-incremental=snap.snar -czf inc1.tar.gz daten    # nur Aenderungen
tar -tzf inc1.tar.gz                                         # zeigt nur geaenderte Dateien

# --- Wiederherstellen: erst voll, dann Inkremente der Reihe nach ---
mkdir restore
tar -xzf voll.tar.gz -C restore
tar --listed-incremental=/dev/null -xzf inc1.tar.gz -C restore
cat restore/daten/a.txt                                      # eins-geaendert
ls restore/daten
```

Die Statusdatei `snap.snar` wird beim ersten Lauf angelegt (damit ist es eine Vollsicherung) und beim zweiten Lauf ausgewertet. Der Inhalt von `inc1.tar.gz` umfasst nur die geänderte `a.txt` und die neue `c.txt` samt Verzeichniseinträgen; die unveränderte `b.txt` fehlt (auf dem Testsystem so beobachtet). Beim Wiederherstellen entpackt man zuerst die Vollsicherung und danach jedes Inkrement der Reihe nach; `--listed-incremental=/dev/null` weist `tar` an, die Inkrementlogik beim Entpacken zu beachten, ohne eine Statusdatei zu führen. Das Ergebnis enthält die geänderte `a.txt` und die neue `c.txt`.

Mit `rsync` entstehen tagesweise Schnappschüsse:

```bash
mkdir -p backup
rsync -a daten/ backup/2026-10-23/                          # erster Stand (voll)
echo neu2 > daten/d.txt                                     # neue Datei
rsync -a --link-dest=../2026-10-23 daten/ backup/2026-10-24/   # naechster Stand
ls -li backup/2026-10-23/unter/b.txt backup/2026-10-24/unter/b.txt   # gleiche Inode!
du -sh backup backup/2026-10-24                             # Gesamt kleiner als Summe
rsync -a --delete daten/ ziel/                              # Spiegel (loescht Ueberfluessiges!)
rsync -rnic daten/ restore/daten/                           # Vergleich ohne Aenderung (-n)
```

`rsync -a` kopiert rekursiv und erhält Rechte, Zeiten und Eigentümer; der Schrägstrich nach `daten/` bedeutet „den *Inhalt* des Verzeichnisses“. `--link-dest` verweist auf den vorherigen Stand, relativ zum Zielverzeichnis; unveränderte Dateien werden dort nicht neu kopiert, sondern per Hardlink übernommen. Die Ausgabe von `ls -li` zeigt dieselbe Inode-Nummer in beiden Ständen, und `du` zeigt, dass der zweite Stand nur wenig zusätzlichen Platz belegt. `--delete` macht das Ziel zum exakten Spiegel und löscht daher Dateien dort, die in der Quelle fehlen; falsche Richtung oder Pfade können Daten vernichten, deshalb zuerst mit `-n` (Trockenlauf, dry run) prüfen. Mit `-c` vergleicht `rsync` Prüfsummen statt Zeitstempeln, `-i` zeigt, was sich unterscheidet. Für den Transfer zu einem anderen Rechner genügt `rsync -a -e ssh quelle/ benutzer@host:ziel/`.

Backups automatisiert man mit *Cron* (Abschnitt 8.8), prüft sie mit Prüfsummen (Abschnitt 2.1), verschlüsselt sie bei Bedarf (Abschnitt 10.8) und *rotiert* sie, indem man alte Stände nach einer Aufbewahrungsfrist löscht, zum Beispiel `find backup -maxdepth 1 -type d -mtime +30 -exec rm -r {} +` (vorher mit `-print` prüfen).

### Typische Fehler und Stolperfallen.

Falsch: ein Backup, das nie testweise zurückgespielt wurde. Falsch: Sicherungen auf derselben Platte oder demselben Server wie die Originaldaten; ein Plattenausfall oder Angriff vernichtet beides. Falsch: `rsync -a --delete` mit vertauschter Quelle und Ziel; es spiegelt dann die leere oder alte Seite über die aktuelle. Falsch: Datenbanken durch bloßes Kopieren der Dateien zu sichern, während sie laufen; man braucht konsistente Dumps oder Schnappschüsse. Falsch: das Skript meldet Erfolg, obwohl `tar` oder `rsync` einen Fehlercode lieferte; der Exit Code muss ausgewertet werden.

### Praxisbezug.

Eine Backup-Richtlinie legt fest, was gesichert wird, wie oft, wie lange aufbewahrt und wo. Sie nennt Verantwortliche, definiert Restore-Tests (zum Beispiel quartalsweise) und dokumentiert die Ergebnisse. In Cloud-Umgebungen ergänzen Schnappschüsse der Datenträger die Dateisicherung.

## 12.6 Migration Basics

Eine *Migration* verlegt Daten, Dienste oder ein ganzes System auf neue Hardware, eine neue Distributionsversion oder in die Cloud. Das Risiko ist hoch, weil man dabei Annahmen trifft, die das alte System stillschweigend erfüllt hat: bestimmte Benutzerkennungen, installierte Pakete, Konfigurationen, geplante Aufgaben, Zertifikate, offene Ports. Erfolgreiche Migration beginnt deshalb mit einer **Bestandsaufnahme**: Was läuft auf dem alten System, und was davon wird wirklich gebraucht?

Zu erfassen sind: *Daten* (Pfade, Größen, Eigentümer, laufende Schreibzugriffe), *Benutzer und Gruppen* (UIDs und GIDs müssen auf dem Ziel übereinstimmen, sonst gehören Dateien plötzlich anderen Personen), *Pakete* (manuell installierte, Quellen, Versionen), *Konfigurationen* (`/etc`, Dienstkonfiguration), *Dienste und geplante Aufgaben* (Systemd-Dienste, Cron-Jobs), *Netzwerk* (Adressen, Namen, Firewallregeln, Zertifikate) und *Abhängigkeiten* (andere Systeme, die darauf zugreifen). Danach folgen ein Plan (Reihenfolge, Zeitfenster, Verantwortliche), ein *Test* auf dem Zielsystem, ein *Rollback-Plan* (Wie kehre ich zum alten Zustand zurück?) und die *Umschaltung* (Cutover). Das alte System bleibt bis zum erfolgreichen Abschluss unverändert bestehen.

Das folgende Skript erstellt einen Bestandsbericht auf einem Debian- oder Ubuntu-System. Es liest nur und schreibt in ein Verzeichnis, das Sie auf das Zielsystem mitnehmen.

```bash
#!/bin/bash
# inventar.sh - Bestandsaufnahme fuer eine Migration (lesend)
set -u
ziel="inventar-$(hostname)-$(date +%F)"
mkdir -p "$ziel"

# System
cp /etc/os-release "$ziel/os-release.txt"
uname -a                         > "$ziel/kernel.txt"
hostnamectl 2>/dev/null          > "$ziel/hostnamectl.txt"

# Benutzer und Gruppen (nur normale Benutzer, UID >= 1000)
getent passwd | awk -F: '$3>=1000 && $3<65534' > "$ziel/benutzer.txt"
getent group  | awk -F: '$3>=1000 && $3<65534' > "$ziel/gruppen.txt"

# Pakete: manuell installierte Pakete und Paketquellen
if command -v apt-mark >/dev/null 2>&1; then
    apt-mark showmanual | sort       > "$ziel/pakete-manuell.txt"
    cp -a /etc/apt/sources.list* /etc/apt/sources.list.d "$ziel/" 2>/dev/null
fi

# Dienste und geplante Aufgaben
systemctl list-unit-files --state=enabled --no-pager 2>/dev/null > "$ziel/dienste-aktiviert.txt"
crontab -l  > "$ziel/crontab-$(whoami).txt" 2>/dev/null
ls -l /etc/cron.d /etc/cron.daily 2>/dev/null > "$ziel/cron-system.txt"

# Netzwerk und Speicher
ip -br address  > "$ziel/netzwerk.txt" 2>/dev/null
ss -tulpn       > "$ziel/lauschende-dienste.txt" 2>/dev/null
lsblk -f        > "$ziel/datentraeger.txt"
df -h           > "$ziel/dateisysteme.txt"

# Konfiguration sichern (ohne Geheimnisse weiterzugeben: Archiv schuetzen!)
sudo tar -czf "$ziel/etc.tar.gz" /etc 2>/dev/null
chmod 600 "$ziel/etc.tar.gz"
echo "Bestandsaufnahme in: $ziel"
```

Der Bericht deckt die genannten Bereiche ab. `getent passwd | awk` wählt gewöhnliche Benutzer aus, deren UIDs auf dem Zielsystem ebenfalls vergeben werden müssen. `apt-mark showmanual` listet die Pakete, die jemand bewusst installiert hat, im Gegensatz zu den automatisch mitinstallierten Abhängigkeiten; auf dem Zielsystem lässt sich die Liste mit `xargs -a pakete-manuell.txt sudo apt install` abarbeiten. Bei Red-Hat-Systemen liefert `dnf history userinstalled` Entsprechendes. Mit `systemctl list-unit-files --state=enabled` sieht man, welche Dienste beim Start aktiviert sind. Das Archiv von `/etc` enthält oft Geheimnisse, deshalb setzt das Skript die Rechte `600`; es gehört nicht auf ein offenes Laufwerk.

Zum Übertragen der Daten eignet sich `rsync` über SSH, wobei auf Rechte, Eigentümer und Zusatzattribute zu achten ist:

```bash
# Trockenlauf zuerst (-n), dann echte Uebertragung
rsync -aHAXn --numeric-ids --info=stats2 /srv/daten/ ziel-server:/srv/daten/
rsync -aHAX  --numeric-ids --info=progress2 /srv/daten/ ziel-server:/srv/daten/

# Nach der Uebertragung vergleichen (Pruefsummen, ohne Aenderung)
rsync -aHAXnc --numeric-ids /srv/daten/ ziel-server:/srv/daten/ | head
```

Die Optionen bedeuten: `-a` Archivmodus, `-H` Hardlinks erhalten, `-A` ACLs, `-X` erweiterte Attribute, `--numeric-ids` verwendet numerische UIDs und GIDs statt Namen (wichtig, wenn die Kontenzuordnung auf Quelle und Ziel nicht übereinstimmt), `-n` simuliert nur. Der letzte Aufruf vergleicht mit Prüfsummen (`-c`) und gibt Unterschiede aus; ist die Ausgabe leer, ist der Stand identisch. Bei laufenden Diensten überträgt man zuerst den Hauptbestand im Betrieb, stoppt den Dienst zum Umschaltzeitpunkt und gleicht nur noch die Änderungen ab, um die Ausfallzeit klein zu halten. Zur Umschaltung gehört, die *TTL* (Gültigkeitsdauer) von DNS-Einträgen rechtzeitig vorher zu senken, damit Clients schnell auf die neue Adresse wechseln.

### Typische Fehler und Stolperfallen.

Falsch: eine Migration ohne vorherige Bestandsaufnahme, wodurch vergessene Cronjobs, Zertifikate und Abhängigkeiten später „plötzlich fehlen“. Falsch: UIDs nicht abzugleichen; auf dem Ziel gehören die kopierten Dateien dann einem anderen Konto oder keinem. Falsch: das alte System sofort nach der Umschaltung abzuschalten und damit den Rollback unmöglich zu machen. Falsch: Konfigurationsdateien von einer Distributionsversion unkritisch auf eine neuere zu kopieren, deren Optionen sich geändert haben. Und: Zeitzone, Locale und Hostname-Abhängigkeiten (Abschnitt 2.7) vergessen.

### Praxisbezug.

Bei Distributionswechseln (zum Beispiel von einem auslaufenden Release auf ein neueres) erstellt man das Zielsystem häufig neu und überführt Daten und Konfiguration kontrolliert, statt ein *In-Place-Upgrade* zu wagen. Für Cloud-Migrationen ist die Bestandsaufnahme die Grundlage jeder Aufwandsschätzung. Ein bewährtes Muster: Zielsystem aufbauen, testen, Daten spiegeln, Cutover in einem festgelegten Fenster, nach erfolgreichem Betrieb das alte System archivieren.

## 12.7 BCDR-Grundlagen

*BCDR* steht für *Business Continuity and Disaster Recovery*. *Business Continuity* (Betriebskontinuität) beschreibt, wie ein Unternehmen seine wichtigen Geschäftsprozesse bei Störungen aufrechterhält. *Disaster Recovery* (Notfallwiederherstellung) beschreibt den technischen Teil: Wie stellt man ausgefallene Systeme und Daten nach einem Zwischenfall wieder her? Backups (Abschnitt 12.5) sind dafür notwendig, aber nicht hinreichend, denn auch die Frage, wie schnell das Ganze wieder läuft, und was in der Zwischenzeit geschieht, braucht Planung.

Zwei Kennzahlen stehen im Mittelpunkt. Das **RPO** (Recovery Point Objective) gibt an, *wie viel Datenverlust* man verkraften kann, ausgedrückt als Zeitspanne: Ein RPO von 4 Stunden heißt, dass im schlimmsten Fall die Arbeit der letzten 4 Stunden verloren gehen darf; die Sicherungen müssen also mindestens alle 4 Stunden erfolgen. Das **RTO** (Recovery Time Objective) gibt an, *wie lange der Ausfall höchstens dauern darf*, bis der Dienst wieder läuft. Ein RTO von 2 Stunden verlangt, dass Wiederherstellung und Umschaltung in dieser Zeit gelingen. Beide Werte legt nicht die IT allein, sondern die Fachabteilung anhand der Geschäftsauswirkung fest; man ermittelt sie in einer *Business-Impact-Analyse*: Was kostet eine Stunde Ausfall, welcher Datenverlust ist tolerierbar? Je strenger die Ziele, desto aufwendiger und teurer die Technik: tägliche Sicherung, stündliche Sicherung, Replikation in Echtzeit, ein zweiter Standort mit sofortiger Übernahme.

Für den Wiederanlauf unterscheidet man *Cold*, *Warm* und *Hot Standby*. Bei Cold Standby wird Ersatz erst im Ernstfall aufgebaut (günstig, langsam). Bei Warm Standby steht ein vorbereitetes System bereit, das Daten in Abständen erhält. Bei Hot Standby läuft ein zweites System parallel und kann sofort übernehmen (teuer, schnell). Für kleine Systeme genügt oft ein guter Mix: Backup auf externem Speicher, ein dokumentierter Aufbau (idealerweise automatisiert) und geübte Wiederherstellung.

Das Herzstück ist ein *Wiederanlaufplan* (Runbook): eine Schritt-für-Schritt-Anleitung, die auch jemand abarbeiten kann, der das System nicht kennt. Er nennt Kontakte, Reihenfolge, benötigte Zugänge und Prüfpunkte und wird regelmäßig *geübt*; ungetestete Pläne scheitern im Ernstfall. Zwei einfache Skripte machen RPO und RTO messbar: eines prüft das Alter der letzten Sicherung gegen das RPO, das andere misst die Zeit einer Testwiederherstellung gegen das RTO.

```bash
#!/bin/bash
# rpo-pruefen.sh - ist die neueste Sicherung juenger als das RPO?
# Aufruf: ./rpo-pruefen.sh /pfad/zu/backups 240     (RPO in Minuten)
verz="${1:?Backup-Verzeichnis angeben}"
rpo_min="${2:?RPO in Minuten angeben}"

neueste=$(find "$verz" -type f -printf '%T@ %p\n' 2>/dev/null | sort -rn | head -n 1)
if [ -z "$neueste" ]; then
    echo "KEINE Sicherung gefunden in $verz" >&2; exit 2
fi
zeit=${neueste%% *}; datei=${neueste#* }
alter_min=$(( ( $(date +%s) - ${zeit%.*} ) / 60 ))
echo "Neueste Sicherung: $datei (Alter: $alter_min Minuten, RPO: $rpo_min)"
if [ "$alter_min" -le "$rpo_min" ]; then
    echo "OK: RPO eingehalten"; exit 0
else
    echo "WARNUNG: RPO ueberschritten"; exit 1
fi
```

`find -printf '%T@ %p\n'` gibt für jede Datei die Änderungszeit als Sekundenzahl und den Pfad aus; `sort -rn` ordnet absteigend, `head -n 1` nimmt die neueste. Die Parameterersetzungen `${neueste%% *}` und `${neueste#* }` trennen Zeit und Pfad am ersten Leerzeichen. Das Alter in Minuten ergibt sich aus der Differenz zur aktuellen Zeit. Exit Code 0 heißt „in Ordnung“, 1 „Warnung“, 2 „keine Sicherung“; dadurch lässt sich das Skript in Monitoring oder Cron einbinden (Abschnitt 3.7).

```bash
#!/bin/bash
# rto-messen.sh - misst die Dauer einer Testwiederherstellung
# Aufruf: ./rto-messen.sh voll.tar.gz 7200     (RTO in Sekunden)
archiv="${1:?Archiv angeben}"
rto_s="${2:?RTO in Sekunden angeben}"
ziel=$(mktemp -d)
start=$(date +%s)
tar -xzf "$archiv" -C "$ziel" || { echo "Wiederherstellung FEHLGESCHLAGEN" >&2; rm -rf "$ziel"; exit 1; }
dauer=$(( $(date +%s) - start ))
echo "Wiederherstellung dauerte $dauer s (RTO: $rto_s s)"
rm -rf "$ziel"
[ "$dauer" -le "$rto_s" ] && echo "OK" || { echo "WARNUNG: RTO gefaehrdet"; exit 1; }
```

Das zweite Skript entpackt ein Archiv in ein temporäres Verzeichnis (`mktemp -d`), misst die Dauer mit `date +%s` und vergleicht sie mit dem RTO. Es misst nur den technischen Entpackvorgang; in der Realität kommen Beschaffung der Hardware, Neuinstallation, Netzwerkanbindung und Tests hinzu, was der Plan berücksichtigen muss.

### Typische Fehler und Stolperfallen.

Falsch: RPO und RTO „nach Gefühl“ festzulegen oder zu verwechseln: RPO betrifft den Datenverlust, RTO die Ausfallzeit. Falsch: einen Wiederanlaufplan anzulegen und nie zu üben. Falsch: nur Daten zu sichern, aber nicht die Konfiguration, die Zugangsdaten und die Beschreibung, wie das System aufgebaut wurde; ohne sie dauert der Wiederaufbau Tage. Und: das Backup und der Wiederanlaufplan liegen auf dem ausgefallenen System selbst.

### Praxisbezug.

Gesetzliche und vertragliche Vorgaben verlangen häufig nachweisbare Notfallkonzepte; die DSGVO fordert die Fähigkeit, die Verfügbarkeit personenbezogener Daten nach einem Zwischenfall rasch wiederherzustellen (Abschnitt 10.7, keine Rechtsberatung). Cloud-Anbieter bieten Replikation über Regionen an, die RPO und RTO senken, aber Geld kosten.

> **Merke**
>
> RPO = tolerierbarer Datenverlust (Zeit seit der letzten Sicherung), RTO = tolerierbare Ausfallzeit. Backup allein genügt nicht: Wiederanlaufplan schreiben, Restore üben, Zielwerte messen.

## 12.8 Prüfungsvorbereitung

Dieser Abschnitt ordnet den Stoff den Prüfungszielen zu, damit Sie Lücken erkennen. Eine Vorbereitung beginnt mit der Frage: *Welche Prüfung genau?* Beim Linux Professional Institute ist Linux Essentials die Einstiegsprüfung.

> **Ergänzung aus der Nachrecherche**
>
> Stand der Abfrage am 24.10.2026: Laut LPI ist **Version 2.0 (Code 010-200)** die aktuelle Fassung der Linux-Essentials-Ziele; die Prüfung besteht aus 40 Fragen in 60 Minuten. Die Ziele umfassen fünf Themen mit insgesamt 40 Gewichtungspunkten: **011** Betriebssystem und Open-Source-Software (Gewicht 7), **012** Grundlagen der Kommandozeile (9), **013** Datenverarbeitung (9), **014** Grundlagen der Systemadministration (8), **015** Sicherheit und Dateisystemberechtigungen (7). Die Gewichtung nennt, wie viele Fragen ungefähr zu jedem Thema zu erwarten sind. Die Zuordnung in der folgenden Tabelle stammt von den Autoren dieses Skripts und ist eine Orientierung, kein amtliches Dokument. Maßgeblich sind immer die aktuellen Zielbeschreibungen und die Hinweise des Prüfungsanbieters.

| **LPI-Thema (V2.0)**                   | **Wichtige Inhalte**                                                                                                                            | **Modul / Abschnitt**                      |
|:---------------------------------------|:------------------------------------------------------------------------------------------------------------------------------------------------|:-------------------------------------------|
| 011 Betriebssystem und Open Source (7) | Distributionen, Kernel und Userspace, Lizenzen, Linux-Einsatz, Virtualisierung und Container, Konfigurationsmanagement, Umgang mit Zugangsdaten | 1.1 bis 1.8, 10.8, 11.8                    |
| 012 Kommandozeile (9)                  | Befehlsaufbau, Variablen, Quoting, Handbuchseiten, Pfade, versteckte Dateien, Suche nach Namen, Dateiverwaltung, Globbing                       | 2.5, 2.8, 3.1 bis 3.8, 4.1 bis 4.3, 4.8    |
| 013 Datenverarbeitung (9)              | Archive und Kompression, Pipes, Umleitungen, reguläre Ausdrücke, Shell-Skripte                                                                  | 4.7, 6.1 bis 6.8, 11.1 bis 11.7            |
| 014 Systemadministration (8)           | Installation und Provisionierung, Hardware und Gerätedateien, Prozesse, Dienste, Logs und Journal, Netzwerkkonfiguration                        | 2.1 bis 2.7, 4.2, 8.1 bis 8.7, 9.1 bis 9.5 |
| 015 Sicherheit und Rechte (7)          | Root und Standardbenutzer, sudo, SSH und Schlüssel, Benutzer und Gruppen, Rechte und Eigentümer, temporäre Dateien, symbolische Links           | 4.4, 5.1 bis 5.8, 9.7, 10.1 bis 10.4       |

**Ehrliche Lückenanalyse:** Die Prüfungsziele der Version 2.0 nennen unter anderem *Hauptanwendungen von Open-Source-Software* (Desktop-, Web- und Serveranwendungen, Programmiersprachen), das Bewusstsein für *Android* und seine Beziehung zu Linux, den Vergleich von *Windows, macOS und Linux* sowie Konzepte der *Konfigurationsmanagement-Werkzeuge*. Der Lehrplan dieses Kurses deckt diese Punkte nur am Rande ab (Abschnitt 1.1 erwähnt Android, 1.6 Cloud, 11.8 den Ausblick auf Konfigurationsmanagement). Wer die Prüfung ablegen will, sollte diese Themen anhand der offiziellen Zielbeschreibung gezielt nacharbeiten. Ebenso gehört die gezielte Suche nach Dateien mit `find` und `locate` zum Prüfungsstoff (siehe Abschnitte 4.6 und 4.8).

Die Vorbereitung gelingt am besten mit einer *Selbsteinschätzung*. Gehen Sie die Ziele durch und bewerten Sie jedes mit drei Stufen: kann ich erklären *und* vorführen (grün), kann ich erklären (gelb), unsicher (rot). Die roten und gelben Punkte bearbeiten Sie gezielt mit Handbuchseiten und Übung in der VM. Bei 40 Fragen in 60 Minuten bleiben rechnerisch 90 Sekunden pro Frage: Lesen Sie die Frage vollständig, schließen Sie offensichtlich falsche Antworten aus, markieren Sie unsichere Fragen und kehren Sie am Ende dahin zurück. Achten Sie auf Details wie Groß- und Kleinschreibung, Optionen und die Unterscheidung ähnlicher Befehle.

Als Wiederholungshilfe dient die folgende Befehlsübersicht. Sie sollten zu jedem Eintrag erklären können, *was* er tut und *eine* typische Option nennen.

| **Aufgabe**          | **Befehle**                                                                            |
|:---------------------|:---------------------------------------------------------------------------------------|
| Orientierung         | `pwd`, `cd`, `ls -la`, `tree`, `find`, `which`, `type`            |
| Dateien verwalten    | `touch`, `mkdir -p`, `cp -a`, `mv`, `rm -r`, `ln -s`                       |
| Inhalt ansehen       | `cat`, `less`, `head`, `tail -f`, `wc`, `file`                       |
| Text verarbeiten     | `grep`, `sort`, `uniq`, `cut`, `tr`, `sed`, `awk`, `diff` |
| Archive              | `tar -czf`, `tar -xzf`, `gzip`, `zip`, `unzip`                                  |
| Rechte               | `ls -l`, `chmod`, `chown`, `chgrp`, `umask`, `id`, `sudo`, `su` |
| Benutzer und Gruppen | `useradd`, `usermod`, `userdel`, `groupadd`, `passwd`, `groups`                       |
| Prozesse und Dienste | `ps`, `top`, `kill`, `jobs`, `systemctl`, `journalctl`                       |
| Netzwerk             | `ip`, `ping`, `ss`, `dig`, `curl`, `ssh`, `scp`            |
| System               | `uname`, `hostnamectl`, `df`, `du`, `free`, `lsblk`, `mount`            |
| Hilfe                | `man`, `--help`, `apropos`, `info`                                             |

Zum Abschluss ein praktischer Selbsttest. Er prüft, ob Sie typische Praxisaufgaben ohne Nachschlagen lösen: Sie legen eine Übungsumgebung an und bearbeiten Aufgaben, deren Ergebnis das Skript selbst kontrolliert.

```bash
#!/bin/bash
# selbsttest.sh - legt Uebungsdaten an und kontrolliert Ihre Loesungen
mkdir -p pruefung && cd pruefung || exit 1
printf 'anna;Wien;34\nben;Graz;27\nclara;Wien;41\ndora;Linz;19\n' > personen.csv
mkdir -p ablage

echo "Aufgaben (loesen Sie diese in einem zweiten Terminal im Ordner 'pruefung'):"
echo " 1. Zeigen Sie nur die Zeilen mit 'Wien' an."
echo " 2. Zaehlen Sie, wie viele Personen in der Datei stehen."
echo " 3. Sortieren Sie nach Alter (3. Spalte) absteigend, Ausgabe in ablage/sortiert.txt."
echo " 4. Setzen Sie die Rechte von ablage/sortiert.txt so, dass nur Sie lesen und schreiben."
echo " 5. Erstellen Sie ablage.tar.gz aus dem Ordner ablage."
read -r -p "Enter druecken, wenn Sie fertig sind: " _

ok=0; gesamt=3
if [ -f ablage/sortiert.txt ] && [ "$(head -n 1 ablage/sortiert.txt | cut -d';' -f1)" = "clara" ]; then
    echo "[ OK ] Aufgabe 3"; ok=$((ok+1)); else echo "[FAIL] Aufgabe 3"; fi
if [ "$(stat -c '%a' ablage/sortiert.txt 2>/dev/null)" = "600" ]; then
    echo "[ OK ] Aufgabe 4"; ok=$((ok+1)); else echo "[FAIL] Aufgabe 4"; fi
if tar -tzf ablage.tar.gz 2>/dev/null | grep -q 'ablage/sortiert.txt'; then
    echo "[ OK ] Aufgabe 5"; ok=$((ok+1)); else echo "[FAIL] Aufgabe 5"; fi
echo "Ergebnis: $ok von $gesamt automatisch pruefbaren Aufgaben"
```

Das Skript legt eine CSV-Datei mit vier Personen an (mit `printf` und `\n` als Zeilentrennern) und nennt fünf Aufgaben. Die Aufgaben 1 und 2 sind reine Anzeigeübungen (`grep Wien personen.csv` und `wc -l personen.csv`) und werden nicht automatisch geprüft. Die Aufgaben 3 bis 5 prüft das Skript: Das erste Feld der ersten Zeile von `sortiert.txt` muss `clara` sein (die Älteste), die Rechte müssen genau `600` lauten (`stat -c '%a'`), und das Archiv muss die Datei enthalten. Als Musterlösung dient Aufgabe 3: `sort -t';' -k3 -nr personen.csv > ablage/sortiert.txt`; dabei setzt `-t';'` das Trennzeichen, `-k3` wählt die dritte Spalte, `-n` sortiert numerisch und `-r` absteigend. Aufgabe 4 löst `chmod 600 ablage/sortiert.txt`, Aufgabe 5 `tar -czf ablage.tar.gz ablage`.

### Typische Fehler und Stolperfallen.

Falsch: nur Antworten auswendig lernen. Prüfungsfragen sind oft praxisnah („Welcher Befehl zeigt …?“ oder „Was ist die Ausgabe von …?“), und nur wer die Befehle angewandt hat, erkennt sofort, was passiert. Falsch: Optionen zu verwechseln, etwa `tar -x` (entpacken) und `tar -c` (erstellen), `chmod 644` und `chmod 755`, `>` (überschreiben) und `>>` (anhängen). Falsch: zu lange bei einer Frage hängen zu bleiben. Und: die Prüfungsversion zu ignorieren und Material für eine veraltete Version zu lernen.

### Praxisbezug.

Die Prüfung ist ein Einstieg: Wer die Kommandozeile sicher beherrscht, Rechte versteht und Systeme systematisch untersucht, hat die Basis für weiterführende Zertifizierungen und für den Berufsalltag. Der beste Weg, das Gelernte zu festigen, ist ein eigenes kleines Projekt, etwa ein Server in einer VM mit Benutzern, Dienst, Firewall, Backup und dokumentierter Wiederherstellung.

## Übungsaufgaben zu Modul 12

**Aufgabe 1.** Beschreiben Sie die fünf Schritte einer strukturierten Fehlersuche an einem Beispiel („Webseite liefert Fehler 502“).

**Aufgabe 2.** Ordnen Sie den Meldungen die wahrscheinliche Stufe der Bootkette zu: (a) „no bootable device“, (b) GRUB-Eingabeaufforderung, (c) „unable to mount root fs“, (d) „emergency mode“ wegen eines Fehlers in `/etc/fstab`.

**Aufgabe 3.** Welche vier Ursachen kann „No space left on device“ haben, obwohl `df -h` Platz anzeigt oder die Zahlen nicht zu `du` passen? Wie prüfen Sie jede?

**Aufgabe 4.** Erklären Sie den Unterschied zwischen „Connection refused“ und „Connection timed out“ und was Sie jeweils als Nächstes prüfen.

**Aufgabe 5.** Erklären Sie die Begriffe Voll-, inkrementelle und differenzielle Sicherung sowie die 3-2-1-Regel.

**Aufgabe 6.** Praktisch: Erstellen Sie mit `tar` eine Vollsicherung und ein Inkrement eines Testverzeichnisses, ändern Sie dazwischen Dateien, und stellen Sie den Stand in einem neuen Verzeichnis wieder her. Weisen Sie die Korrektheit mit `diff -r` nach.

**Aufgabe 7.** Praktisch: Legen Sie mit `rsync --link-dest` zwei Schnappschüsse an und zeigen Sie anhand der Inode-Nummern, welche Dateien geteilt werden.

**Aufgabe 8.** Praktisch und anspruchsvoll: Ein Dienst hat ein RPO von 60 Minuten und ein RTO von 30 Minuten. Schreiben Sie ein Skript, das ein Backup-Verzeichnis auf Alter prüft (RPO), eine Testwiederherstellung des neuesten Archivs durchführt, deren Dauer misst (RTO) und mit passendem Exit Code sowie einer klaren Meldung endet.

## Lösungen zu Modul 12

**Lösung 1.** Symptom: „`/shop` liefert seit 10:15 Uhr 502, `/` funktioniert.“ Hypothese: Der Anwendungsserver hinter dem Proxy ist gestoppt oder abgestürzt. Test: `systemctl status app` und `journalctl -u app --since "10:00"`. Maßnahme: Ursache beheben (zum Beispiel Platte voll) und den Dienst neu starten, eine Änderung auf einmal. Prüfen und dokumentieren: Seite erneut aufrufen, Ursache, Maßnahme und Zeitpunkt im Ticket festhalten.

**Lösung 2.** (a) Firmware oder Datenträger. (b) Bootloader-Konfiguration fehlt oder ist beschädigt. (c) Kernel oder initramfs findet das Wurzeldateisystem nicht. (d) Init-System (systemd) scheitert beim Einbinden eines Dateisystems.

**Lösung 3.** Platz aufgebraucht (`df -h`), Inodes aufgebraucht (`df -i`), gelöschte aber geöffnete Datei (`lsof +L1`), Quota erreicht (`quota` beziehungsweise Quota-Werkzeuge). Mit `du` findet man die Verbraucher.

**Lösung 4.** „Refused“: Der Zielrechner antwortet aktiv, aber auf dem Port lauscht kein Dienst; prüfen Sie Dienststatus, Port und `ss -tulpn`. „Timed out“: Es kommt keine Antwort, meist verwirft eine Firewall die Pakete oder die Route fehlt; prüfen Sie Firewallregeln lokal und davor sowie Routing.

**Lösung 5.** Voll: alle Daten; inkrementell: nur Änderungen seit der letzten Sicherung (zur Wiederherstellung alle Inkremente nötig); differenziell: Änderungen seit der letzten Vollsicherung (Vollsicherung plus letzte Differenz genügen). 3-2-1: drei Kopien, zwei Medien, eine Kopie an anderem Ort.

**Lösung 6.** Eine mögliche Lösung:

```bash
mkdir -p test/unter && echo a > test/a.txt && echo b > test/unter/b.txt
tar --listed-incremental=s.snar -czf voll.tar.gz test
echo neu > test/c.txt; echo a2 > test/a.txt
tar --listed-incremental=s.snar -czf inc1.tar.gz test
mkdir wieder
tar -xzf voll.tar.gz -C wieder
tar --listed-incremental=/dev/null -xzf inc1.tar.gz -C wieder
diff -r test wieder/test && echo "identisch"
```

Die Reihenfolge ist entscheidend: erst Vollsicherung, dann Inkrement. `diff -r` liefert bei Gleichheit keine Ausgabe und Exit Code 0.

**Lösung 7.** Eine mögliche Lösung:

```bash
mkdir -p daten backup && echo x > daten/a.txt && echo y > daten/b.txt
rsync -a daten/ backup/tag1/
echo z > daten/c.txt
rsync -a --link-dest=../tag1 daten/ backup/tag2/
ls -li backup/tag1/a.txt backup/tag2/a.txt backup/tag1/b.txt backup/tag2/b.txt
ls backup/tag1 backup/tag2
```

Die unveränderten Dateien `a.txt` und `b.txt` haben in beiden Ständen dieselbe Inode-Nummer (geteilte Daten), die neue `c.txt` existiert nur in `tag2`.

**Lösung 8.** Eine mögliche Lösung:

```bash
#!/bin/bash
# bcdr-pruefung.sh - RPO (60 min) und RTO (30 min = 1800 s) pruefen
set -u
verz="${1:?Backup-Verzeichnis}"
rpo_min=60; rto_s=1800
neueste=$(find "$verz" -name '*.tar.gz' -type f -printf '%T@ %p\n' | sort -rn | head -n 1)
[ -n "$neueste" ] || { echo "FEHLER: kein Archiv gefunden" >&2; exit 2; }
zeit=${neueste%% *}; archiv=${neueste#* }
alter=$(( ( $(date +%s) - ${zeit%.*} ) / 60 ))
status=0
if [ "$alter" -gt "$rpo_min" ]; then
    echo "WARNUNG: Archiv ist $alter min alt (RPO $rpo_min min)"; status=1
else
    echo "OK: Archiv ist $alter min alt"
fi
ziel=$(mktemp -d); start=$(date +%s)
if tar -xzf "$archiv" -C "$ziel"; then
    dauer=$(( $(date +%s) - start ))
    echo "Testwiederherstellung: $dauer s (RTO $rto_s s)"
    [ "$dauer" -le "$rto_s" ] || { echo "WARNUNG: RTO gefaehrdet"; status=1; }
else
    echo "FEHLER: Testwiederherstellung fehlgeschlagen" >&2; status=2
fi
rm -rf "$ziel"
exit "$status"
```

Das Skript sucht das neueste Archiv, berechnet sein Alter, entpackt es testweise in ein temporäres Verzeichnis, misst die Dauer und liefert 0 (alles in Ordnung), 1 (Zielwert gefährdet) oder 2 (Fehler). Der gemessene Wert deckt nur den technischen Entpackvorgang ab; Beschaffung, Aufbau und Tests sind zusätzlich einzuplanen.
