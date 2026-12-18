# Lehrplan: RHEL-Familie (Red Hat Enterprise Linux und AlmaLinux)

| Eigenschaft | Details |
| :--- | :--- |
| **Zielgruppe** | Systemadministratoren und Betriebspersonal, die Server der RHEL-Familie (RHEL, AlmaLinux) betreiben (Raum Österreich/EU) |
| **Vorkenntnisse** | Linux-Grundlagen (Shell, Dateien, Rechte), Netzwerkgrundlagen, Grundkenntnisse in Python |
| **Gesamtumfang** | 12 Module, 108 UE (zu 45 Minuten; 81 Stunden) |
| **Fokus-Technologien** | RHEL und AlmaLinux 9, RPM/DNF, systemd, NetworkManager, firewalld, XFS und LVM, SELinux, Webserver, Podman, Ansible, Migration |
| **Thematische Abgrenzung (Out of Scope)** | Keine Prüfungsvorbereitung (kein RHCSA/RHCE-Material, keine Prüfungsfragen), keine Satellite- oder OpenShift-Schulung, keine Rechtsberatung zu Subskriptionsbedingungen. |

## A. Kursübersicht & Metadaten

### 1. Tabellarische Gesamtübersicht (Master-Tabelle)

| Modul-Nr. | Modultitel | Priorität (1/2/3) | Stunden (UE) |
|---|---|---|---|
| 1 | Grundlagen, Editionen und Zielbild der RHEL-Familie | 1 | 9 |
| 2 | Installation, Bootprozess und Basiskonfiguration | 1 | 9 |
| 3 | Subskription, Repositories und Paketverwaltung | 1 | 9 |
| 4 | Systemadministration, Shell und Dateisystem | 1 | 9 |
| 5 | systemd, Dienste und Prozessverwaltung | 1 | 9 |
| 6 | Netzwerk, Firewall und Fernzugriff | 1 | 9 |
| 7 | Storage, Dateisysteme und Sicherung | 1 | 9 |
| 8 | Sicherheit, SELinux und Compliance | 1 | 9 |
| 9 | Serverrollen: Webserver, Zertifikate und Dienste | 1 | 9 |
| 10 | Container, Virtualisierung und Cloud-Images | 2 | 9 |
| 11 | Monitoring, Automation und Konfigurationsmanagement | 2 | 9 |
| 12 | Migration, Betriebsmodell, Kosten und Roadmap | 2 | 9 |
| **Gesamt** | 12 Module | | **108** |

### 2. Quellen

**Verwendet:** die Excel-Vorlage „Lehrplan - RHEL-Familie (Red Hat Enterprise Linux & AlmaLinux).xlsx“ (Modul- und Detail-Blatt). **Nicht gelesen:** Red-Hat-Dokumentation, AlmaLinux-Wiki, Lifecycle-Seiten. Aussagen zu RHEL-Befehlen und -Pfaden sind Allgemeinwissen und nicht auf einem RHEL-System geprüft. Alle Ausgaben stammen aus Läufen im Container (Ubuntu 24.04).

### 3. Labor-Setup & Rahmenbedingungen

Eine virtuelle Maschine mit Ubuntu 24.04 (oder WSL) für die ausführbaren Übungen; optional eine VM mit AlmaLinux 9 für die übrigen Schritte.

## B. Detaillierter Modulaufbau

### Modul 1: Grundlagen, Editionen und Zielbild der RHEL-Familie
* **Priorität:** 1
* **Zeitaufwand:** 9 UE
* **Überprüfbare Lernziele:**
  * Nach Abschluss dieses Moduls kann der Lernende: rHEL, AlmaLinux und verwandte Distributionen einordnen und an `/etc/os-release` erkennen.
  * Nach Abschluss dieses Moduls kann der Lernende: das Subskriptionsmodell und den Support-Lebenszyklus als Planungsgröße verstehen.
  * Nach Abschluss dieses Moduls kann der Lernende: aus einem Releasedatum Support-Phasen berechnen (Rechenbeispiel).
  * Nach Abschluss dieses Moduls kann der Lernende: eine Einsatzentscheidung RHEL gegen Derivat begründen.
* **Voraussetzungen:** Linux-Grundlagen (Shell, Dateien). Python 3.

