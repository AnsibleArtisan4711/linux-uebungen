# Modul 04 - Dateisysteme, Dateien und Verzeichnisse

> **Hinweis zu diesem Kapitel:** Das ist das Kapitel des Skripts „Linux Essentials – Lernmodule“, aus der LaTeX-Quelle in Markdown umgewandelt (Text und Listings unverändert, farbige Boxen als Zitatblöcke mit fettem Titel, Aufgaben und Lösungen als fortlaufend nummerierte Absätze). Laut Skript wurden die Beispiele, soweit es in einer Testumgebung möglich war, auf einem Ubuntu-24.04-System mit Bash ausprobiert; systemabhängige Ausgaben (Datum, Benutzernamen, Kernelversionen) sind Beispielausgaben. Für dieses Repository wurden die Listings **nicht erneut ausgeführt**. Befehle, die Daten löschen oder Systembereiche verändern, sind im Text gekennzeichnet; führen Sie sie nur in einer Übungsumgebung (zum Beispiel einer virtuellen Maschine) aus. Übersicht zum Modul: [README](README.md).

**Geplante Dauer:** 8 Stunden, **Priorität:** 1 (1 = höchste)

Unter Linux ist alles eine Datei, oder zumindest wird fast alles über das Dateisystem erreichbar gemacht: Dokumente, Programme, Konfigurationen, Geräte und sogar Informationen des Kernels. Wer sich im Dateisystem sicher bewegt, versteht ein Linux-System. Dieses Modul zeigt, wie der Verzeichnisbaum aufgebaut ist, welche Arten von Dateien es gibt, wie man Dateien sicher verwaltet, wie Links und eingebundene Datenträger funktionieren, wie man Speicherplatz untersucht und wie man Daten archiviert. Zum Schluss widmen wir uns den Fallstricken bei Dateinamen und Pfaden.

## Lerneinheiten dieses Moduls

| **Nr.** | **Lerneinheit**                            | **Dauer (h)** | **Prio** |
|--------:|:-------------------------------------------|--------------:|---------:|
|     4.1 | Filesystem Hierarchy Standard              |             1 |        1 |
|     4.2 | Dateitypen                                 |             1 |        1 |
|     4.3 | Dateien und Ordner verwalten               |             1 |        1 |
|     4.4 | Links erstellen                            |             1 |        1 |
|     4.5 | Mounts verstehen                           |             1 |        1 |
|     4.6 | Speicherplatz analysieren                  |             1 |        1 |
|     4.7 | Archivierung Grundlagen                    |             1 |        1 |
|     4.8 | Dateinamen und Pfade                       |             1 |        1 |
|         | **Summe der Lerneinheiten**                |         **8** |          |
|         | **Dauer laut Blatt „Lehrplan in Modulen“** |         **8** |          |

Die Stundensumme stimmt mit dem Modulblatt überein. Die Beispiele in diesem Modul sind gefahrlos, wenn Sie sie in einem leeren Übungsverzeichnis in Ihrem Home-Verzeichnis ausführen (`mkdir ~/modul4 && cd ~/modul4`). Befehle, die Systembereiche verändern, sind ausdrücklich gekennzeichnet.

## 4.1 Filesystem Hierarchy Standard

Linux kennt keine Laufwerksbuchstaben. Alles hängt in *einem* Verzeichnisbaum, der an der Wurzel `/` beginnt. Wie dieser Baum gegliedert ist, beschreibt der *Filesystem Hierarchy Standard (FHS)*, den die Linux Foundation pflegt. Er legt fest, welche Art von Dateien wohin gehört, damit Administratoren und Programme auf jeder konformen Distribution dieselbe Ordnung vorfinden. Die Version 3.0 des Standards trägt das Datum 19. März 2015.

Die wichtigsten Verzeichnisse und ihr Zweck, jeweils nach dem Standardtext zusammengefasst: `/bin` enthält essenzielle Programme, die auch gebraucht werden, wenn sonst nichts eingebunden ist (etwa im Einzelbenutzerbetrieb). `/etc` enthält Konfigurationsdateien; darin dürfen keine ausführbaren Programme liegen. `/home` ist der Platz für die Benutzerverzeichnisse und ist laut Standard rechnerspezifisch. `/var` enthält veränderliche Daten wie Warteschlangen, Protokolle (`/var/log`) und Zwischenspeicher. `/tmp` ist für temporäre Dateien; Programme dürfen sich nicht darauf verlassen, dass dort Dateien zwischen Programmläufen erhalten bleiben. `/usr` enthält gemeinsam nutzbare, schreibgeschützte Programmdaten, den größten Teil der installierten Software. `/run` enthält Systeminformationen seit dem letzten Start und wird beim Booten geleert. `/srv` enthält Daten, die das System für Dienste bereitstellt (zum Beispiel Webseiten). `/opt` ist für zusätzliche Anwendungssoftware gedacht. `/mnt` dient dem Administrator zum vorübergehenden Einbinden, `/media` enthält Mountpunkte für Wechselmedien. Dazu kommen `/boot` (Kernel und Bootloader-Dateien), `/dev` (Gerätedateien), `/lib` (Bibliotheken), `/root` (Home-Verzeichnis des Administrators) und `/sbin` (Systemprogramme). Die virtuellen Dateisysteme `/proc` und `/sys` sind Linux-spezifisch und geben Kernel-Informationen preis.

> **Ergänzung aus der Nachrecherche**
>
> Stand der Abfrage am 24.10.2026: Die Dokumentation zum */usr-Merge* (systemd-Projekt) beschreibt, dass die klassischen Verzeichnisse `/bin`, `/sbin`, `/lib` und `/lib64` in die entsprechenden Verzeichnisse unter `/usr` verlegt und durch symbolische Links ersetzt werden. Als Gründe nennt sie unter anderem Kompatibilität von Skripten mit festen Pfaden, einfachere Paketierung und die Möglichkeit, `/usr` als Ganzes schreibgeschützt zu betreiben. Fedora hat das in Version 17 umgesetzt. Auf dem Testsystem für dieses Skript (Ubuntu 24.04) zeigt `ls -ld /bin` die Verknüpfung `/bin -> usr/bin`. Der Standardtext (FHS 3.0) beschreibt noch die getrennte Aufteilung; in der Praxis gilt auf modernen Systemen beides nebeneinander.

Sie können sich den Baum und seinen Inhalt selbst ansehen. Das folgende Beispiel zeigt die oberste Ebene und stellt fest, ob die klassischen Verzeichnisse Links sind.

