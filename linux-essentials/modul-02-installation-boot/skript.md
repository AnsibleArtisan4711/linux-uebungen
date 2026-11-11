# Modul 02 - Installation, Bootprozess und erste Orientierung

> **Hinweis zu diesem Kapitel:** Das ist das Kapitel des Skripts „Linux Essentials – Lernmodule“, aus der LaTeX-Quelle in Markdown umgewandelt (Text und Listings unverändert, farbige Boxen als Zitatblöcke mit fettem Titel, Aufgaben und Lösungen als fortlaufend nummerierte Absätze). Laut Skript wurden die Beispiele, soweit es in einer Testumgebung möglich war, auf einem Ubuntu-24.04-System mit Bash ausprobiert; systemabhängige Ausgaben (Datum, Benutzernamen, Kernelversionen) sind Beispielausgaben. Für dieses Repository wurden die Listings **nicht erneut ausgeführt**. Befehle, die Daten löschen oder Systembereiche verändern, sind im Text gekennzeichnet; führen Sie sie nur in einer Übungsumgebung (zum Beispiel einer virtuellen Maschine) aus. Übersicht zum Modul: [README](README.md).

**Geplante Dauer:** 8 Stunden, **Priorität:** 1 (1 = höchste)

In diesem Modul gehen Sie den Weg vom leeren Rechner bis zur ersten Eingabe in der Shell. Sie lernen, wie ein Linux-System auf einen Rechner oder in eine virtuelle Maschine kommt, wie Datenträger aufgeteilt werden, was zwischen dem Einschalten und dem Anmeldebildschirm passiert, wie Sie sich zurechtfinden und wie Sie ein System grundlegend einrichten. Am Ende steht eine Fähigkeit, die Sie ständig brauchen werden: sich bei Unklarheiten selbst im System zu helfen.

## Lerneinheiten dieses Moduls

| **Nr.** | **Lerneinheit**                            | **Dauer (h)** | **Prio** |
|--------:|:-------------------------------------------|--------------:|---------:|
|     2.1 | Installationsvarianten                     |             1 |        1 |
|     2.2 | Partitionierung Grundlagen                 |             1 |        1 |
|     2.3 | Bootprozess Überblick                      |             1 |        1 |
|     2.4 | Login und TTY                              |             1 |        1 |
|     2.5 | Shell-Umgebung                             |             1 |        1 |
|     2.6 | Systeminformationen anzeigen               |             1 |        1 |
|     2.7 | Grundkonfiguration                         |             1 |        1 |
|     2.8 | Hilfe im System                            |             1 |        1 |
|         | **Summe der Lerneinheiten**                |         **8** |          |
|         | **Dauer laut Blatt „Lehrplan in Modulen“** |         **8** |          |

Die Stundensumme stimmt mit dem Modulblatt überein.

## 2.1 Installationsvarianten

Bevor man Linux benutzt, muss es irgendwo laufen. Dafür gibt es drei grundlegende Wege. Bei der Installation auf *Bare Metal* (nackte Hardware) übernimmt Linux den ganzen Rechner oder einen Teil davon und spricht direkt mit der Hardware. Das ist der Weg für Server in Rechenzentren und für Arbeitsplatzrechner. Bei der Installation in einer *virtuellen Maschine (VM)* läuft Linux als Gast in einem Programm wie VirtualBox, VMware, Hyper-V oder KVM; das Gastsystem sieht eine simulierte Hardware, und der Datenträger ist nur eine große Datei auf dem Wirtssystem. Das ist der sicherste Weg zum Lernen, weil Fehler keine echten Daten gefährden und sich Snapshots zurücksetzen lassen. Ein *Live-System* schließlich startet direkt von einem Datenträger (meist einem USB-Stick) und läuft im Arbeitsspeicher, ohne etwas auf der Festplatte zu ändern. Live-Systeme eignen sich zum Ausprobieren, für Rettungsaufgaben und als Installationsumgebung.

Das Medium, mit dem man ein System installiert oder startet, ist meist ein *ISO-Image*: eine einzelne Datei, die den kompletten Inhalt einer Installations-DVD enthält. Man unterscheidet große Komplett-Images von kleinen *Netzinstallations-Images* (netinst), die nur das Nötigste mitbringen und den Rest aus dem Internet laden. Wichtig für die Sicherheit: Ein heruntergeladenes ISO sollte immer geprüft werden. Dazu veröffentlichen Projekte eine *Prüfsumme* (Hash, meist SHA-256) und oft eine digitale Signatur. Stimmt die selbst berechnete Prüfsumme mit der veröffentlichten überein, ist die Datei vollständig und unverändert angekommen. Die Signatur zeigt zusätzlich, dass die Prüfsumme wirklich vom Projekt stammt.

Der Installer führt durch Sprache, Tastaturbelegung, Netzwerk, Zeitzone, Benutzerkonto, Partitionierung und Paketauswahl. Für viele Rechner gleichzeitig automatisiert man das: Debian-Systeme nutzen eine „Preseed“-Datei, Ubuntu-Server eine „autoinstall“-Konfiguration, Red-Hat-Systeme eine „Kickstart“-Datei. In der Cloud übernimmt `cloud-init` die Erstkonfiguration. Der Gedanke dahinter: Installation ist beschreibbar und wiederholbar und damit kein Handwerk, sondern Code.

Die Prüfsummenkontrolle lässt sich gefahrlos üben. Das folgende Beispiel erzeugt eine Dummy-Datei, erstellt eine Prüfsummenliste wie ein Projekt und verifiziert sie, danach wird die Datei absichtlich verändert.

```bash
echo "Test-Inhalt" > demo.iso
sha256sum demo.iso > SHA256SUMS      # Liste wie beim Projekt
cat SHA256SUMS
sha256sum -c SHA256SUMS              # Ausgabe: demo.iso: OK

echo "Manipulation" >> demo.iso      # Datei veraendern
sha256sum -c SHA256SUMS              # Ausgabe: demo.iso: FAILED
echo "Exit-Code: $?"                 # ungleich 0 bei Fehler
```