#### Tabelle „Lerneinheiten laut Lehrplan“
| Einheit | Inhalt | Stunden (UE) |
| :--- | :--- | :--- |
| 1.1 | RHEL-Überblick: Rolle im Enterprise-Linux-Umfeld | 1 |
| 1.2 | Das Ökosystem: Fedora, CentOS Stream, RHEL, Derivate | 1 |
| 1.3 | Subskriptionsmodell | 1 |
| 1.4 | Release- und Support-Lebenszyklus | 1 |
| 1.5 | Derivate und Kompatibilität (AlmaLinux) | 1.5 |
| 1.6 | Einsatzszenarien | 1 |
| 1.7 | Red-Hat-Portal und Dokumentation | 1 |
| 1.8 | Fehlersuche der Grundlagen: Version erkennen, Quelle prüfen | 1.5 |

*Summe der Einheiten: 9 UE.*

#### Praxisaufgaben (Hands-on Lab)

1. **Das eigene System:** Lies `/etc/os-release` des Übungssystems.
2. **Familie erkennen:** Erkenne RHEL, AlmaLinux und Ubuntu an den Feldern.
3. **Phasen berechnen:** Berechne Restlaufzeiten aus Platzhalterterminen.
4. **Entscheidungsmatrix:** Bewerte RHEL und Derivat nach Kriterien.
5. **Subskription prüfen:** Zeige den Status (nicht ausgeführt).

Die ausgearbeitete Übung mit Schritten steht in `01-grundlagen-editionen-und-zielbild/01.1-grundlagen-editionen-und-zielbild.md`.

#### Kontrollfragen
1. Worin unterscheiden sich RHEL, AlmaLinux und CentOS Stream?
2. Wie erkennt man die Distribution eines Systems per Kommandozeile?
3. Warum liest man Lifecycle-Termine nur aus der offiziellen Quelle?
4. Welche Kriterien gehören in eine Entscheidung zwischen RHEL und Derivat?

---

### Modul 2: Installation, Bootprozess und Basiskonfiguration
* **Priorität:** 1
* **Zeitaufwand:** 9 UE
* **Überprüfbare Lernziele:**
  * Nach Abschluss dieses Moduls kann der Lernende: eine Installation planen (Partitionen, Netz, Registrierung) und als Kickstart-Datei beschreiben.
  * Nach Abschluss dieses Moduls kann der Lernende: ein Partitionslayout für UEFI mit LVM auf einer Image-Datei anlegen und prüfen.
  * Nach Abschluss dieses Moduls kann der Lernende: den Bootprozess (Firmware, Bootloader, Kernel, systemd) benennen.
  * Nach Abschluss dieses Moduls kann der Lernende: eine Basis-Baseline (Zeit, Sprache, Hostname) als Prüfliste festhalten.
* **Voraussetzungen:** Modul 01; `sfdisk`, `fdisk` (Paket `util-linux`).

#### Tabelle „Lerneinheiten laut Lehrplan“
| Einheit | Inhalt | Stunden (UE) |
| :--- | :--- | :--- |
| 2.1 | Installationsplanung: Hardware, Partitionen, Netz | 1 |
| 2.2 | Anaconda-Installer und Kickstart | 1.5 |
| 2.3 | Partitionierung und LVM | 1.5 |
| 2.4 | GRUB 2 und Kernelparameter | 1 |
| 2.5 | UEFI und Secure Boot | 1 |
| 2.6 | Systemregistrierung | 1 |
| 2.7 | Erste Baseline: Zeit, Sprache, Hostname, Updates | 1 |
| 2.8 | Fehlersuche der Installation: Boot, Partitionen, Protokolle | 1 |

*Summe der Einheiten: 9 UE.*

#### Praxisaufgaben (Hands-on Lab)

1. **Kickstart-Datei:** Schreibe eine Kickstart-Datei und prüfe sie auf Pflichtangaben.
2. **Partitionslayout:** Lege auf einer Image-Datei ein UEFI/LVM-Layout an.
3. **Firmware prüfen:** Stelle fest, ob das System UEFI nutzt.
4. **Bootparameter:** Lies Kernelparameter aus einer GRUB-Beispieldatei.
5. **Baseline:** Prüfe Hostname, Zeitzone und Sprache.

Die ausgearbeitete Übung mit Schritten steht in `02-installation-boot-und-basiskonfiguration/02.1-installation-boot-und-basiskonfiguration.md`.

#### Kontrollfragen
1. Wozu dient Kickstart?
2. Welche Partitionen braucht ein UEFI-System mit LVM mindestens?
3. Welche Stationen durchläuft der Bootprozess?
4. Wann registriert man ein System, und was ändert sich ohne Subskription?