```bash
ls /                              # oberste Ebene
ls -ld /bin /sbin /lib            # Links auf /usr/...?
ls /etc | head -n 8               # Konfigurationsdateien
ls /var/log | head -n 8           # Protokolle
ls -ld /tmp /var/tmp /home /root  # Rechte der Sonderverzeichnisse
df -h /tmp /var/tmp               # eigenes Dateisystem?
cat /proc/uptime                  # vom Kernel erzeugt, keine echte Datei
```

Der erste Befehl listet die Hauptverzeichnisse. `ls -ld` mit `-d` zeigt die Verzeichnisse selbst, nicht deren Inhalt; erscheint ein Pfeil (`->`), ist es ein symbolischer Link. Der Blick nach `/etc` zeigt typische Konfigurationsdateien, `/var/log` die Protokolle. Bei `/tmp` sehen Sie in der Rechteanzeige ein `t` am Ende (`drwxrwxrwt`): Das ist das *Sticky Bit*, das verhindert, dass Benutzer fremde Dateien in einem für alle beschreibbaren Verzeichnis löschen (Modul 5). `/var/tmp` ist laut Standard beständiger als `/tmp`, seine Dateien dürfen beim Systemstart nicht gelöscht werden. `/proc/uptime` schließlich liest der Kernel live aus; solche Dateien belegen keinen Platz auf der Platte.

### Typische Fehler und Stolperfallen.

Falsch: Konfigurationen irgendwo ablegen, weil „es ja auch dort funktioniert“. Richtig: Systemweite Konfiguration gehört nach `/etc`, benutzerspezifische in versteckte Dateien im Home-Verzeichnis, Daten eines Dienstes unter `/var` oder `/srv`. Ein zweiter Irrtum: wichtige Daten in `/tmp` zu lagern. Sie können beim nächsten Start oder durch automatische Bereinigung verschwinden. Auch ein Dateisystem, das `/var` oder `/tmp` enthält, kann volllaufen und den ganzen Betrieb stören, wenn es nicht getrennt eingebunden ist.

### Praxisbezug.

Wer ein unbekanntes System übernimmt, weiß dank FHS sofort, wo er suchen muss: Konfiguration in `/etc`, Logs in `/var/log`, Dienstdaten in `/srv` oder `/var/lib`, selbst installierte Software in `/opt` oder `/usr/local`. Backups, Härtung und Platzplanung orientieren sich an dieser Gliederung.

> **Merke**
>
> Ein einziger Baum ab `/`. Konfiguration: `/etc`. Programme: `/usr` (und per Link `/bin`, `/sbin`). Veränderliche Daten und Logs: `/var`. Temporär: `/tmp`. Benutzerdaten: `/home`. Geräte: `/dev`. Kernel-Einblick: `/proc` und `/sys`.

## 4.2 Dateitypen

Auch wenn man alles als „Datei“ anspricht, unterscheidet das System mehrere Typen. Das Dateisystem speichert zu jeder Datei in einem *Inode* (Index-Knoten) Verwaltungsdaten: Typ, Rechte, Eigentümer, Größe, Zeitstempel und die Verweise auf die Datenblöcke. Der Name der Datei steht nicht im Inode, sondern im Verzeichnis, das einen Namen einer Inode-Nummer zuordnet. Dieser Gedanke wird bei den Links (Abschnitt 4.4) wichtig.

Die ersten Zeichen in der Ausgabe von `ls -l` verraten den Typ. Das erste Zeichen der Zeile bezeichnet ihn: `-` reguläre Datei, `d` Verzeichnis (directory), `l` symbolischer Link, `c` zeichenorientiertes Gerät (character device, etwa ein Terminal), `b` blockorientiertes Gerät (block device, etwa eine Festplatte), `p` benannte Pipe (FIFO) und `s` Socket. Die folgenden neun Zeichen sind die Zugriffsrechte (Modul 5). Danach stehen die Zahl der Hardlinks, Eigentümer, Gruppe, Größe in Bytes, Änderungsdatum und Name.

```bash
echo hallo > datei.txt
ln -s datei.txt weich          # symbolischer Link
ln datei.txt hart              # Hardlink
mkdir verz
ls -l
```

Beispielausgabe auf einem Testsystem:

```text
total 12
-rw-r--r-- 2 root root    6 Oct 24 22:50 datei.txt
-rw-r--r-- 2 root root    6 Oct 24 22:50 hart
drwxr-xr-x 2 root root 4096 Oct 24 22:50 verz
lrwxrwxrwx 1 root root    9 Oct 24 22:50 weich -> datei.txt
```

In der ersten Spalte erkennt man `-` für die reguläre Datei, `d` für das Verzeichnis und `l` für den Link. Die Zahl 2 in der zweiten Spalte bei `datei.txt` und `hart` bedeutet, dass zwei Namen auf dieselben Daten verweisen. Der symbolische Link `weich` ist 9 Byte groß: Er enthält nur den Text `datei.txt`, den Pfad seines Ziels. Mit `file` und `stat` erfährt man mehr:

```bash
file datei.txt weich verz /bin/ls /dev/null
stat datei.txt
ls -l /dev/null /dev/tty
ls -l /dev | head -n 10
```

`file` prüft den Inhalt und nennt den Typ: „ASCII text“, „symbolic link to datei.txt“, „directory“, bei `/bin/ls` ein ausführbares Programm im ELF-Format und bei `/dev/null` „character special“. `stat` listet alle Inode-Daten, darunter die Inode-Nummer, die Zahl der Links und die drei Zeitstempel (Zugriff, Änderung des Inhalts, Änderung der Metadaten). Die Gerätedateien in `/dev` sind Schnittstellen zu Kernel-Treibern: `/dev/null` verwirft alles, was man hineinschreibt, `/dev/zero` liefert endlos Nullbytes, `/dev/random` Zufallsdaten. Festplatten erscheinen als Blockgeräte (`b`), Terminals als Zeichengeräte (`c`).

Dass die Dateiendung nichts über den Inhalt aussagt, ist ein wichtiger Unterschied zu Windows. Eine Datei `bild.jpg` kann alles Mögliche enthalten; Linux erkennt Ausführbarkeit nicht an der Endung, sondern an den Rechten, und `file` bewertet den Inhalt. Endungen sind eine Konvention für Menschen und für manche Programme.

### Typische Fehler und Stolperfallen.