`sha256sum` berechnet eine 64-stellige Hexadezimalzahl, die für den Dateiinhalt typisch ist; schon ein verändertes Byte ergibt einen völlig anderen Wert. Die Datei `SHA256SUMS` enthält Paare aus Prüfsumme und Dateiname. Mit `-c` (check) liest `sha256sum` diese Liste und vergleicht. Bei echten Downloads laden Sie die Liste vom Projekt und rufen `sha256sum -c SHA256SUMS --ignore-missing` auf, damit nur das vorhandene Image geprüft wird. Der Exit-Code `$?` ist 0 bei Erfolg und ungleich 0 bei Fehlern, was sich in Skripten auswerten lässt (mehr dazu in Modul 3).

Das Schreiben eines ISO auf einen USB-Stick unter Linux erledigt `dd`. Dieser Befehl ist mächtig und gefährlich, deshalb hier bewusst nur als Warnbeispiel:

```bash
lsblk -o NAME,SIZE,MODEL,TRAN,MOUNTPOINT      # Stick sicher identifizieren
# ACHTUNG: /dev/sdX durch den richtigen Datentraeger ersetzen!
# sudo dd if=image.iso of=/dev/sdX bs=4M status=progress conv=fsync
```

Zuerst ermittelt `lsblk`, welcher Datenträger der USB-Stick ist (Größe, Modell und Anschluss helfen bei der Zuordnung). Der `dd`-Befehl ist hier auskommentiert: Er überschreibt *ohne Rückfrage* das angegebene Gerät vollständig. Wer statt des Sticks versehentlich die Systemplatte angibt, zerstört sein System. Unter Windows übernehmen Programme wie Rufus oder balenaEtcher diese Aufgabe mit Sicherheitsabfragen.

### Typische Fehler und Stolperfallen.

Falsch: ein ISO ohne Prüfsummenkontrolle von einer beliebigen Spiegel-Seite zu installieren; richtig: nur von der Projektseite laden und Prüfsumme sowie Signatur prüfen. Falsch: bei `dd` den Ziel-Datenträger zu raten; richtig: mit `lsblk` abgleichen und die Größe kontrollieren. Ein weiterer Stolperstein bei virtuellen Maschinen: zu wenig Arbeitsspeicher oder Plattenplatz zuweisen, sodass der Installer oder die Desktopumgebung nicht startet; für ein Übungssystem mit Oberfläche sind mindestens 2 GB RAM und 25 GB Platte ein realistischer Anfang.

### Praxisbezug.

In Projekten wird fast nie von Hand installiert. Ein Administrator baut ein Basis-Image oder eine automatisierte Installation, die jedes Mal dasselbe Ergebnis liefert. Das Übungsprinzip „VM mit Snapshot“ entspricht im Berufsleben dem Test auf einer Staging-Maschine, bevor etwas in Produktion geht.

> **Merke**
>
> Bare Metal, VM und Live-System unterscheiden sich in Hardwarezugriff und Folgen: Bare Metal ändert den echten Rechner, die VM ist isoliert und zurücksetzbar, das Live-System verändert die Platte nicht. ISO-Images werden immer per Prüfsumme verifiziert.

## 2.2 Partitionierung Grundlagen

Eine Festplatte oder SSD ist zunächst ein einziger Block von Speicherplatz. Damit mehrere Systeme oder Bereiche nebeneinander bestehen können, teilt man sie in *Partitionen* auf, die das Betriebssystem wie eigenständige Datenträger behandelt. Die Aufteilung steht in einer *Partitionstabelle* am Anfang des Datenträgers. Zwei Formate sind wichtig. **MBR** (Master Boot Record) stammt aus der Zeit der klassischen PC-BIOS: Es erlaubt höchstens vier primäre Partitionen (alternativ drei primäre und eine erweiterte mit logischen Partitionen) und adressiert bei 512-Byte-Sektoren nur bis etwa 2 TiB. **GPT** (GUID Partition Table) gehört zum modernen UEFI-Standard, erlaubt standardmäßig 128 Partitionen, Datenträger weit jenseits von 2 TiB, speichert eine Sicherungskopie der Tabelle am Plattenende und kennzeichnet Partitionen mit eindeutigen Kennungen (GUID) und Namen. Für neue Systeme verwendet man in aller Regel GPT.

Eine Partition allein ist noch nicht nutzbar. Sie wird mit einem *Dateisystem* formatiert, etwa ext4, XFS oder Btrfs. Anschließend bindet das System (englisch *mount*) sie an einem *Mountpoint* in den Verzeichnisbaum ein. Das ist ein Unterschied zu Windows: Es gibt keine Laufwerksbuchstaben, sondern einen einzigen Baum, der bei `/` (Wurzel, englisch root) beginnt. Typische Mountpunkte sind `/` für das Hauptsystem, `/boot` für Kernel und Bootloader-Dateien, `/boot/efi` für die *EFI System Partition (ESP)* bei UEFI-Systemen, `/home` für Benutzerdaten und *Swap*, ein Auslagerungsbereich, der keinen Mountpoint hat. Wer `/home` auf eine eigene Partition legt, kann das System neu installieren, ohne persönliche Daten zu verlieren.

Unter Linux heißen Datenträger *Gerätedateien* im Verzeichnis `/dev`. Klassische SATA- oder USB-Datenträger heißen `/dev/sda`, `/dev/sdb` und so weiter, Partitionen tragen eine angehängte Zahl: `/dev/sda1`. NVMe-Laufwerke heißen `/dev/nvme0n1` mit Partitionen `/dev/nvme0n1p1`. Weil sich Reihenfolgen ändern können, trägt man in Konfigurationen lieber die eindeutige *UUID* ein, die man mit `blkid` oder `lsblk -f` anzeigt.

Üben Sie das gefahrlos mit einer Image-Datei statt einer echten Platte. Das Werkzeug `parted` kann direkt auf Dateien arbeiten und braucht dafür keine Administratorrechte. Es muss gegebenenfalls installiert werden (`sudo apt install parted`).

```bash
truncate -s 200M disk.img                       # 200-MiB-Datei als "Platte"
parted -s disk.img mklabel gpt \
       mkpart root ext4 1MiB 150MiB \
       mkpart daten ext4 150MiB 100%
parted -s disk.img print
```

Beispielausgabe der letzten Zeile (so auf einem Testsystem erzeugt):