---

### Modul 3: Subskription, Repositories und Paketverwaltung
* **Priorität:** 1
* **Zeitaufwand:** 9 UE
* **Überprüfbare Lernziele:**
  * Nach Abschluss dieses Moduls kann der Lernende: ein RPM-Paket aus einer Spezifikation bauen, ansehen und prüfen.
  * Nach Abschluss dieses Moduls kann der Lernende: das Paket in ein eigenes Wurzelverzeichnis installieren und prüfen (`rpm -V`).
  * Nach Abschluss dieses Moduls kann der Lernende: eine Repository-Datei auf Pflichtangaben prüfen.
  * Nach Abschluss dieses Moduls kann der Lernende: `dnf`-Befehle für Aktualisierungen und Abhängigkeiten einordnen.
* **Voraussetzungen:** Module 01 und 02; `rpm` und `rpmbuild` (auf Ubuntu in den Paketen `rpm`).

#### Tabelle „Lerneinheiten laut Lehrplan“
| Einheit | Inhalt | Stunden (UE) |
| :--- | :--- | :--- |
| 3.1 | Subscription Manager und Systemregistrierung | 1 |
| 3.2 | Red-Hat-Repositories | 1 |
| 3.3 | RPM-Grundlagen | 1.5 |
| 3.4 | DNF-Grundlagen und Historie | 1 |
| 3.5 | AppStream und BaseOS | 1 |
| 3.6 | EPEL und Fremdquellen | 1 |
| 3.7 | Patch-Verwaltung und Sicherheitsupdates | 1 |
| 3.8 | Fehlersuche: Abhängigkeiten, Signaturen, Zwischenspeicher | 1.5 |

*Summe der Einheiten: 9 UE.*

#### Praxisaufgaben (Hands-on Lab)

1. **Paket bauen:** Schreibe eine Spezifikation und baue ein RPM.
2. **Paket ansehen:** Zeige Metadaten und Dateiliste.
3. **Installieren und prüfen:** Installiere in ein privates Wurzelverzeichnis und prüfe.
4. **Veränderung erkennen:** Ändere die Datei und lasse `rpm -V` sie melden.
5. **Repository-Datei:** Prüfe eine `.repo`-Datei.
6. **DNF-Befehle:** Ordne Befehle zu (nicht ausgeführt).

Die ausgearbeitete Übung mit Schritten steht in `03-subskription-repositories-und-pakete/03.1-subskription-repositories-und-pakete.md`.

#### Kontrollfragen
1. Wozu dienen BaseOS und AppStream?
2. Was bedeutet `gpgcheck=1`?
3. Wie erkennt man mit `rpm -V` eine Veränderung?
4. Wie plant man Patch-Zyklen?

---

### Modul 4: Systemadministration, Shell und Dateisystem
* **Priorität:** 1
* **Zeitaufwand:** 9 UE
* **Überprüfbare Lernziele:**
  * Nach Abschluss dieses Moduls kann der Lernende: rechte (POSIX) und Zugriffssteuerungslisten (ACL) setzen und prüfen.
  * Nach Abschluss dieses Moduls kann der Lernende: eine sudo-Regel schreiben und mit `visudo` auf Syntax prüfen.
  * Nach Abschluss dieses Moduls kann der Lernende: mit Text- und Suchwerkzeugen Protokolle auswerten.
  * Nach Abschluss dieses Moduls kann der Lernende: die Dateisystem-Hierarchie (FHS) für Betriebsaufgaben nutzen.
* **Voraussetzungen:** Module 01 bis 03; `setfacl`, `visudo`.

#### Tabelle „Lerneinheiten laut Lehrplan“
| Einheit | Inhalt | Stunden (UE) |
| :--- | :--- | :--- |
| 4.1 | Bash-Grundlagen | 1 |
| 4.2 | Dateisystem-Hierarchie | 1 |
| 4.3 | Datei- und Verzeichnisbefehle | 1 |
| 4.4 | Textwerkzeuge: grep, sed, awk, sort | 1.5 |
| 4.5 | Benutzer und Gruppen | 1 |
| 4.6 | POSIX-Rechte und ACLs | 1.5 |
| 4.7 | sudo-Konzept | 1 |
| 4.8 | Fehlersuche der Shell: Pfade, Rechte, Umgebung | 1 |