Falsch: aus der Endung auf den Inhalt zu schließen, besonders bei Downloads. Richtig: mit `file` prüfen. Ein weiterer Fehler: ein Verzeichnis mit `cat` anzeigen zu wollen (Fehler „Is a directory“). Auch die Annahme, die „Größe“ eines Verzeichnisses in `ls -l` sei die Summe seiner Dateien, ist falsch; sie beschreibt nur den Platz für die Verzeichniseinträge selbst (meist 4096 Byte). Gerätedateien niemals mit Schreibzugriff bearbeiten, ohne zu wissen, was man tut: `echo x > /dev/sda` würde Daten auf der Platte zerstören.

### Praxisbezug.

Beim Aufräumen oder bei Sicherheitsprüfungen sucht man gezielt nach Typen, zum Beispiel mit `find / -type l` nach Links oder nach unerwarteten Gerätedateien in Verzeichnissen, in denen sie nichts zu suchen haben. In Containern und bei Fehlersuche hilft das Wissen, dass `/dev/null` und `/dev/stdout` Dateien sind, in die man umleiten kann.

## 4.3 Dateien und Ordner verwalten

Das tägliche Handwerk besteht aus fünf Befehlen: `touch` erzeugt eine leere Datei oder aktualisiert den Zeitstempel einer vorhandenen, `mkdir` legt Verzeichnisse an, `cp` kopiert, `mv` verschiebt oder benennt um, `rm` löscht. Hinzu kommt `rmdir` für leere Verzeichnisse. Anders als beim grafischen Dateimanager gibt es hier *keinen Papierkorb*: Was `rm` löscht, ist weg.

`cp` kopiert Dateien: `cp quelle ziel`. Ist das Ziel ein vorhandenes Verzeichnis, landet die Kopie darin. Verzeichnisse benötigen die Option `-r` (rekursiv); `-a` (archive) kopiert rekursiv und erhält Rechte, Eigentümer, Zeitstempel und Links, was für Sicherungen meist der richtige Schalter ist. `-i` fragt vor dem Überschreiben, `-v` zeigt, was passiert. `mv` verschiebt Dateien oder Verzeichnisse und benennt sie um, denn Umbenennen ist nur Verschieben mit einem neuen Namen im gleichen Verzeichnis. Beim Verschieben auf demselben Dateisystem ändert sich nur der Verzeichniseintrag, das geht blitzschnell; zwischen Dateisystemen wird kopiert und danach gelöscht. `mv` überschreibt ein vorhandenes Ziel *ohne Nachfrage*, außer man setzt `-i` (fragen) oder `-n` (nie überschreiben). `rm` entfernt Dateien; mit `-r` auch Verzeichnisse samt Inhalt, mit `-f` ohne Rückfragen und Fehlermeldungen, mit `-i` nach Rückfrage.

```bash
mkdir -p projekt/quelle projekt/backup      # Struktur anlegen
touch projekt/quelle/a.txt projekt/quelle/b.txt
echo "Inhalt A" > projekt/quelle/a.txt

cp projekt/quelle/a.txt projekt/quelle/a-kopie.txt   # Datei kopieren
cp -v projekt/quelle/*.txt projekt/backup/           # mehrere in Verzeichnis
cp -a projekt/quelle projekt/quelle-2               # ganzes Verzeichnis, mit Rechten
mv projekt/quelle/b.txt projekt/quelle/c.txt        # umbenennen
mv projekt/quelle-2 projekt/backup/                 # verschieben
ls -R projekt                                       # Ergebnis ansehen
rm -i projekt/backup/a-kopie.txt                    # mit Rueckfrage loeschen
rmdir projekt/leer 2>/dev/null || echo "kein leeres Verzeichnis"
rm -r projekt                                       # alles loeschen (Vorsicht!)
```

Die ersten beiden Zeilen bauen eine Übungsstruktur auf. Der erste `cp` legt eine Kopie im selben Verzeichnis an, der zweite kopiert alle Textdateien mit einem Wildcard-Muster in das Zielverzeichnis, `-v` gibt jede Kopie aus. `cp -a` kopiert ein ganzes Verzeichnis rekursiv. Der `mv`-Befehl in der Mitte benennt `b.txt` in `c.txt` um, der zweite verschiebt das Verzeichnis `quelle-2` in `backup`. Mit `ls -R` sieht man die Verzeichnisse rekursiv. Zuletzt löscht `rm -i` nach Nachfrage, `rmdir` funktioniert nur bei leeren Verzeichnissen (daher die Fehlerunterdrückung mit `||`), und `rm -r projekt` entfernt den Baum.

Ein Detail, das Anfänger verwirrt, ist die Wirkung eines vorhandenen Zielverzeichnisses: Existiert `ziel/` bereits, kopiert `cp -r quelle ziel` nach `ziel/quelle`; existiert es nicht, entsteht `ziel` als Kopie von `quelle`. Der Ausgang hängt also vom Zustand des Ziels ab, weshalb man in Skripten Zielverzeichnisse zuvor anlegt oder prüft.

### Typische Fehler und Stolperfallen.

Falsch: `mv datei.txt backup` auszuführen, ohne zu prüfen, ob `backup` ein Verzeichnis ist; ist es keines, wird `datei.txt` in eine Datei namens `backup` umbenannt und eine eventuell vorhandene Datei überschrieben. Richtig: `mv -i datei.txt backup/` (der Schrägstrich am Ende erzwingt ein Verzeichnis und liefert sonst einen Fehler). Der gefährlichste Fehler bleibt `rm -rf` mit einer falschen Variable oder einem falschen Pfad. Falsch: `rm -rf $DIR/` mit leerer Variable `DIR`; das wird zu `rm -rf /`. Richtig: Variablen vorher prüfen, in Skripten `set -u` verwenden und die Ausgabe einer Auflistung kontrollieren. GNU-`rm` verweigert `rm -rf /` inzwischen standardmäßig (`--preserve-root`), ein Schutz, auf den man sich nicht verlassen darf.

### Praxisbezug.

Bevor man in Produktionssystemen Dateien ändert, legt man eine Kopie an, am besten mit `cp -a datei datei.bak.$(date +%F)`. Wer Dateien löscht, listet erst mit `ls` oder `find` auf, was betroffen ist. In vielen Teams ist `rm -rf` auf Produktionsservern nur nach einem Vier-Augen-Prinzip erlaubt.

## 4.4 Links erstellen