```text
Model:  (file)
Disk /tmp/.../disk.img: 210MB
Sector size (logical/physical): 512B/512B
Partition Table: gpt
Disk Flags:

Number  Start   End    Size    File system  Name   Flags
 1      1049kB  157MB  156MB                root
 2      157MB   210MB  52.4MB               daten
```

`truncate -s 200M` legt eine Datei mit 200 MiB Größe an. `mklabel gpt` schreibt eine leere GPT-Tabelle. Jedes `mkpart` legt eine Partition an: Der erste Parameter nach `mkpart` ist bei GPT der *Name*, der zweite eine Dateisystem-Angabe (nur ein Hinweis, formatiert wird dadurch nichts), dann Anfang und Ende. Den Start bei 1 MiB zu setzen sorgt für saubere Ausrichtung (Alignment). Beachten Sie, dass `parted` Größen in Dezimaleinheiten (1 MB = 1 000 000 Byte) anzeigt, während 200 MiB binär gemeint sind (1 MiB = 1 048 576 Byte); daher die Anzeige „210MB“. Zum Formatieren einer echten Partition verwendet man danach `mkfs.ext4`; für den Test eignet sich auch `sfdisk -l disk.img` als Kontrolle.

Wie das System die Partitionen beim Start einbindet, steht in `/etc/fstab`. Jede Zeile hat sechs Felder: Gerät (bevorzugt per UUID), Mountpoint, Dateisystemtyp, Optionen, *dump* und die Reihenfolge der Dateisystemprüfung.

```text
# <Geraet>                                 <Mountpunkt> <Typ> <Optionen>      <dump> <pass>
UUID=1a2b3c4d-1111-2222-3333-444455556666  /            ext4  errors=remount-ro 0      1
UUID=ABCD-1234                             /boot/efi    vfat  umask=0077        0      1
UUID=aaaa-bbbb-cccc-dddd-eeeeffff0000      /home        ext4  defaults          0      2
```

Das Beispiel ist erfunden und zeigt nur das Format. Ein Fehler in dieser Datei kann den Systemstart verhindern, daher prüft man Änderungen vor dem Neustart mit `sudo mount -a` und legt vor Änderungen eine Sicherheitskopie an.

### Typische Fehler und Stolperfallen.

Der gefährlichste Fehler ist die Verwechslung des Datenträgers: Wer im Installer oder mit `parted` /dev/sda wählt, obwohl dort wichtige Daten liegen, löscht sie. Falsch: „Ich habe `/dev/sdb` gewählt, das war bestimmt der Stick.“ Richtig: Größe, Modell und Bezeichnung mit `lsblk` abgleichen und Backups anlegen. Weitere Stolpersteine: eine GPT-Platte auf einem alten BIOS-System ohne passende Startpartition, eine fehlende ESP bei UEFI und eine zu knapp bemessene Root-Partition, die später vollläuft.

### Praxisbezug.

In der Praxis nutzen Server meist *LVM* (Logical Volume Manager), um Partitionen flexibel zu vergrößern, und trennen Verzeichnisse wie `/var` von `/`, damit volllaufende Logdateien das System nicht lahmlegen. Das Grundverständnis von Partition, Dateisystem und Mountpoint ist die Basis dafür.

## 2.3 Bootprozess Überblick

Zwischen dem Druck auf den Einschaltknopf und dem Anmeldebildschirm laufen mehrere Stufen nacheinander ab, bei denen jede die nächste startet. Nach der Dokumentation des systemd-Projekts (Handbuchseite `bootup(7)`) sieht die Kette so aus: Zuerst führt die **Firmware** (BIOS oder UEFI) eine minimale Hardwareinitialisierung durch und übergibt die Kontrolle an einen **Bootloader**. Dieser liegt auf dem Datenträger und lädt den **Kernel** sowie ein *initramfs*, also ein kleines komprimiertes Dateisystem, das im Arbeitsspeicher entpackt wird. Der Kernel startet, das initramfs enthält Treiber und Skripte, die das echte Wurzeldateisystem finden und einbinden. Danach wechselt der Kernel dorthin und startet das Init-System, meist **systemd**. Dieses bindet die restlichen Dateisysteme ein, startet Dienste und erreicht schließlich ein *Ziel* (*Target*), meist `multi-user.target` (Textbetrieb) oder `graphical.target` (mit Oberfläche).

Der verbreitetste Bootloader ist **GRUB** (GRand Unified Bootloader). Er zeigt das Startmenü, lässt Kernel und Optionen wählen und lädt den gewählten Kernel. GRUB liest seine Einstellungen aus der Datei `grub.cfg`, die man meist nicht von Hand schreibt, sondern aus Vorlagen erzeugen lässt; unter Debian und Ubuntu mit `update-grub`, unter Red Hat und Fedora mit `grub2-mkconfig`. Eine Alternative ist `systemd-boot`, das ausschließlich UEFI unterstützt.

> **Ergänzung aus der Nachrecherche**
>
> Stand der Abfrage am 24.10.2026: Das GNU-GRUB-Handbuch dokumentiert Version 2.14 (Ausgabe vom 8. Januar 2026) und beschreibt `grub.cfg`, die üblicherweise unter `/boot/grub` liegt und mit `grub-mkconfig` erzeugt werden kann. Die Handbuchseite `bootup(7)` nennt zusätzlich die Fallback-Ziele `rescue.target` und `emergency.target`, die bei Problemen einen minimalen Systemzustand bieten. Pfade können sich zwischen Distributionen unterscheiden (etwa `/boot/grub2` bei Red Hat).

Sie können viele Schritte am laufenden System nachvollziehen. Das folgende Skript prüft, ob das System über UEFI oder klassisches BIOS gestartet wurde, zeigt die Kernel-Kommandozeile und das Standardziel.

```bash
#!/bin/bash
# boot-info.sh - Hinweise zum Bootprozess dieses Systems
if [ -d /sys/firmware/efi ]; then
    echo "Firmware-Modus:   UEFI"
else
    echo "Firmware-Modus:   BIOS (Legacy)"
fi

echo "Kernel-Parameter: $(cat /proc/cmdline)"
echo "Kernel-Dateien in /boot:"
ls /boot | grep -E 'vmlinuz|initrd|initramfs' | head

if command -v systemctl >/dev/null 2>&1; then
    echo "Standard-Ziel:    $(systemctl get-default)"
fi
```