*Summe der Einheiten: 9 UE.*

#### Praxisaufgaben (Hands-on Lab)

1. **Rechte:** Setze Rechte und lies sie in beiden Schreibweisen.
2. **ACL:** Gib einem zweiten Benutzer Leserecht, ohne die Gruppe zu ändern.
3. **sudo-Regel:** Prüfe eine gültige und eine fehlerhafte sudo-Regel.
4. **Textwerkzeuge:** Werte ein Beispielprotokoll aus.
5. **Suche:** Finde Dateien nach Rechten und Alter.

Die ausgearbeitete Übung mit Schritten steht in `04-administration-shell-und-dateisystem/04.1-administration-shell-und-dateisystem.md`.

#### Kontrollfragen
1. Wie liest man `640` und `rw-r-----`?
2. Wozu dienen ACLs?
3. Warum prüft man sudo-Dateien mit `visudo`?
4. Wofür stehen `/etc`, `/var` und `/srv`?

---

### Modul 5: systemd, Dienste und Prozessverwaltung
* **Priorität:** 1
* **Zeitaufwand:** 9 UE
* **Überprüfbare Lernziele:**
  * Nach Abschluss dieses Moduls kann der Lernende: eine Service- und eine Timer-Unit schreiben und mit `systemd-analyze verify` prüfen.
  * Nach Abschluss dieses Moduls kann der Lernende: zeitangaben für Timer mit `systemd-analyze calendar` überprüfen.
  * Nach Abschluss dieses Moduls kann der Lernende: die Absicherung einer Unit (`systemd-analyze security`) vorher und nachher vergleichen.
  * Nach Abschluss dieses Moduls kann der Lernende: prozesse beobachten und mit Priorität starten.
* **Voraussetzungen:** Module 01 bis 04; `systemd-analyze` (systemd 255 im Übungssystem).

#### Tabelle „Lerneinheiten laut Lehrplan“
| Einheit | Inhalt | Stunden (UE) |
| :--- | :--- | :--- |
| 5.1 | systemd-Units: Aufbau und Arten | 1.5 |
| 5.2 | Services und Targets | 1 |
| 5.3 | Protokolle mit `journalctl` | 1 |
| 5.4 | Prozessverwaltung | 1 |
| 5.5 | Timer statt Cron | 1 |
| 5.6 | Abhängigkeiten und Reihenfolge | 1 |
| 5.7 | Absicherung von Diensten | 1 |
| 5.8 | Fehlersuche: Start schlägt fehl, Abhängigkeitsschleifen | 1.5 |

*Summe der Einheiten: 9 UE.*

#### Praxisaufgaben (Hands-on Lab)

1. **Service-Unit:** Schreibe und prüfe eine Unit.
2. **Fehlerbild:** Prüfe eine Unit mit nicht vorhandenem Programm.
3. **Timer:** Prüfe einen Timer und seine Zeitangabe.
4. **Absicherung:** Vergleiche Exposure vorher und nachher.
5. **Prozesse:** Starte einen Prozess mit niedriger Priorität.
6. **Verwaltungsbefehle:** Ordne `systemctl` und `journalctl` zu (nicht ausgeführt).

Die ausgearbeitete Übung mit Schritten steht in `05-systemd-dienste-und-prozesse/05.1-systemd-dienste-und-prozesse.md`.

#### Kontrollfragen
1. Wie ist eine Unit-Datei aufgebaut?
2. Worin unterscheidet sich ein Timer von Cron?
3. Was misst `systemd-analyze security`?
4. Wie liest man das Journal eines Dienstes?

---

### Modul 6: Netzwerk, Firewall und Fernzugriff
* **Priorität:** 1
* **Zeitaufwand:** 9 UE
* **Überprüfbare Lernziele:**
  * Nach Abschluss dieses Moduls kann der Lernende: eine NetworkManager-Verbindungsdatei (Keyfile) schreiben und prüfen.
  * Nach Abschluss dieses Moduls kann der Lernende: sSH-Dienstkonfiguration mit `sshd -T` auswerten und härten.
  * Nach Abschluss dieses Moduls kann der Lernende: eine firewalld-Zonendatei (XML) lesen und die gleiche Wirkung als nftables-Regeln prüfen.
  * Nach Abschluss dieses Moduls kann der Lernende: offene Dienste mit `ss` anzeigen.
* **Voraussetzungen:** Module 01 bis 05; `sshd`, `nft`, `ss`.