Ein *Link* verknüpft einen zusätzlichen Namen mit einer Datei. Es gibt zwei Arten, die sich grundlegend unterscheiden, und das Verständnis beruht auf dem Inode-Gedanken: Ein Verzeichniseintrag ist eine Zuordnung von Name zu Inode.

Ein **Hardlink** ist ein weiterer Verzeichniseintrag, der auf denselben Inode zeigt. Beide Namen sind vollkommen gleichberechtigt; es gibt kein „Original“. Die Daten werden erst gelöscht, wenn der letzte Name entfernt ist und kein Prozess die Datei mehr geöffnet hat. Hardlinks sind nur innerhalb *eines* Dateisystems möglich und nicht für Verzeichnisse. Ein **symbolischer Link** (Symlink, Softlink) ist dagegen eine eigene kleine Datei, die einen Pfad als Text enthält. Das System folgt beim Zugriff diesem Pfad. Ein Symlink kann auf Verzeichnisse und über Dateisystemgrenzen hinweg zeigen, und er kann „ins Leere“ zeigen, wenn das Ziel nicht mehr existiert (ein *kaputter* Link). Erzeugt werden beide mit `ln`: `ln ziel linkname` für einen Hardlink und `ln -s ziel linkname` für einen symbolischen Link.

```bash
echo "Original" > datei.txt
ln datei.txt hart              # Hardlink
ln -s datei.txt weich          # Symlink
ls -li datei.txt hart weich    # -i zeigt die Inode-Nummer
stat -c '%i %h %n' datei.txt hart   # Inode, Link-Zahl, Name

rm datei.txt                   # ursprünglichen Namen loeschen
cat hart                       # funktioniert noch: Original
cat weich                      # Fehler: No such file or directory
ls -l weich                    # weich -> datei.txt (rot, kaputt)
find . -xtype l                # kaputte Symlinks finden
readlink -f weich              # aufgeloester Pfad (hier: Pfad des Ziels)
```

Ein Testlauf ergibt für den Inode-Vergleich etwa `1204260 -rw-r--r-- 2 root root 6 ... datei.txt` und dieselbe Nummer bei `hart`: Beide Namen verweisen auf dieselben Daten, die Link-Zahl beträgt 2. Beim Symlink `weich` ist die Inode-Nummer eine andere, weil er eine eigene Datei ist. Nach `rm datei.txt` lebt der Hardlink `hart` weiter, weil der Inode noch einen Namen hat, und `cat hart` liefert „Original“. Der Symlink dagegen zeigt auf den nun nicht mehr vorhandenen Namen `datei.txt` und ist kaputt. `find . -xtype l` listet solche Links auf (eine GNU-Option). `readlink -f` löst den Pfad komplett auf.

Ein häufiger Einsatz für Symlinks sind versionsunabhängige Namen. Man lässt `current` auf die aktuelle Version zeigen und tauscht beim Update nur den Link:

```bash
mkdir -p app/v1 app/v2
echo "Version 1" > app/v1/info.txt
echo "Version 2" > app/v2/info.txt
ln -sfn v1 app/current         # -f ersetzen, -n Link nicht dereferenzieren
cat app/current/info.txt       # Version 1
ln -sfn v2 app/current         # Umschalten
cat app/current/info.txt       # Version 2
```

Der relative Link `current -> v1` bezieht sich auf das Verzeichnis, in dem der Link liegt. Mit `-f` wird ein bestehender Link ersetzt, `-n` sorgt dafür, dass der vorhandene Link selbst und nicht das Verzeichnis, auf das er zeigt, behandelt wird. Das Umschalten ist praktisch atomar, daher wird dieses Muster bei Programm-Deployments genutzt. Relative Symlinks ermöglichen es, einen ganzen Baum zu verschieben, ohne dass die Links brechen, solange die relative Lage gleich bleibt.

### Typische Fehler und Stolperfallen.

Falsch: einen relativen Symlink aus einem anderen Verzeichnis heraus anlegen und sich über den Fehler zu wundern. Die Pfadangabe im Link wird *relativ zum Ort des Links* gedeutet, nicht relativ zum aktuellen Arbeitsverzeichnis: `ln -s a/b.txt x/link` legt einen Link `x/link` an, der auf `x/a/b.txt` zeigt. Richtig: absolute Pfade verwenden oder den Link im gleichen Verzeichnis wie das Ziel anlegen beziehungsweise die relative Lage bedenken. Ein zweiter Fehler: Hardlinks zwischen verschiedenen Dateisystemen versuchen (Fehler „Invalid cross-device link“). Auch beim Löschen eines Symlinks auf ein Verzeichnis mit `rm link/` (mit Schrägstrich) kann es zu Verwechslungen kommen; `rm link` (ohne Schrägstrich) entfernt nur den Link.

### Praxisbezug.

Symlinks begegnen Ihnen ständig: `/etc/localtime` verweist auf die Zeitzonendatei, `/bin` auf `/usr/bin`, bei `systemd` aktivieren Links die Dienste, bei Webservern geben Links die aktivierten Konfigurationen frei (`sites-enabled`). Hardlinks nutzen platzsparende Backup-Werkzeuge, die unveränderte Dateien zwischen Sicherungsständen teilen.

## 4.5 Mounts verstehen

Ein Datenträger ist erst dann nutzbar, wenn sein Dateisystem in den Verzeichnisbaum *eingebunden* (englisch *gemountet*) wurde. Der Mountpunkt ist ein gewöhnliches, vorhandenes Verzeichnis; nach dem Einbinden zeigt der Pfad auf den Inhalt des Dateisystems statt auf den vorherigen Inhalt des Verzeichnisses. Wurde das Verzeichnis vorher mit Dateien befüllt, sind sie „verdeckt“, solange das Dateisystem eingebunden ist, und kommen nach dem Aushängen wieder zum Vorschein.

Die Hauptbefehle sind `mount` und `umount`. `mount` ohne Argumente listet alle eingebundenen Dateisysteme, auch virtuelle wie `proc`. Übersichtlicher ist `findmnt`, das den Mountbaum darstellt. Zum Einbinden gibt man Gerät und Mountpunkt an: `mount /dev/sdb1 /mnt`; das Dateisystem wird meist automatisch erkannt, mit `-t` kann man es vorgeben, mit `-o` setzt man Optionen (`ro` schreibgeschützt, `noexec` keine Programme ausführbar). Zum Aushängen dient `umount /mnt` (ohne n!). Das geht nur, wenn kein Prozess das Dateisystem benutzt; sonst meldet das System „target is busy“, und man schließt die Anwendung oder wechselt das Arbeitsverzeichnis. Dauerhafte Einbindungen stehen in `/etc/fstab` (Abschnitt 2.2); grafische Systeme binden Wechselmedien unter `/media/benutzername` ein.