Das Verzeichnis `/sys/firmware/efi` existiert nur, wenn das System per UEFI gestartet wurde; der Test `[ -d ... ]` prüft, ob ein Verzeichnis vorhanden ist. `/proc/cmdline` enthält die Parameter, die der Bootloader an den Kernel übergeben hat, zum Beispiel die Angabe der Root-Partition und Optionen wie `quiet`. In `/boot` liegen die Kerneldatei (`vmlinuz-...`) und das initramfs (`initrd.img-...` oder `initramfs-...`). `systemctl get-default` zeigt, auf welches Ziel das System standardmäßig hochfährt. Zusätzlich helfen `systemd-analyze` (Dauer des Starts) und `journalctl -b` (alle Meldungen seit dem letzten Start) beim Nachvollziehen.

### Typische Fehler und Stolperfallen.

Falsch ist die Vorstellung, „der Kernel startet direkt vom Einschalten“. Richtig ist die Kette Firmware, Bootloader, Kernel, initramfs, Init-System. Eine Fehlermeldung beim Start lässt sich daher einer Stufe zuordnen: Ein schwarzer Bildschirm ohne Bootloader-Menü weist auf Firmware oder Bootloader hin, die Meldung „kernel panic - not syncing: VFS: Unable to mount root fs“ auf ein nicht auffindbares Wurzeldateisystem. Bearbeitet man außerdem `grub.cfg` direkt, gehen die Änderungen beim nächsten Update verloren; man ändert stattdessen `/etc/default/grub` und erzeugt die Datei neu.

### Praxisbezug.

Nach einem Kernel-Update, das nicht startet, wählt man im GRUB-Menü unter „Advanced options“ den vorherigen Kernel. Deshalb behalten Distributionen mehrere Kernel auf der Platte. Wer Boot-Probleme systematisch lösen will, muss die Reihenfolge der Stufen im Kopf haben, mehr dazu in Modul 12.

## 2.4 Login und TTY

Nach dem Start fordert das System zur Anmeldung auf. Bei einem Desktop erscheint dafür ein grafischer *Display Manager* (zum Beispiel GDM oder SDDM). Bei einem Server ohne Oberfläche sieht man eine Textanmeldung auf einer *virtuellen Konsole*. Der Begriff *TTY* (von „Teletypewriter“) bezeichnet ein Terminal, also einen Kanal, über den Text ein- und ausgegeben wird. Früher waren das echte Fernschreiber, heute sind es virtuelle Konsolen des Kernels (`/dev/tty1`, `/dev/tty2` und so weiter, bei vielen Systemen mit Strg+Alt+F1 bis F6 erreichbar) sowie *Pseudo-Terminals* (`/dev/pts/0`, `/dev/pts/1`). Pseudo-Terminals nutzen Terminalfenster in der grafischen Oberfläche und SSH-Verbindungen.

Der *Login* bedeutet: Das System prüft, ob Benutzername und Passwort zu einem Konto passen, und startet dann für dieses Konto eine Sitzung. Diese Sitzung bekommt den *Benutzerkontext*: eine Benutzerkennung (UID), eine primäre und gegebenenfalls weitere Gruppen (GIDs), ein Home-Verzeichnis, eine Standard-Shell und die Umgebungsvariablen. Alle Programme, die Sie in dieser Sitzung starten, laufen mit den Rechten dieses Benutzers. Dieser Kontext ist die Grundlage der Rechtevergabe, die Modul 5 vertieft.

Man unterscheidet *Login-Shell* und *Nicht-Login-Shell*. Bei der Anmeldung auf einer Konsole oder per SSH startet eine Login-Shell, die Dateien wie `~/.profile` oder `~/.bash_profile` liest. Ein Terminalfenster in der Oberfläche startet dagegen meist eine interaktive Nicht-Login-Shell, die `~/.bashrc` liest. Mit `echo $0` sehen Sie, wie die Shell gestartet wurde: Ein führender Bindestrich wie `-bash` kennzeichnet eine Login-Shell.

```bash
#!/bin/bash
# sitzung.sh - zeigt Benutzerkontext und Terminal
echo "Benutzer:     $(whoami)"
echo "Kennungen:    $(id)"
echo "Terminal:     $(tty)"
echo "Home:         $HOME"
echo "Login-Shell:  $SHELL"
echo "Aktuelle Shell: $0"
shopt -q login_shell && echo "-> Login-Shell" || echo "-> keine Login-Shell"
echo "Weitere angemeldete Benutzer:"
who
```

`whoami` gibt den Benutzernamen aus, `id` Benutzer- und Gruppenkennungen, etwa `uid=1000(anna) gid=1000(anna) groups=1000(anna),27(sudo)`. `tty` nennt das Terminal, zum Beispiel `/dev/pts/0`. `$HOME` und `$SHELL` sind Umgebungsvariablen. Der Befehl `shopt -q login_shell` liefert den Exit-Code 0, wenn die aktuelle Shell eine Login-Shell ist, was die Verkettung mit `&&` und `||` auswertet. `who` listet angemeldete Benutzer mit Terminal und Anmeldezeit; `w` ergänzt, was sie gerade tun. Auf Systemen mit systemd zeigt `loginctl list-sessions` die Sitzungen.

### Typische Fehler und Stolperfallen.

Ein häufiger Anfängerfehler: Beim Eintippen des Passworts erscheint nichts, auch keine Sternchen, und man hält das System für eingefroren. Das ist Absicht, die Eingabe wird nur nicht angezeigt. Ein zweiter Fehler: dauerhaft als `root` arbeiten. Falsch: sich als Administrator anmelden und alles darin ausführen. Richtig: mit einem normalen Konto arbeiten und einzelne Befehle mit `sudo` erhöhen. Und: Änderungen in `~/.bashrc` gelten nicht in einer Login-Shell, wenn `~/.bash_profile` die `.bashrc` nicht einliest.

### Praxisbezug.