#### Tabelle „Lerneinheiten laut Lehrplan“
| Einheit | Inhalt | Stunden (UE) |
| :--- | :--- | :--- |
| 6.1 | NetworkManager und Verbindungsprofile | 1.5 |
| 6.2 | IP-Konfiguration: Adresse, Gateway, DNS | 1 |
| 6.3 | Rechnername und Namensauflösung | 1 |
| 6.4 | SSH-Betrieb: Schlüssel, Konfiguration | 1 |
| 6.5 | SSH-Härtung | 1 |
| 6.6 | firewalld: Zonen, Dienste, Ports | 1.5 |
| 6.7 | nftables im Hintergrund | 1 |
| 6.8 | Netzwerk-Fehlersuche: `ip`, `ss`, Protokolle | 1 |

*Summe der Einheiten: 9 UE.*

#### Praxisaufgaben (Hands-on Lab)

1. **Verbindungsdatei:** Schreibe ein Keyfile und prüfe es.
2. **SSH härten:** Prüfe eine SSH-Konfiguration auf Härtungsregeln.
3. **Zonendatei:** Lies die Dienste aus einer firewalld-Zone.
4. **nftables-Entsprechung:** Prüfe eine gleichwertige Regel mit `nft -c`.
5. **Offene Dienste:** Zeige lauschende Ports.
6. **firewalld-Befehle:** Ordne Befehle zu (nicht ausgeführt).

Die ausgearbeitete Übung mit Schritten steht in `06-netzwerk-firewall-und-fernzugriff/06.1-netzwerk-firewall-und-fernzugriff.md`.

#### Kontrollfragen
1. Wie unterscheiden sich firewalld-Zonen und Dienste?
2. Was zeigt `sshd -T`, was die Datei nicht zeigt?
3. Welche SSH-Härtungsregeln sind üblich?
4. Warum prüft man Firewallregeln, bevor man sie lädt?

---

### Modul 7: Storage, Dateisysteme und Sicherung
* **Priorität:** 1
* **Zeitaufwand:** 9 UE
* **Überprüfbare Lernziele:**
  * Nach Abschluss dieses Moduls kann der Lernende: ein XFS-Dateisystem auf einer Image-Datei anlegen, einhängen und untersuchen.
  * Nach Abschluss dieses Moduls kann der Lernende: eine fstab-Zeile schreiben und mit `findmnt --verify` prüfen.
  * Nach Abschluss dieses Moduls kann der Lernende: lVM-Metadaten (Physical Volume, Volume Group) anlegen.
  * Nach Abschluss dieses Moduls kann der Lernende: eine Auslagerungsdatei vorbereiten.
  * Nach Abschluss dieses Moduls kann der Lernende: eine Sicherung mit `rsync` anlegen und die Wiederherstellung prüfen.
* **Voraussetzungen:** Module 01 bis 06; Administratorrechte für `mount` mit Loop-Geräten.

#### Tabelle „Lerneinheiten laut Lehrplan“
| Einheit | Inhalt | Stunden (UE) |
| :--- | :--- | :--- |
| 7.1 | Block-Geräte und Partitionen | 1 |
| 7.2 | XFS und ext4 | 1 |
| 7.3 | Einhängen und fstab | 1.5 |
| 7.4 | LVM-Verwaltung | 1.5 |
| 7.5 | Swap | 1 |
| 7.6 | RAID im Überblick | 1 |
| 7.7 | Sicherung mit rsync und Abbildern | 1 |
| 7.8 | Fehlersuche: voll, fehlerhaft, nicht einhängbar | 1 |

*Summe der Einheiten: 9 UE.*

#### Praxisaufgaben (Hands-on Lab)

1. **XFS anlegen und einhängen:** Lege eine XFS-Image-Datei an.
2. **Dateisystem untersuchen:** Lies Größe und Eigenschaften.
3. **fstab prüfen:** Prüfe eine Tabelle mit einem Fehler.
4. **LVM-Metadaten:** Lege PV und VG an.
5. **Swap-Datei:** Bereite Swap vor.
6. **Sicherung und Wiederherstellung:** Sichere mit `rsync` und prüfe.

Die ausgearbeitete Übung mit Schritten steht in `07-storage-dateisysteme-und-sicherung/07.1-storage-dateisysteme-und-sicherung.md`.