```bash
findmnt                          # Baum aller Mounts
findmnt -n -o TARGET,FSTYPE /    # nur das Wurzel-Dateisystem
mount | head -n 5                # klassische Liste
cat /proc/mounts | head -n 5     # die Quelle dieser Daten
lsblk -f                         # Datentraeger, Dateisystem, UUID, Mountpunkt
df -hT                           # Belegung mit Dateisystemtyp
```

`findmnt` zeigt hierarchisch, was wo eingebunden ist; die Option `-o` wählt Spalten aus, `-n` lässt die Überschrift weg. `mount` und `/proc/mounts` enthalten dieselben Daten, da der Kernel die Liste führt. `lsblk -f` verknüpft Datenträger mit Dateisystemtyp, UUID und Mountpunkt, `df -hT` zeigt Größe und Belegung samt Typ. Die Ausgabe zeigt auch viele virtuelle Dateisysteme wie `tmpfs` (im Arbeitsspeicher), `proc` oder `sysfs`, die keine Platte belegen.

Das folgende Übungsbeispiel bindet eine Image-Datei ein, sodass Sie das Konzept gefahrlos erproben. Es benötigt Administratorrechte und läuft in einer virtuellen Maschine; in manchen Containern ist das Mounten nicht erlaubt.

```bash
truncate -s 20M fs.img            # 20-MiB-Datei als "Datentraeger"
mkfs.ext4 -F -q fs.img            # Dateisystem darin anlegen
mkdir -p mnt                      # Mountpunkt
sudo mount -o loop fs.img mnt     # als Loop-Device einbinden
echo "auf dem Image" | sudo tee mnt/test.txt
df -h mnt                         # eigenes Dateisystem, ca. 20 MiB
findmnt mnt
sudo umount mnt                   # wieder aushaengen
ls mnt                            # leer: Image nicht mehr sichtbar
```

`truncate` erzeugt die Datei, `mkfs.ext4` schreibt darin ein ext4-Dateisystem (`-F` erzwingt es, weil es kein Blockgerät ist, `-q` ist ruhig). `mount -o loop` verbindet die Datei mit einem virtuellen Blockgerät und bindet es ein. Nach dem Schreiben einer Datei und dem Prüfen mit `df` hängt `umount` das Dateisystem wieder aus; die Datei `test.txt` liegt nun *im Image*, nicht mehr im Verzeichnis `mnt`. Mit dem ISO-Images aus Abschnitt 2.1 geht dasselbe schreibgeschützt: `sudo mount -o loop,ro image.iso /mnt`.

### Typische Fehler und Stolperfallen.

Falsch: einen Datenträger zu entfernen (USB-Stick abziehen), ohne ihn vorher auszuhängen; Daten können noch im Zwischenspeicher liegen und verloren gehen oder das Dateisystem beschädigt werden. Richtig: `umount` (oder „Auswerfen“ in der Oberfläche) und, falls nötig, `sync`. Falsch: `mount /dev/sdb1` auf ein Verzeichnis, das noch Dateien enthält, und sich über die „verschwundenen“ Dateien zu wundern. Ein dritter Stolperstein: Fehlerhafte Einträge in `/etc/fstab` können den Start verhindern; man testet mit `sudo mount -a`, verwendet die Option `nofail` für nicht lebenswichtige Datenträger und legt vorher eine Sicherheitskopie der Datei an.

### Praxisbezug.

Auf Servern mountet man Netzwerkspeicher (NFS, SMB) oder zusätzliche Datenplatten, trennt `/var` und `/home` auf eigene Dateisysteme und nutzt Mountoptionen wie `noexec` und `nosuid` für unsichere Bereiche wie `/tmp` als Härtungsmaßnahme (Modul 10).

## 4.6 Speicherplatz analysieren

Wenn ein System langsam oder instabil wird, ist eine häufige Ursache ein volles Dateisystem. Zwei Befehle beantworten die Grundfragen. `df` (disk free) zeigt für jedes eingebundene Dateisystem Größe, Belegung und freien Platz; mit `-h` in lesbaren Einheiten (KiB, MiB, GiB), mit `-T` samt Dateisystemtyp, mit `-i` die Belegung der *Inodes*. `du` (disk usage) summiert den Platz, den Verzeichnisse und Dateien tatsächlich belegen, und beantwortet die Frage „*wo* ist der Platz geblieben?“. Typische Optionen: `-s` (nur Summe), `-h` (lesbar), `--max-depth=N` (Tiefe begrenzen) und `-c` (Gesamtsumme).

```bash
df -h                                  # Belegung aller Dateisysteme
df -h /                                # nur das Wurzel-Dateisystem
df -i /                                # Inodes: Zahl der moeglichen Dateien
du -sh /var/log                        # Gesamtgroesse eines Verzeichnisses
du -h --max-depth=1 /var 2>/dev/null | sort -h | tail -n 5   # groesste Unterverzeichnisse
find /var -xdev -type f -size +50M 2>/dev/null | head       # Dateien ueber 50 MiB
ls -lhS /var/log | head                # Dateien nach Groesse sortiert
```

Die ersten drei Befehle geben die Sicht des Dateisystems: `df -h` mit Größe, Belegung (`Use%`) und Einhängepunkt, `df -i` mit den Inodes (jede Datei braucht einen). Die nächsten zeigen die Sicht auf Verzeichnisse: `du -sh` liefert die Summe eines Verzeichnisses. Die vierte Zeile kombiniert `du` mit `sort -h`, das menschenlesbare Größen (etwa „4,0K“, „1,2G“) richtig sortiert, und `tail` zeigt die größten Einträge am Ende; `2>/dev/null` unterdrückt Meldungen zu nicht lesbaren Verzeichnissen. `find -size +50M` sucht Dateien über 50 MiB, `-xdev` bleibt im selben Dateisystem, und `ls -lhS` sortiert nach Größe. Als Werkzeug mit Oberfläche bietet sich `ncdu` an, falls installiert.

Aus diesen Bausteinen lässt sich ein kleines Hilfsskript bauen, das für ein Verzeichnis die größten Unterordner anzeigt:

```bash
#!/bin/bash
# top-platz.sh - zeigt die groessten Eintraege eines Verzeichnisses
ziel="${1:-.}"                 # erstes Argument, sonst aktuelles Verzeichnis
anzahl="${2:-10}"              # zweites Argument, sonst 10
if [ ! -d "$ziel" ]; then
    echo "Kein Verzeichnis: $ziel" >&2
    exit 1
fi
echo "Groesste Eintraege in $ziel:"
du -h --max-depth=1 "$ziel" 2>/dev/null | sort -rh | head -n "$anzahl"
```

Der Ausdruck `${1:-.}` nimmt das erste Argument oder, falls keines angegeben ist, einen Punkt (aktuelles Verzeichnis). Die Prüfung `[ ! -d "$ziel" ]` stellt sicher, dass das Ziel ein Verzeichnis ist, sonst endet das Skript mit Exit Code 1 und einer Meldung auf dem Fehlerkanal. `sort -rh` sortiert absteigend und menschenlesbar, `head -n` begrenzt die Anzahl.

Zwei Phänomene verwirren Einsteiger. Erstens kann ein Dateisystem „voll“ sein, obwohl noch Platz frei ist, nämlich wenn die Inodes erschöpft sind (viele Millionen winzige Dateien); `df -i` deckt das auf. Zweitens kann `df` mehr Belegung zeigen als `du`: Wenn ein Programm eine gelöschte Datei weiter geöffnet hält, bleibt der Platz belegt, bis das Programm sie schließt oder neu startet. `sudo lsof +L1` (oder `lsof | grep deleted`) zeigt solche Dateien.

### Typische Fehler und Stolperfallen.

Falsch: `du -sh /*` auszuführen und sich über ewige Laufzeit und Fehlermeldungen zu wundern, weil dabei auch virtuelle Dateisysteme wie `/proc` durchlaufen werden; richtig: `-x` oder `--one-file-system` nutzen und gezielt Verzeichnisse prüfen. Ein weiterer Fehler: große Logdateien mit `rm` löschen, während ein Dienst sie geöffnet hält; der Platz wird nicht frei. Besser ist, sie mit `: > datei` oder `truncate -s 0 datei` zu leeren oder die Logrotation zu nutzen. Beachten Sie schließlich, dass Dateisysteme ca. 5 % für `root` reservieren können, sodass `Avail` kleiner als `Size` minus `Used` erscheint.

### Praxisbezug.

Der Alarm „Disk usage über 90 %“ gehört zu den häufigsten Monitoring-Meldungen. Die erste Reaktion ist stets dieselbe: `df -h` zur Bestätigung, dann `du` auf das betroffene Dateisystem, um die größten Verbraucher (Logs, Caches, Datenbankdateien, Core-Dumps) zu finden. In Modul 12 verwenden Sie das für die Fehleranalyse „no space left on device“.

## 4.7 Archivierung Grundlagen

Ein *Archiv* fasst viele Dateien samt Verzeichnisstruktur in einer einzigen Datei zusammen, was Transport und Sicherung vereinfacht. *Kompression* verkleinert Daten. Beides sind getrennte Aufgaben, die unter Linux traditionell von verschiedenen Werkzeugen erledigt werden, die man kombiniert. `tar` (tape archive) erstellt und entpackt Archive, komprimiert aber selbst nicht. `gzip` komprimiert eine einzelne Datei und ersetzt sie durch eine `.gz`-Datei. Ein Archiv mit Kompression heißt deshalb `.tar.gz` oder `.tgz`. Weitere Kompressionsverfahren sind `bzip2` (`.bz2`) und `xz` (`.xz`), die meist besser, aber langsamer komprimieren. `zip` erledigt beides in einem Schritt und ist plattformübergreifend, auch Windows-Nutzer können es öffnen.

Bei `tar` bestimmt der erste Buchstabe die Aktion: `c` erstellt (create), `x` entpackt (extract), `t` zeigt den Inhalt (list). Mit `f` gibt man den Archivnamen an, mit `v` wird jede Datei ausgegeben (verbose), `z` schaltet gzip ein, `j` bzip2, `J` xz. Mit `-C verzeichnis` wechselt `tar` vor dem Entpacken oder Packen ins angegebene Verzeichnis. Die Reihenfolge der Optionen ist unkritisch, nur `f` muss direkt vor dem Dateinamen stehen.

```bash
mkdir -p proj/src
echo "a" > proj/src/a.txt
echo "b" > proj/b.txt

tar -czvf proj.tar.gz proj           # erstellen (c) mit gzip (z), Datei (f)
tar -tzf proj.tar.gz                 # Inhalt nur anzeigen (t)
mkdir ziel
tar -xzf proj.tar.gz -C ziel         # entpacken nach ziel/ (x, -C)
ls ziel/proj

tar -cJf proj.tar.xz proj            # mit xz: kleiner, aber langsamer
ls -lh proj.tar.gz proj.tar.xz

echo "Text" > notiz.txt
gzip -k notiz.txt                    # -k: Original behalten -> notiz.txt.gz
gunzip -k notiz.txt.gz 2>/dev/null || zcat notiz.txt.gz   # entpacken bzw. lesen

zip -r proj.zip proj                 # ZIP erstellen
unzip -l proj.zip                    # Inhalt zeigen
unzip proj.zip -d zipziel            # entpacken
```

Beim Erstellen packt `-czvf` das Verzeichnis `proj` in `proj.tar.gz`; `-tzf` listet den Inhalt, ohne zu entpacken. Mit `-C ziel` landen die Dateien im Verzeichnis `ziel`, das vorher existieren muss. Beim Ergebnis des Testlaufs zeigt die Liste `proj/`, `proj/src/`, `proj/src/a.txt` und `proj/b.txt`: Die Archivpfade sind relativ und enthalten das Oberverzeichnis, was empfehlenswert ist. `xz` ergibt bei großen Daten eine kleinere Datei als `gzip`. `gzip -k` behält die Originaldatei, ohne `-k` wird sie ersetzt. `zcat` zeigt den Inhalt einer `.gz`-Datei, ohne sie zu entpacken, praktisch bei rotierten Logs. `zip -r` packt rekursiv, `unzip -l` listet, `unzip -d` entpackt in ein Zielverzeichnis. Falls `zip` fehlt: `sudo apt install zip unzip`.

### Typische Fehler und Stolperfallen.