Auf Servern meldet man sich fast immer per SSH an; dann ist das Terminal ein Pseudo-Terminal. Wenn die Netzwerkverbindung ausfällt und man doch an die Konsole muss (bei virtuellen Maschinen über die Hypervisor-Konsole), wechselt man auf eine virtuelle Konsole und arbeitet dort in einer Login-Shell.

## 2.5 Shell-Umgebung

Die *Shell* ist das Programm, das Ihre Eingaben liest, interpretiert und ausführt. Die wichtigste Shell auf Linux-Systemen ist die **Bash** (Bourne-Again Shell). Sie meldet sich mit einem *Prompt*, einer Eingabeaufforderung wie `anna@rechner:~$`. Der Aufbau ist in der Variable `PS1` festgelegt; typisch sind Benutzername, Rechnername, aktuelles Verzeichnis und am Ende ein `$` für normale Benutzer oder ein `#` für `root`. Dieses Zeichen ist ein Warnsignal: Steht dort `#`, haben Sie Administratorrechte, und Fehler wirken sich stärker aus.

Die Bash bietet einige Komfortfunktionen, die Sie vom ersten Tag an nutzen sollten. Die *Autovervollständigung* mit der Tabulatortaste ergänzt Befehle, Dateinamen und Pfade; zweimaliges Drücken zeigt alle Möglichkeiten. Die *History* merkt sich eingegebene Befehle, mit den Pfeiltasten hoch und runter blättern Sie darin, mit Strg+R suchen Sie rückwärts nach einem Stichwort. Dazu kommen Tastenkürzel: Strg+C bricht einen laufenden Befehl ab, Strg+D beendet die Eingabe oder die Sitzung, Strg+L löscht den Bildschirm, Strg+A und Strg+E springen zum Zeilenanfang beziehungsweise Zeilenende, Strg+U löscht bis zum Anfang, Strg+W löscht das letzte Wort. Wer sie beherrscht, tippt deutlich weniger. Die Vertiefung zu History, Wiederverwendung und Aliasen folgt in Modul 3; hier geht es um die Umgebung selbst.

Zur Umgebung gehören *Variablen*. Eine *Shell-Variable* gilt nur in der aktuellen Shell, eine *Umgebungsvariable* (exportiert mit `export`) wird an gestartete Programme vererbt. Eine besonders wichtige Umgebungsvariable ist `PATH`: eine durch Doppelpunkte getrennte Liste von Verzeichnissen, in denen die Shell nach Programmen sucht. Gibt man `ls` ein, durchsucht die Shell die Verzeichnisse aus `PATH` der Reihe nach, bis sie `ls` findet.

```bash
echo "$PATH"                    # Suchpfade fuer Programme
echo "$PATH" | tr ':' '\n'      # eine Zeile pro Verzeichnis
echo "$HISTSIZE"                # Zahl der gemerkten Befehle
printenv | head -n 5            # einige Umgebungsvariablen
MEINE_VAR="Hallo"               # Shell-Variable (nur hier gueltig)
bash -c 'echo "Kind sieht: $MEINE_VAR"'   # leer, da nicht exportiert
export MEINE_VAR
bash -c 'echo "Kind sieht: $MEINE_VAR"'   # jetzt: Hallo
```

Die ersten Zeilen lesen Variablen aus; `tr ':' '\n'` ersetzt jeden Doppelpunkt durch einen Zeilenumbruch, sodass jeder Suchpfad in einer eigenen Zeile steht. Die letzten vier Zeilen zeigen den Unterschied zwischen Shell- und Umgebungsvariablen: Das Kindprogramm `bash -c` sieht die Variable erst nach `export`. Beachten Sie, dass vor und nach dem `=` bei einer Zuweisung *kein* Leerzeichen stehen darf.

Möchten Sie den Prompt dauerhaft anpassen, tragen Sie eine Zeile in `~/.bashrc` ein und laden die Datei neu:

```bash
# am Ende von ~/.bashrc einfuegen:
PS1='\u@\h:\w\$ '

# aenderung sofort laden
source ~/.bashrc
```

Die Platzhalter in `PS1` bedeuten: `\u` Benutzername, `\h` Rechnername, `\w` aktuelles Verzeichnis, `\$` ein `$` oder `#` je nach Berechtigung. `source` liest die Datei in die laufende Shell, sodass die Änderung ohne Neuanmeldung gilt.

### Typische Fehler und Stolperfallen.

Falsch: `MEINE_VAR = "Hallo"` (mit Leerzeichen). Die Bash versucht dann, ein Programm namens `MEINE_VAR` auszuführen, und meldet „command not found“. Richtig: `MEINE_VAR="Hallo"`. Ein weiterer Fehler ist, `PATH` zu überschreiben, statt zu erweitern. Falsch: `PATH=/opt/bin`, damit findet die Shell kein `ls` mehr. Richtig: `PATH="$PATH:/opt/bin"`.

### Praxisbezug.

In Teams legt man gemeinsame Einstellungen und Aliase in Dateien ab, die für alle Benutzer gelten (unter anderem `/etc/profile` und `/etc/bash.bashrc` beziehungsweise `/etc/bashrc`). Ein sprechender Prompt mit Rechnername verhindert Verwechslungen zwischen Test- und Produktivsystem.

## 2.6 Systeminformationen anzeigen

Am Anfang jeder Arbeit an einem fremden System steht die Frage: Was ist das hier überhaupt? Linux bietet mehrere Wege, Informationen über System und Hardware zu sammeln. Für das *Betriebssystem* sind drei Quellen wichtig. Die Datei `/etc/os-release` ist die moderne, einheitliche Quelle mit Name, Version und Familie der Distribution (siehe Abschnitt 1.3). Der Befehl `lsb_release -a` liefert ähnliche Angaben, ist aber nicht überall installiert. `hostnamectl` zeigt Rechnername, Betriebssystem, Kernel und Architektur auf einen Blick; er benötigt systemd. Für den *Kernel* liefert `uname` Auskunft: `uname -r` die Version, `uname -m` die Architektur und `uname -a` alles zusammen.