#### Kontrollfragen
1. Warum prüft man fstab mit `findmnt --verify`?
2. Wie hängen PV, VG und LV zusammen?
3. Warum testet man die Wiederherstellung?
4. Was bewirkt `rsync -an`?

---

### Modul 8: Sicherheit, SELinux und Compliance
* **Priorität:** 1
* **Zeitaufwand:** 9 UE
* **Überprüfbare Lernziele:**
  * Nach Abschluss dieses Moduls kann der Lernende: sELinux-Modi und Kontexte erklären und eine AVC-Meldung lesen.
  * Nach Abschluss dieses Moduls kann der Lernende: typische SELinux-Fehlerbilder (falscher Dateikontext) erkennen.
  * Nach Abschluss dieses Moduls kann der Lernende: eine einfache Konfigurationsprüfung (Baseline) selbst bauen.
  * Nach Abschluss dieses Moduls kann der Lernende: eine fail2ban-Filterregel mit `fail2ban-regex` testen.
* **Voraussetzungen:** Module 01 bis 07.

#### Tabelle „Lerneinheiten laut Lehrplan“
| Einheit | Inhalt | Stunden (UE) |
| :--- | :--- | :--- |
| 8.1 | SELinux-Grundlagen: Zweck, Funktionsweise | 1 |
| 8.2 | SELinux-Modi | 1 |
| 8.3 | Kontexte und Labels | 1.5 |
| 8.4 | Auditd und Auditprotokoll | 1 |
| 8.5 | OpenSCAP und Sicherheitsprofile | 1 |
| 8.6 | SSH- und sudo-Härtung | 1 |
| 8.7 | Schwachstellenmanagement und fail2ban | 1 |
| 8.8 | Fehlersuche der Sicherheit: Zugriff verweigert | 1.5 |

*Summe der Einheiten: 9 UE.*

#### Praxisaufgaben (Hands-on Lab)

1. **Zustand:** Prüfe den SELinux-Zustand des Übungssystems.
2. **AVC lesen:** Werte zwei AVC-Meldungen aus.
3. **Befehle zuordnen:** Ordne SELinux-Befehle den Fehlerbildern zu (nicht ausgeführt).
4. **Baseline-Prüfung:** Prüfe eine Konfiguration gegen Sollwerte.
5. **fail2ban-Filter:** Teste eine Filterregel gegen ein Beispielprotokoll.

Die ausgearbeitete Übung mit Schritten steht in `08-sicherheit-selinux-und-compliance/08.1-sicherheit-selinux-und-compliance.md`.

#### Kontrollfragen
1. Was ist der Unterschied zwischen `enforcing` und `permissive`?
2. Wie liest man eine AVC-Meldung?
3. Mit welchen zwei Befehlen behebt man typische SELinux-Probleme (Kontext, Port)?
4. Wozu dient ein Filter in fail2ban?

---

### Modul 9: Serverrollen: Webserver, Zertifikate und Dienste
* **Priorität:** 1
* **Zeitaufwand:** 9 UE
* **Überprüfbare Lernziele:**
  * Nach Abschluss dieses Moduls kann der Lernende: einen Webserver mit eigener Konfiguration prüfen und privat starten.
  * Nach Abschluss dieses Moduls kann der Lernende: ein selbstsigniertes Zertifikat erzeugen und lesen.
  * Nach Abschluss dieses Moduls kann der Lernende: den Dienst per HTTPS abfragen und Antwortköpfe auswerten.
  * Nach Abschluss dieses Moduls kann der Lernende: zugriffsprotokolle auswerten.
* **Voraussetzungen:** Module 01 bis 08; `nginx`, `openssl`, `curl` im Übungssystem.

#### Tabelle „Lerneinheiten laut Lehrplan“
| Einheit | Inhalt | Stunden (UE) |
| :--- | :--- | :--- |
| 9.1 | Serverrollen im Überblick | 1 |
| 9.2 | Webserver: httpd und nginx | 1.5 |
| 9.3 | TLS und Zertifikate | 1.5 |
| 9.4 | Dateidienste: Samba und NFS | 1 |
| 9.5 | Datenbankdienste im Überblick | 1 |
| 9.6 | Namens- und Zeitdienste | 1 |
| 9.7 | Protokolle und Betrieb | 1 |
| 9.8 | Fehlersuche: Port, Rechte, SELinux, Zertifikat | 1 |

*Summe der Einheiten: 9 UE.*

#### Praxisaufgaben (Hands-on Lab)