Falsch: ein fremdes Archiv sofort entpacken. Es könnte hunderte Dateien direkt ins aktuelle Verzeichnis ausspucken („Tar-Bombe“) oder Dateien mit Pfaden wie `../` enthalten. Richtig: erst mit `tar -tf` ansehen und in ein leeres Verzeichnis mit `-C` entpacken. Falsch: `tar -cvf archiv.tar *` im Verzeichnis, in dem auch das Archiv entsteht; das Archiv versucht sich selbst einzupacken. Ein weiterer Fehler: die Reihenfolge von Archivname und Optionen, etwa `tar -cf proj proj.tar.gz`, wodurch der *erste* Name zum Archiv wird und überschrieben wird; die Datei `proj` ist dann futsch. Richtig: Der Archivname folgt direkt auf `f`. Schließlich Vorsicht mit absoluten Pfaden: GNU `tar` entfernt führende Schrägstriche beim Erstellen standardmäßig, und man sollte bei Wiederherstellungen stets mit `-C` arbeiten.

### Praxisbezug.

Archive sind das Rückgrat einfacher Backups und Softwareverteilung: Quellcode-Pakete (`.tar.gz`), rotierte Logs (`.gz`) und Konfigurationssicherungen. Für Sicherungen auf Basis von `tar` ist es üblich, Rechte und Eigentümer zu erhalten (als `root` ist das beim Entpacken Standard, sonst mit `-p`), zu komprimieren und das Archiv mit einer Prüfsumme (Abschnitt 2.1) zu versehen.

## 4.8 Dateinamen und Pfade

Unter Linux darf ein Dateiname fast jedes Zeichen enthalten, mit genau zwei Ausnahmen: den Schrägstrich `/`, der Verzeichnisse trennt, und das Nullzeichen. Das ist eine Freiheit mit Tücken. Leerzeichen, Anführungszeichen, Sterne, Strichpunkte, Zeilenumbrüche und sogar ein führender Bindestrich sind erlaubt und lassen Skripte stolpern, die nicht damit rechnen. Typische Längengrenzen sind 255 Bytes pro Namensbestandteil und 4096 Bytes für einen ganzen Pfad. Dateinamen beginnen oft mit einem Punkt (*versteckte Dateien*), was kein Sicherheitsmerkmal, sondern lediglich eine Konvention ist: `ls` blendet sie aus, `ls -a` zeigt sie.

Linux unterscheidet *Groß- und Kleinschreibung* (case-sensitive). `Bericht.txt`, `bericht.txt` und `BERICHT.TXT` sind drei verschiedene Dateien. Das ist ein Unterschied zu Windows und macOS (die Dateisysteme dort sind standardmäßig nicht unterscheidend, aber erhaltend) und führt beim Austausch zu Problemen: Zwei Dateien, die sich nur in der Großschreibung unterscheiden, kollidieren auf einem Windows-Datenträger. Auch Unicode-Zeichen (Umlaute) sind unter Linux üblich und werden meist in UTF-8 gespeichert, was beim Datenaustausch mit anderen Systemen Normalisierungsprobleme verursachen kann.

Robuste Pfadangaben folgen einigen Regeln. Verwenden Sie in selbst erstellten Namen nur Buchstaben, Ziffern, Punkt, Unterstrich und Bindestrich, und lassen Sie Leerzeichen weg. Setzen Sie Pfade, die Variablen oder Leerzeichen enthalten, in Anführungszeichen (Abschnitt 3.6). Das Tilde-Zeichen wird innerhalb von Anführungszeichen nicht expandiert: `"~/datei"` bleibt wörtlich, `"$HOME/datei"` funktioniert. In Skripten nutzt man absolute Pfade oder bestimmt den Skriptordner: `cd "$(dirname "$0")"`. Für Schleifen über Dateien nutzt man das Muster `for f in *.txt`, nicht das Parsen der `ls`-Ausgabe.

```bash
mkdir namen && cd namen
touch Bericht.txt bericht.txt "Mein Bericht.txt" -- "-minus.txt" 'a;b.txt'
ls                                  # Gross- und Kleinschreibung getrennt
ls -b                               # Sonderzeichen mit Rueckstrich
printf '%q\n' *                     # maskiert ausgeben, wie man sie eintippen koennte

# FALSCH: Namen mit Leerzeichen werden zerlegt
for f in $(ls); do echo "[$f]"; done

# RICHTIG: Muster in Anfuehrungszeichen verwenden
for f in *; do echo "[$f]"; done

# Sicher mit find und NUL-Trennung
find . -type f -print0 | xargs -0 ls -l
find . -type f -name '*.txt' -exec ls -l {} +
```

Die zweite Zeile legt Dateien mit kritischen Namen an. `ls` zeigt, dass `Bericht.txt` und `bericht.txt` getrennt existieren. `ls -b` gibt Sonderzeichen mit Rückstrich aus, `printf '%q\n'` gibt jeden Namen so aus, dass man ihn wieder in die Shell eintippen könnte. Die erste Schleife mit `$(ls)` ist ein Klassiker des Scheiterns: Die Ausgabe wird an Leerzeichen zerlegt, aus `Mein Bericht.txt` werden zwei Einträge. Die zweite Schleife iteriert über das Muster `*`, das die Shell korrekt in einzelne Wörter expandiert, wodurch jeder Name heil bleibt. Mit `find -print0` und `xargs -0` trennt man Namen durch das Nullzeichen, das in keinem Namen vorkommen kann, was die einzig wirklich sichere Methode ist; `-exec ... {} +` umgeht das Problem, indem `find` die Namen selbst übergibt.

### Typische Fehler und Stolperfallen.

Falsch: `rm Mein Bericht.txt` (zwei Argumente, löscht eventuell andere Dateien). Richtig: `rm "Mein Bericht.txt"` oder `rm Mein\ Bericht.txt`. Falsch: eine Datei `-minus.txt` mit `rm -minus.txt` löschen zu wollen (wird als Option gelesen). Richtig: `rm -- -minus.txt` oder `rm ./-minus.txt`. Falsch: sich bei Skripten auf die Schreibweise zu verlassen („es heißt doch immer `Config.ini`“). Zu den Stolpersteinen gehört auch, dass ein Befehl in einem anderen Verzeichnis ausgeführt wird, als man annahm, sodass relative Pfade ins Leere laufen. Schließlich schlagen Dateinamen mit Zeilenumbruch jede einfache Zeilenverarbeitung.

### Praxisbezug.