Für die *Hardware* gibt es spezialisierte Befehle. `lscpu` beschreibt den Prozessor (Modell, Kerne, Architektur), `free -h` den Arbeitsspeicher in lesbaren Einheiten, `lsblk` die Datenträger und Partitionen, `lspci` die PCI-Geräte wie Grafik- und Netzwerkkarte, `lsusb` die USB-Geräte und `ip a` (Modul 9) die Netzwerkschnittstellen. Tiefergehende Daten über Hersteller und Seriennummern liefert `sudo dmidecode`. Viele dieser Befehle lesen letztlich Dateien, die der Kernel unter `/proc` und `/sys` bereitstellt, zum Beispiel `/proc/cpuinfo` und `/proc/meminfo`.

Beispielausgabe von `hostnamectl` auf einem Debian-System (Werte erfunden):

```text
 Static hostname: lab01
       Icon name: computer-vm
         Chassis: vm
  Operating System: Debian GNU/Linux 13 (trixie)
          Kernel: Linux 6.12.43+deb13-amd64
    Architecture: x86-64
 Hardware Vendor: QEMU
```

Um solche Angaben zu dokumentieren, ist ein kleines Berichtsskript nützlich, das alles in eine Datei mit Datum im Namen schreibt. So haben Sie für jedes Lab einen Nachweis über den Ausgangszustand.

```bash
#!/bin/bash
# sysbericht.sh - sammelt Systeminformationen in einer Datei
datei="sysbericht-$(hostname)-$(date +%F).txt"
{
    echo "=== Bericht vom $(date) ==="
    echo "--- Betriebssystem ---"
    grep -E '^(PRETTY_NAME|VERSION_ID)=' /etc/os-release
    echo "--- Kernel ---"
    uname -srm
    echo "--- CPU ---"
    lscpu | grep -E 'Model name|^CPU\(s\)|Architecture'
    echo "--- Speicher ---"
    free -h
    echo "--- Datentraeger ---"
    lsblk -o NAME,SIZE,TYPE,MOUNTPOINT
} > "$datei"
echo "Bericht geschrieben: $datei"
```

Die Variable `datei` setzt den Dateinamen aus Rechnername und Datum zusammen (`date +%F` liefert das Format Jahr-Monat-Tag). Die geschweiften Klammern fassen mehrere Befehle zu einer Gruppe zusammen, deren gesamte Ausgabe mit `>` in die Datei geleitet wird. `grep -E` filtert Zeilen nach einem erweiterten regulären Ausdruck. Das Anführungszeichen um `"$datei"` schützt vor Problemen, falls der Name Leerzeichen enthielte. Danach können Sie den Bericht mit `less` lesen oder archivieren.

### Typische Fehler und Stolperfallen.

Oft wird `uname -a` als Auskunft über die Distribution missverstanden; es zeigt nur den Kernel. Falsch: aus der Kernelversion die Distributionsversion abzuleiten. Richtig: `/etc/os-release` lesen. Ein zweiter Stolperstein: Auf minimalen Container-Systemen fehlen Befehle wie `lscpu`, `lspci` oder `lsb_release`. Man installiert das Paket (`pciutils`, `lsb-release`) oder greift direkt auf `/proc` zu. In virtuellen Maschinen melden Hardwarebefehle die simulierte Hardware, nicht die des Wirts.

### Praxisbezug.

Ein Supportticket ohne Versionsangaben ist wertlos. Bevor Sie ein Problem melden, sammeln Sie Distribution, Version, Kernel und die relevanten Pakete. Viele Unternehmen automatisieren das als Inventarisierung, etwa mit Konfigurationsmanagement-Werkzeugen, die genau diese Daten abfragen.

## 2.7 Grundkonfiguration

Nach der Installation prüft und ordnet man die Basiseinstellungen, die das Verhalten des gesamten Systems bestimmen: Sprache, Zeitzone, Tastaturbelegung und Rechnername. Auf Systemen mit systemd gibt es dafür einheitliche Werkzeuge: `localectl` für Sprache und Tastatur, `timedatectl` für Datum, Uhrzeit und Zeitzone und `hostnamectl` für den Rechnernamen.

Die *Sprache* und Zeichenkodierung bestimmt das *Locale* (zum Beispiel `de_AT.UTF-8` für Deutsch in Österreich mit UTF-8-Kodierung). Es legt fest, in welcher Sprache Meldungen erscheinen, wie Datum und Zahlen formatiert werden und wie Text sortiert wird. Der Wert steht in Variablen wie `LANG` und kann feiner über `LC_*`-Variablen gesteuert werden. Die Zeitzone bestimmt, wie die intern in UTC (koordinierte Weltzeit) gehaltene Zeit angezeigt wird; die Datei `/etc/localtime` verweist auf die Zeitzonendatei, etwa `Europe/Vienna`. Die *Tastaturbelegung* gilt getrennt für die Konsole und die grafische Oberfläche; für deutsche Tastaturen heißt das Konsolenlayout meist `de` oder `de-latin1`. Die genauen Namen unterscheiden sich je nach Distribution, daher listet `localectl list-keymaps` die verfügbaren auf.

Zusätzlich sollte die Uhr stimmen: Falsche Zeit führt zu Fehlern bei Zertifikaten, Protokollen und Anmeldeverfahren. Die automatische Synchronisierung über das Netzwerk (NTP) schaltet man mit `timedatectl set-ntp true` ein, sofern ein Zeitdienst installiert ist.

> **Ergänzung aus der Nachrecherche**
>
> Die Debian-Handbuchseiten für systemd (Stand der Abfrage 24.10.2026, Debian-13-Zweig) führen `hostnamectl(1)`, `timedatectl(1)`, `localectl(1)` und `loginctl(1)` als Befehle des Abschnitts 1 auf. Eine Beschreibung ihrer Optionen enthielt die abgerufene Übersichtsseite nicht; lesen Sie sie in den jeweiligen Handbuchseiten Ihres Systems nach (`man timedatectl`).

Das folgende Skript prüft die Einstellungen *ohne etwas zu ändern* und schreibt sie in eine Datei, die als Laborprotokoll dient. Änderungen werden in Kommentaren als Beispiel gezeigt.