1. **Zertifikat erzeugen:** Erzeuge Schlüssel und Zertifikat.
2. **Zertifikat lesen:** Lies Namen und Gültigkeit.
3. **Konfiguration prüfen:** Prüfe die nginx-Konfiguration.
4. **Dienst starten und abfragen:** Starte privat und frage per HTTPS ab.
5. **Protokoll auswerten:** Werte das Zugriffsprotokoll aus.
6. **RHEL-Entsprechung:** Ordne die Schritte für `httpd` zu (nicht ausgeführt).

Die ausgearbeitete Übung mit Schritten steht in `09-serverrollen-web-und-zertifikate/09.1-serverrollen-web-und-zertifikate.md`.

#### Kontrollfragen
1. Welche vier Schritte gehören zum Betrieb eines Dienstes?
2. Warum lehnt `curl` das selbstsignierte Zertifikat ab?
3. Was steht im SAN-Feld?
4. Welche Rolle spielt der SELinux-Kontext bei Webinhalten?

---

### Modul 10: Container, Virtualisierung und Cloud-Images
* **Priorität:** 2
* **Zeitaufwand:** 9 UE
* **Überprüfbare Lernziele:**
  * Nach Abschluss dieses Moduls kann der Lernende: podman und Buildah einordnen (daemonlos, rootless) und ihren Zustand prüfen.
  * Nach Abschluss dieses Moduls kann der Lernende: ein leeres Container-Image bauen und untersuchen.
  * Nach Abschluss dieses Moduls kann der Lernende: eine Image-Datei einer virtuellen Maschine anlegen und prüfen.
  * Nach Abschluss dieses Moduls kann der Lernende: eine Cloud-init-Konfiguration auf Schemafehler prüfen.
* **Voraussetzungen:** Module 01 bis 09; `podman`, `buildah`, `qemu-img`, `cloud-init`.

#### Tabelle „Lerneinheiten laut Lehrplan“
| Einheit | Inhalt | Stunden (UE) |
| :--- | :--- | :--- |
| 10.1 | Container-Grundlagen und Podman | 1.5 |
| 10.2 | Images und Containerfiles | 1.5 |
| 10.3 | Rootless-Container | 1 |
| 10.4 | KVM und libvirt | 1 |
| 10.5 | Virtuelle Festplatten | 1 |
| 10.6 | Cloud-Images und cloud-init | 1.5 |
| 10.7 | Cloud-Betrieb: Images pflegen | 1 |
| 10.8 | Fehlersuche: Container startet nicht, Image fehlt | 0.5 |

*Summe der Einheiten: 9 UE.*

#### Praxisaufgaben (Hands-on Lab)

1. **Podman prüfen:** Zeige Version und Speicherart.
2. **Leeres Image bauen:** Baue ein Image ohne Inhalt mit Buildah.
3. **Containerfile:** Schreibe ein Containerfile (nicht gebaut).
4. **VM-Image:** Lege ein qcow2-Image an.
5. **cloud-init prüfen:** Prüfe zwei Konfigurationen gegen das Schema.
6. **Virtualisierungsbefehle:** Ordne `virsh` zu (nicht ausgeführt).

Die ausgearbeitete Übung mit Schritten steht in `10-container-virtualisierung-und-cloud/10.1-container-virtualisierung-und-cloud.md`.

#### Kontrollfragen
1. Was unterscheidet Podman von einem Dienst-basierten Containerwerkzeug?
2. Wozu dient ein Containerfile?
3. Welche Formate nutzen virtuelle Festplatten?
4. Warum prüft man cloud-init-Dateien vor dem Start?

---

### Modul 11: Monitoring, Automation und Konfigurationsmanagement
* **Priorität:** 2
* **Zeitaufwand:** 9 UE
* **Überprüfbare Lernziele:**
  * Nach Abschluss dieses Moduls kann der Lernende: leistungsdaten mit `vmstat`, `iostat` und `sar` erheben und lesen.
  * Nach Abschluss dieses Moduls kann der Lernende: ein Ansible-Playbook lokal ausführen und die Idempotenz zeigen.
  * Nach Abschluss dieses Moduls kann der Lernende: messwerte im Prometheus-Textformat ausgeben.
  * Nach Abschluss dieses Moduls kann der Lernende: änderungen an Konfigurationsdateien mit `git` nachvollziehbar halten.
* **Voraussetzungen:** Module 01 bis 10; `ansible`, `git`, `sysstat`.