Beim Datenaustausch mit Windows-Anwendern, bei Importen aus Webformularen oder Uploads treffen Sie ständig auf Dateinamen mit Leerzeichen, Umlauten und Sonderzeichen. Webanwendungen müssen Uploads *normalisieren*, da Dateinamen wie `../../etc/passwd` sonst zu Pfadangriffen (Path Traversal) führen. Teams legen deshalb Namenskonventionen fest, zum Beispiel Kleinschreibung, Bindestriche und ISO-Datum (`bericht-2026-10-24.pdf`).

> **Merke**
>
> Erlaubt ist fast alles außer `/` und dem Nullzeichen. Groß- und Kleinschreibung zählt. Namen immer in Anführungszeichen übergeben, Optionen mit `--` abgrenzen, Dateilisten nie aus der Ausgabe von `ls` zerlegen, sondern mit Mustern, `find -print0` oder `-exec` arbeiten.

## Übungsaufgaben zu Modul 4

**Aufgabe 1.** Nennen Sie je einen Inhalt, der in `/etc`, `/var/log`, `/home` und `/tmp` liegt. Welches der vier Verzeichnisse darf Programmen *nicht* als dauerhafter Speicher dienen?

**Aufgabe 2.** Was verraten die ersten Zeichen `-`, `d`, `l`, `c` und `b` in der Ausgabe von `ls -l`?

**Aufgabe 3.** Erklären Sie den Unterschied zwischen Hardlink und symbolischem Link. Was passiert mit beiden, wenn das Original gelöscht wird?

**Aufgabe 4.** Welche zwei Gründe kann es geben, dass ein Dateisystem „voll“ ist, obwohl `df -h` noch freien Platz zeigt oder `du` weniger Belegung zeigt als `df`?

**Aufgabe 5.** Erklären Sie den Unterschied zwischen einem Archiv und einer Kompression. Welche Werkzeuge erledigen was?

**Aufgabe 6.** Praktisch: Erstellen Sie die Struktur `lager/eingang`, `lager/archiv`, legen Sie drei Dateien in `eingang` an, kopieren Sie sie mit `cp -a` nach `archiv` und benennen Sie dort eine Datei um.

**Aufgabe 7.** Praktisch: Erzeugen Sie ein komprimiertes Archiv des Verzeichnisses `lager`, zeigen Sie dessen Inhalt an, ohne es zu entpacken, und entpacken Sie es in ein neues Verzeichnis `wiederherstellung`. Vergleichen Sie die Dateien mit `diff -r`.

**Aufgabe 8.** Praktisch und anspruchsvoll: Schreiben Sie ein Skript, das in einem übergebenen Verzeichnis alle Dateien mit Leerzeichen im Namen findet und sie umbenennt, indem Leerzeichen durch Unterstriche ersetzt werden, ohne andere Dateien zu beschädigen. Testen Sie es mit `"Mein Bericht.txt"`.

## Lösungen zu Modul 4

**Lösung 1.** Beispiele: `/etc`: Konfiguration wie `ssh/sshd_config`. `/var/log`: Protokolle wie `syslog`. `/home`: persönliche Dokumente. `/tmp`: kurzlebige Arbeitsdateien. `/tmp` darf nicht als dauerhafter Speicher dienen, da Programme nicht annehmen dürfen, dass Dateien dort zwischen Läufen erhalten bleiben.

**Lösung 2.** `-` reguläre Datei, `d` Verzeichnis, `l` symbolischer Link, `c` zeichenorientiertes Gerät, `b` blockorientiertes Gerät.

**Lösung 3.** Ein Hardlink ist ein weiterer Name für denselben Inode; nur innerhalb eines Dateisystems und nicht für Verzeichnisse. Ein symbolischer Link ist eine eigene Datei mit einem Pfad. Wird das Original gelöscht, bleibt der Hardlink voll funktionsfähig (die Daten bleiben, solange ein Name existiert), der Symlink wird kaputt.

**Lösung 4.** Erstens können die Inodes erschöpft sein (`df -i` prüfen), zweitens kann eine gelöschte, aber noch geöffnete Datei Platz belegen (`lsof +L1`); dann zeigt `df` mehr Belegung als `du`.

**Lösung 5.** Ein Archiv fasst mehrere Dateien samt Struktur in einer Datei zusammen (`tar`). Kompression verkleinert Daten (`gzip`, `bzip2`, `xz`). `zip` vereint beides.

**Lösung 6.** Eine mögliche Lösung:

```bash
mkdir -p lager/eingang lager/archiv
touch lager/eingang/a.txt lager/eingang/b.txt lager/eingang/c.txt
cp -a lager/eingang/. lager/archiv/
mv lager/archiv/a.txt lager/archiv/alpha.txt
ls -l lager/archiv
```

Der Punkt hinter `eingang/` kopiert den *Inhalt* des Verzeichnisses, auch versteckte Dateien, in das Ziel. `mv` benennt `a.txt` um.

**Lösung 7.** Eine mögliche Lösung:

```bash
tar -czf lager.tar.gz lager
tar -tzf lager.tar.gz
mkdir wiederherstellung
tar -xzf lager.tar.gz -C wiederherstellung
diff -r lager wiederherstellung/lager && echo "identisch"
```

`diff -r` vergleicht Verzeichnisse rekursiv und gibt bei Gleichheit nichts aus und liefert den Exit Code 0, daher wird „identisch“ angezeigt.

**Lösung 8.** Eine mögliche Lösung:

```bash
#!/bin/bash
# leerzeichen-weg.sh - ersetzt Leerzeichen in Dateinamen durch _
ziel="${1:-.}"
find "$ziel" -maxdepth 1 -type f -name '* *' -print0 |
while IFS= read -r -d '' pfad; do
    ordner=$(dirname "$pfad")
    name=$(basename "$pfad")
    neu="${name// /_}"
    if [ -e "$ordner/$neu" ]; then
        echo "Uebersprungen (Ziel existiert): $neu" >&2
    else
        mv -- "$pfad" "$ordner/$neu"
        echo "Umbenannt: $name -> $neu"
    fi
done
```

`find -print0` liefert die Namen nullterminiert, `read -d ''` liest sie sicher ein. Die Ersetzung `${name// /_}` tauscht alle Leerzeichen gegen Unterstriche. Die Prüfung `-e` verhindert, dass eine vorhandene Datei überschrieben wird, und `mv --` schützt vor Namen, die mit einem Bindestrich beginnen.