```bash
#!/bin/bash
# lab-parameter.sh - Basisparameter pruefen und dokumentieren
out="lab-parameter.txt"
{
    echo "Rechnername : $(hostname)"
    echo "Sprache     : ${LANG:-nicht gesetzt}"
    echo "Zeitzone    : $(timedatectl show -p Timezone --value 2>/dev/null || cat /etc/timezone 2>/dev/null)"
    echo "Uhrzeit     : $(date '+%F %T %Z')"
    echo "Tastatur    :"
    localectl status 2>/dev/null | grep -E 'Keymap|Layout'
} | tee "$out"

# Aenderungen (nur mit Administratorrechten, Beispielwerte):
# sudo hostnamectl set-hostname lab01
# sudo timedatectl set-timezone Europe/Vienna
# sudo localectl set-locale LANG=de_AT.UTF-8
# sudo localectl set-keymap de-latin1
```

`${LANG:-nicht gesetzt}` gibt den Wert der Variable aus und, falls sie leer ist, den Ersatztext. `timedatectl show -p Timezone --value` liefert nur den Wert der Zeitzone; falls der Befehl nicht verfügbar ist, greift nach `||` die Alternative `cat /etc/timezone`. `2>/dev/null` verwirft Fehlermeldungen. `tee` gibt die Ausgabe zugleich auf dem Bildschirm aus und schreibt sie in die Datei. Die auskommentierten Zeilen zeigen die typischen Änderungsbefehle; ein neues Locale muss auf manchen Systemen erst erzeugt werden (zum Beispiel `sudo locale-gen de_AT.UTF-8` unter Debian und Ubuntu).

### Typische Fehler und Stolperfallen.

Falsch: ein Locale festlegen, das nicht erzeugt wurde, wodurch Meldungen „Cannot set LC_ALL to default locale“ erscheinen. Richtig: das Locale zunächst erzeugen oder ein vorhandenes wählen (`locale -a`). Auch fehlerhaft: die Systemuhr manuell auf die lokale Zeit zu stellen, während der Zeitdienst eine andere Zeit erwartet. Bei Dual-Boot mit Windows führt außerdem die unterschiedliche Interpretation der Hardwareuhr (UTC unter Linux, lokale Zeit unter Windows) zu falschen Uhrzeiten.

### Praxisbezug.

Beim Ausrollen vieler Server legt man diese Basiswerte einmalig in der Automatisierung fest. Wer Logs mehrerer Systeme vergleicht, braucht gleich eingestellte Zeitzonen und synchrone Uhren, sonst lässt sich die Reihenfolge von Ereignissen nicht rekonstruieren. Nicht ohne Grund betreiben viele Rechenzentren alle Server in UTC.

## 2.8 Hilfe im System

Wer ein System administriert, schlägt ständig nach. Gelernt werden muss deshalb nicht jede Option, sondern das *Nachschlagen*. Abschnitt 1.7 stellte die Quellen und die Community vor; hier geht es um die praktische Handhabung der eingebauten Hilfe.

Die zentrale Quelle ist die *Handbuchseite*, erreichbar mit `man Befehl`. Sie folgt einem festen Aufbau: Auf NAME folgt die Kurzbeschreibung, SYNOPSIS enthält die Aufrufsyntax, DESCRIPTION die ausführliche Erläuterung, OPTIONS die Optionen, dann oft EXAMPLES, EXIT STATUS und SEE ALSO mit Verweisen auf verwandte Seiten. Die SYNOPSIS lesen zu können, ist die wichtigste Einzelfähigkeit. Es gelten folgende Konventionen: Fett gesetzter Text ist wörtlich einzugeben, kursiver oder unterstrichener Text ist ein Platzhalter für einen eigenen Wert; eckige Klammern `[ ]` kennzeichnen *optionale* Teile; ein senkrechter Strich `|` trennt Alternativen, von denen eine zu wählen ist; drei Punkte `...` bedeuten, dass das Element wiederholt werden darf. Aus `cp [OPTION]... SOURCE... DIRECTORY` liest man also: Der Befehl `cp` akzeptiert beliebig viele Optionen, eine oder mehrere Quellen und ein Zielverzeichnis.

Innerhalb der Seite navigieren Sie mit denselben Tasten wie in `less`: Leertaste blättert vor, `b` zurück, `/Text` sucht vorwärts, `n` springt zum nächsten Treffer, `N` zum vorherigen, `g` an den Anfang, `G` ans Ende, `h` zeigt die Hilfe und `q` beendet. Die Seiten sind in Abschnitte geordnet (siehe Abschnitt 1.7); bei mehrdeutigen Namen wählt man ihn explizit, etwa `man 5 passwd`. Bei der Suche nach dem Befehlsnamen helfen `man -k Stichwort` und `apropos Stichwort` (Suche in den Kurzbeschreibungen) sowie `whatis Befehl` (Einzeiler). Für *Shell-Builtins* wie `cd` gibt es keine eigene Handbuchseite, sondern den Befehl `help cd`; `type cd` verrät, um welche Art Befehl es sich handelt. Fast alle Programme verstehen `--help` oder `-h` für eine Kurzübersicht.

```bash
whatis ls                        # Einzeiler: ls (1) - list directory contents
man -f passwd                    # wie whatis: zeigt passwd(1) und passwd(5)
man -k "disk usage"              # Stichwortsuche
man grep | col -b | sed -n '/^SYNOPSIS/,/^DESCRIPTION/p'   # nur die Syntax
help cd                          # Hilfe fuer ein Builtin
type cd ls                       # Art der Befehle
tar --help | head -n 12          # Kurzhilfe
man -w ls                        # Pfad der Handbuchseite
```

Die ersten Befehle liefern Einzeiler und Treffer aus der Beschreibungsdatenbank. Die Pipeline in der vierten Zeile zeigt nur die SYNOPSIS: `col -b` entfernt Formatierungszeichen, und `sed -n '/^SYNOPSIS/,/^DESCRIPTION/p'` gibt alle Zeilen zwischen den beiden Überschriften aus; so sparen Sie sich das Scrollen. Wichtig ist, dass man die Ausgabe von `--help` auch in andere Programme leiten kann (hier `head`), wenn sie lang ist. Falls `man` nicht installiert ist, holt man das Paket `man-db` nach; fehlt die Suchdatenbank für `apropos`, erzeugt sie `sudo mandb`.

Um die Syntaxkonventionen zu üben, vergleichen Sie diese gültigen und ungültigen Aufrufe von `cp` gemäß SYNOPSIS:

```bash
cp datei.txt kopie.txt                # eine Quelle, ein Ziel: gueltig
cp -v a.txt b.txt ordner/             # mehrere Quellen, Zielverzeichnis: gueltig
cp ordner/                            # Ziel fehlt: Fehler
cp a.txt b.txt c.txt                  # drei Dateien, c.txt ist kein Verzeichnis: Fehler
```

Beim dritten Aufruf meldet `cp` „missing destination file operand“, beim vierten „target ’c.txt’ is not a directory“, sofern `c.txt` kein Verzeichnis ist. Die Fehlermeldungen lesen sich wie ein Hinweis auf die Syntax: Es fehlt ein Operand.

### Typische Fehler und Stolperfallen.

Ein häufiger Fehler: Optionen in der falschen Schreibweise zu verwenden, etwa Kurzoptionen mit einem Bindestrich und Langoptionen mit zwei zu verwechseln (`-help` statt `--help`). Ein zweiter: eine Option aus dem Internet einzutippen, ohne in der eigenen Handbuchseite zu prüfen, ob sie existiert und was sie tut. Und: bei `man passwd` den falschen Abschnitt zu erwischen, wenn man das Dateiformat sucht; dann hilft `man 5 passwd`.

### Praxisbezug.

In Prüfungen wie Linux Essentials und im Betrieb ohne Internetzugang ist das Handbuch Ihr wichtigstes Werkzeug. Erfahrene Administratoren erkennen sich nicht daran, dass sie alles wissen, sondern daran, dass sie in Sekunden die richtige Stelle in der richtigen Dokumentation finden.

## Übungsaufgaben zu Modul 2

**Aufgabe 1.** Beschreiben Sie je einen sinnvollen Einsatzzweck für Bare Metal, VM und Live-System.

**Aufgabe 2.** Warum prüft man ein heruntergeladenes ISO-Image mit einer Prüfsumme? Welche Rolle spielt zusätzlich eine Signatur?

**Aufgabe 3.** Nennen Sie je zwei Unterschiede zwischen MBR und GPT.

**Aufgabe 4.** Ordnen Sie zu: `/`, `/boot/efi`, `/home`, Swap. Wofür wird jeder Bereich genutzt?

**Aufgabe 5.** Bringen Sie diese Begriffe in die richtige Reihenfolge des Bootprozesses: Kernel, systemd, Firmware, Bootloader, initramfs, `multi-user.target`.

**Aufgabe 6.** Praktisch: Erstellen Sie mit `truncate` und `parted` eine 300-MiB-Image-Datei mit GPT und drei Partitionen (100 MiB, 100 MiB, Rest) und zeigen Sie das Ergebnis an.

**Aufgabe 7.** Praktisch: Schreiben Sie ein Skript, das ausgibt, ob das System per UEFI oder BIOS gestartet wurde und welche Parameter der Kernel erhielt.

**Aufgabe 8.** Praktisch und anspruchsvoll: Lesen Sie die SYNOPSIS von `man ln`. Formulieren Sie in eigenen Worten, welche Aufrufformen möglich sind, und erstellen Sie danach einen symbolischen Link `kurzname` auf eine beliebige Datei. Weisen Sie mit einem Befehl nach, dass er auf das Ziel zeigt.

## Lösungen zu Modul 2

**Lösung 1.** Bare Metal: Produktivserver oder Arbeitsplatz mit voller Hardwareleistung. VM: Übungsumgebung mit Snapshots oder Testsystem. Live-System: Rettungsaufgaben, Ausprobieren ohne Installation.

**Lösung 2.** Die Prüfsumme zeigt, dass die Datei vollständig und unverändert ist; schon ein Bit Unterschied ergibt einen anderen Wert. Eine digitale Signatur belegt zusätzlich, dass die Prüfsumme tatsächlich vom Projekt stammt und nicht ebenfalls manipuliert wurde.

**Lösung 3.** MBR: höchstens vier primäre Partitionen, Adressierung bis etwa 2 TiB, keine Sicherungskopie der Tabelle. GPT: standardmäßig 128 Partitionen, sehr große Datenträger, Sicherungskopie am Plattenende, Partitionen mit GUID und Namen, gehört zu UEFI.

**Lösung 4.** `/`: Wurzeldateisystem mit Betriebssystem und Programmen. `/boot/efi`: EFI-Systempartition für Bootloader bei UEFI. `/home`: Benutzerdaten. Swap: Auslagerungsbereich für Arbeitsspeicher, ohne Mountpoint.

**Lösung 5.** Firmware, Bootloader, Kernel, initramfs, systemd, `multi-user.target`.

**Lösung 6.** Eine mögliche Lösung:

```bash
truncate -s 300M test.img
parted -s test.img mklabel gpt \
       mkpart eins ext4 1MiB 101MiB \
       mkpart zwei ext4 101MiB 201MiB \
       mkpart drei ext4 201MiB 100%
parted -s test.img print
```

Jede Partition erhält Name, Start und Ende. Der Start bei 1 MiB sorgt für eine saubere Ausrichtung. Die letzte Partition reicht bis 100%, also bis zum Ende.

**Lösung 7.** Eine mögliche Lösung:

```bash
#!/bin/bash
if [ -d /sys/firmware/efi ]; then echo "UEFI"; else echo "BIOS"; fi
echo "Kernel-Parameter: $(cat /proc/cmdline)"
```

Das Verzeichnis `/sys/firmware/efi` existiert nur bei UEFI-Start; `/proc/cmdline` enthält die vom Bootloader übergebene Kommandozeile.

**Lösung 8.** Die SYNOPSIS lautet sinngemäß `ln [OPTION]... TARGET LINK_NAME` sowie Varianten mit mehreren Zielen und einem Verzeichnis. Jede Form erzeugt einen oder mehrere Links. Ein symbolischer Link entsteht mit `-s`:

```bash
echo "Inhalt" > ziel.txt
ln -s ziel.txt kurzname
ls -l kurzname          # zeigt: kurzname -> ziel.txt
readlink kurzname       # gibt ziel.txt aus
```

Der Pfeil in der Ausgabe von `ls -l` und die Ausgabe von `readlink` beweisen, dass der Link auf das Ziel zeigt.