#### Tabelle „Lerneinheiten laut Lehrplan“
| Einheit | Inhalt | Stunden (UE) |
| :--- | :--- | :--- |
| 11.1 | Systemüberwachung: Grundwerte | 1 |
| 11.2 | Leistungswerkzeuge: vmstat, iostat, sar | 1.5 |
| 11.3 | Protokolle zentral sammeln | 1 |
| 11.4 | Alarmierung und Schwellwerte | 1 |
| 11.5 | Ansible-Grundlagen | 1.5 |
| 11.6 | Satellite und Ansible Automation Platform | 1 |
| 11.7 | Konfigurationen in Git | 1 |
| 11.8 | Fehlersuche: Leistungsengpässe | 1 |

*Summe der Einheiten: 9 UE.*

#### Praxisaufgaben (Hands-on Lab)

1. **Momentaufnahme:** Lies CPU, Speicher und Datenträger.
2. **Playbook:** Schreibe und führe ein lokales Playbook aus.
3. **Idempotenz:** Führe es ein zweites Mal aus.
4. **Messwerte ausgeben:** Erzeuge Prometheus-Textformat.
5. **Änderungsnachweis:** Halte eine Konfiguration in git.
6. **Satellite und Plattform:** Ordne zu (nicht ausgeführt).

Die ausgearbeitete Übung mit Schritten steht in `11-monitoring-automation-und-konfigurationsmanagement/11.1-monitoring-automation-und-konfigurationsmanagement.md`.

#### Kontrollfragen
1. Was heißt Idempotenz?
2. Wozu dient `--check --diff` bei Ansible?
3. Welche Spalten von `vmstat` zeigen CPU-Belastung?
4. Warum gehören Konfigurationsdateien in ein Versionsverwaltungssystem?

---

### Modul 12: Migration, Betriebsmodell, Kosten und Roadmap
* **Priorität:** 2
* **Zeitaufwand:** 9 UE
* **Überprüfbare Lernziele:**
  * Nach Abschluss dieses Moduls kann der Lernende: zwei Paketlisten vergleichen und Abweichungen für eine Migration finden.
  * Nach Abschluss dieses Moduls kann der Lernende: ein Upgrade-Vorgehen (In-Place gegen Neuaufbau) abwägen.
  * Nach Abschluss dieses Moduls kann der Lernende: einen Kostenvergleich mit erfundenen Preisen rechnen.
  * Nach Abschluss dieses Moduls kann der Lernende: eine Sicherung wiederherstellen und die Prüfsummen vergleichen.
  * Nach Abschluss dieses Moduls kann der Lernende: einen 30-60-90-Tage-Plan schreiben.
* **Voraussetzungen:** Module 01 bis 11.

#### Tabelle „Lerneinheiten laut Lehrplan“
| Einheit | Inhalt | Stunden (UE) |
| :--- | :--- | :--- |
| 12.1 | Upgrade-Wege und Planung | 1 |
| 12.2 | In-Place-Upgrade mit Leapp | 1.5 |
| 12.3 | Wechsel zwischen Derivaten | 1 |
| 12.4 | Betriebsmodell und Verantwortung | 1 |
| 12.5 | Kostenmodelle | 1 |
| 12.6 | Sicherung und Wiederherstellung | 1 |
| 12.7 | Dokumentation und Übergabe | 1 |
| 12.8 | Roadmap und nächste Schritte | 1.5 |

*Summe der Einheiten: 9 UE.*

#### Praxisaufgaben (Hands-on Lab)

1. **Paketlisten vergleichen:** Vergleiche Alt- und Neusystem.
2. **Upgrade-Befehle:** Ordne den Ablauf zu (nicht ausgeführt).
3. **Kostenrechnung:** Rechne drei Varianten über fünf Jahre.
4. **Wiederherstellungstest:** Sichere, zerstöre und stelle wieder her.
5. **Plan:** Schreibe einen 30-60-90-Tage-Plan.

Die ausgearbeitete Übung mit Schritten steht in `12-migration-betrieb-kosten-und-roadmap/12.1-migration-betrieb-kosten-und-roadmap.md`.

#### Kontrollfragen
1. Wann ist ein Neuaufbau besser als ein In-Place-Upgrade?
2. Was gehört in eine ehrliche Kostenrechnung?
3. Warum testet man die Wiederherstellung vor der Migration?
4. Welche Inhalte hat ein 30-60-90-Tage-Plan?

---
