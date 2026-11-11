# Modul 10 - Security, Hardening und Compliance-Basics

> **Hinweis zu diesem Kapitel:** Das ist das Kapitel des Skripts „Linux Essentials – Lernmodule“, aus der LaTeX-Quelle in Markdown umgewandelt (Text und Listings unverändert, farbige Boxen als Zitatblöcke mit fettem Titel, Aufgaben und Lösungen als fortlaufend nummerierte Absätze). Laut Skript wurden die Beispiele, soweit es in einer Testumgebung möglich war, auf einem Ubuntu-24.04-System mit Bash ausprobiert; systemabhängige Ausgaben (Datum, Benutzernamen, Kernelversionen) sind Beispielausgaben. Für dieses Repository wurden die Listings **nicht erneut ausgeführt**. Befehle, die Daten löschen oder Systembereiche verändern, sind im Text gekennzeichnet; führen Sie sie nur in einer Übungsumgebung (zum Beispiel einer virtuellen Maschine) aus. Übersicht zum Modul: [README](README.md).

**Geplante Dauer:** 8 Stunden, **Priorität:** 1 (1 = höchste)

Sicherheit entsteht nicht durch ein einzelnes Werkzeug, sondern durch viele kleine, konsequent umgesetzte Entscheidungen. Dieses Modul bündelt, was ein Linux-Administrator auf Einsteigerniveau für den sicheren Betrieb wissen muss: die Grundprinzipien hinter jeder Schutzmaßnahme, saubere Benutzerverwaltung, gehärtete Dateirechte, einen abgesicherten SSH-Zugang, eine Firewall, die Auswertung von Protokollen, die Einordnung von Richtlinien und Standards sowie den Umgang mit Geheimnissen und personenbezogenen Daten. Die Rechtegrundlagen aus Modul 5 und die Netzwerkgrundlagen aus Modul 9 werden vorausgesetzt.

## Lerneinheiten dieses Moduls

| **Nr.** | **Lerneinheit**                            | **Dauer (h)** | **Prio** |
|--------:|:-------------------------------------------|--------------:|---------:|
|    10.1 | Security-Grundprinzipien                   |             1 |        1 |
|    10.2 | Sichere Benutzerverwaltung                 |             1 |        1 |
|    10.3 | Datei- und Verzeichnis-Hardening           |             1 |        1 |
|    10.4 | SSH-Hardening Basics                       |             1 |        1 |
|    10.5 | Firewall Grundlagen                        |             1 |        1 |
|    10.6 | Logging und Audit Basics                   |             1 |        1 |
|    10.7 | Compliance und Standards                   |             1 |        1 |
|    10.8 | Datenschutz und Geheimnisse                |             1 |        1 |
|         | **Summe der Lerneinheiten**                |         **8** |          |
|         | **Dauer laut Blatt „Lehrplan in Modulen“** |         **8** |          |

Die Stundensumme stimmt mit dem Modulblatt überein. **Wichtiger Hinweis:** Härtungsmaßnahmen können einen Zugang aussperren (SSH, Firewall) oder Dienste beeinträchtigen. Üben Sie ausschließlich in einer virtuellen Maschine mit Snapshot und halten Sie stets eine zweite, bereits geöffnete Verbindung oder die Hypervisor-Konsole bereit.

## 10.1 Security-Grundprinzipien

Informationssicherheit verfolgt drei klassische Schutzziele, die man als *CIA-Dreieck* zusammenfasst: **Vertraulichkeit** (Confidentiality: nur Berechtigte sehen die Daten), **Integrität** (Integrity: Daten werden nicht unbemerkt verändert) und **Verfügbarkeit** (Availability: Systeme und Daten stehen bereit, wenn man sie braucht). Jede Sicherheitsmaßnahme dient mindestens einem dieser Ziele, und sie stehen teils im Spannungsverhältnis: Ein vollständig abgeschottetes System ist vertraulich, aber nicht verfügbar. Sicherheit bedeutet deshalb, Risiken zu bewerten, also zu fragen, was passieren kann, wie wahrscheinlich es ist und wie schwer der Schaden wäre, und die Maßnahmen daran auszurichten.

Vier Prinzipien tragen die Praxis. **Least Privilege** (geringste Rechte): Jeder Benutzer und jeder Dienst erhält nur die Rechte, die er für seine Aufgabe braucht (Abschnitt 5.8). **Defense in Depth** (gestaffelte Verteidigung): Man verlässt sich nie auf eine einzige Barriere, sondern schichtet mehrere, etwa Firewall, Authentifizierung, Dateirechte und Protokollierung, sodass der Ausfall einer Schicht nicht zum Totalschaden führt. **Angriffsfläche verkleinern**: Was nicht installiert ist, nicht läuft und nicht erreichbar ist, kann nicht angegriffen werden. Deshalb deinstalliert oder deaktiviert man unnötige Pakete und Dienste. **Aktuell bleiben**: Die meisten erfolgreichen Angriffe nutzen bekannte Schwachstellen, für die längst ein Update existiert (Modul 7).

Ein weiterer Gedanke betrifft *Standardkonfigurationen*. Software wird mit Voreinstellungen ausgeliefert, die auf Bequemlichkeit und breite Kompatibilität zielen, nicht auf maximale Sicherheit: Standardpasswörter, offene Ports, ausführliche Fehlermeldungen. Wer ein System unverändert ins Netz stellt, übernimmt diese Risiken. *Härtung* (Hardening) bezeichnet die systematische Anpassung an einen sicheren Zustand. Sie ist nie „fertig“, sondern ein Prozess aus Prüfen, Anpassen, Dokumentieren und erneutem Prüfen.

Einen ersten Eindruck vom Zustand eines Systems liefert eine kleine Bestandsaufnahme. Das folgende Skript sammelt auf einen Blick, was die Angriffsfläche ausmacht: lauschende Netzwerkdienste, Konten mit UID 0, SUID-Programme und anstehende Updates. Es verändert nichts und kann gefahrlos ausgeführt werden.

```bash
#!/bin/bash
# sicherheits-check.sh - schnelle, lesende Bestandsaufnahme
echo "== Lauschende Dienste (TCP/UDP) =="
ss -tulpn 2>/dev/null | head -n 15

echo "== Konten mit UID 0 (sollte nur root sein) =="
awk -F: '$3 == 0 {print $1}' /etc/passwd

echo "== Anzahl SUID-Programme =="
find / -xdev -perm -4000 -type f 2>/dev/null | wc -l

echo "== Weltweit beschreibbare Dateien (Auszug) =="
find /etc /usr /var -xdev -type f -perm -0002 2>/dev/null | head -n 5

echo "== Ausstehende Updates (Debian/Ubuntu) =="
if command -v apt >/dev/null 2>&1; then
    apt list --upgradable 2>/dev/null | tail -n +2 | wc -l
else
    echo "apt nicht vorhanden"
fi
```

Der erste Block listet mit `ss -tulpn` alle lauschenden TCP- und UDP-Sockets samt Prozess (die Prozessnamen sieht man nur mit Administratorrechten); jeder offene Port ist eine mögliche Tür. Der zweite Block sucht Konten mit UID 0: Es darf nur `root` erscheinen, jedes weitere Konto wäre ein zweiter Administrator. Der dritte Block zählt SUID-Programme (Abschnitt 5.7); wächst die Zahl unerklärt, ist das ein Warnsignal. Der vierte Block findet Dateien, die jeder beschreiben darf; in Systemverzeichnissen ist das fast immer ein Fehler. Der letzte Block zählt die verfügbaren Updates (die erste Zeile der Ausgabe von `apt list` ist eine Überschrift, deshalb `tail -n +2`). Auf dem Testsystem für dieses Skript gab es keine Funde bei weltweit beschreibbaren Systemdateien und nur `root` mit UID 0.

### Typische Fehler und Stolperfallen.

Falsch ist die Haltung „Wir sind zu klein, uns greift niemand an“: Automatisierte Scans durchsuchen das Internet ununterbrochen nach angreifbaren Systemen, die Größe spielt keine Rolle. Falsch ist auch, Sicherheit nur an ein Produkt zu delegieren („wir haben eine Firewall“). Richtig ist die Kombination mehrerer Schichten. Ein weiterer Fehler ist, Härtung einmalig durchzuführen und nie zu prüfen: Konfigurationen driften, Pakete werden nachinstalliert, Ausnahmen bleiben bestehen. Und: Sicherheitsmaßnahmen ohne Dokumentation sind später nicht nachvollziehbar.

### Praxisbezug.

In jedem Projekt beginnt die Härtung mit denselben Fragen: Welche Dienste müssen wirklich laufen? Wer braucht Zugriff, von wo und wie lange? Wie erkenne ich einen Einbruch? Wie stelle ich den Zustand wieder her? Die folgenden Abschnitte beantworten diese Fragen Schritt für Schritt.

> **Merke**
>
> Schutzziele: Vertraulichkeit, Integrität, Verfügbarkeit. Prinzipien: Least Privilege, Defense in Depth, Angriffsfläche klein halten, aktuell bleiben. Standardkonfigurationen sind nicht automatisch sicher; Härtung ist ein fortlaufender Prozess.

## 10.2 Sichere Benutzerverwaltung

Konten sind das häufigste Einfallstor. Gestohlene oder erratene Passwörter, vergessene Konten ehemaliger Mitarbeiter und zu großzügig vergebene Administratorrechte führen regelmäßig zu Vorfällen. Die Grundlagen (Konten, Gruppen, Shadow-Datei, sudo) kennen Sie aus Modul 5; hier steht die Absicherung im Vordergrund.

Zu einer *starken Passwortrichtlinie* gehören Länge, Zufälligkeit und Einzigartigkeit. Nach aktueller Fachmeinung ist die Länge wichtiger als erzwungene Sonderzeichen: Eine lange Passphrase aus mehreren Wörtern ist gut merkbar und schwer zu erraten. Unter Linux setzt man Mindestlänge und Komplexität über das PAM-Modul `pam_pwquality` durch (Konfiguration in `/etc/security/pwquality.conf`) und das Ablaufverhalten mit `chage` und `/etc/login.defs` (Abschnitt 5.3). Wo möglich, verzichtet man bei Administratoren ganz auf Passwörter und nutzt Schlüssel mit Mehrfaktor-Authentifizierung. Gegen das Durchprobieren von Passwörtern sperrt das Modul `pam_faillock` nach mehreren Fehlversuchen ein Konto vorübergehend; seine Einstellungen stehen etwa in `/etc/security/faillock.conf`.

Ebenso wichtig ist die *Hygiene der Konten*: Konten ehemaliger Mitarbeiter sperren und später entfernen, Konten für Dienste ohne Login-Shell anlegen, keine gemeinsam genutzten Konten, die Mitgliedschaft in privilegierten Gruppen (`sudo`, `wheel`, `docker`, `adm`) regelmäßig prüfen und `sudo` eng fassen (Abschnitt 5.8). Das Konto `root` bekommt idealerweise keine direkte Fernanmeldung (Abschnitt 10.4).

Das folgende Skript prüft einige dieser Punkte automatisch. Es liest nur und zeigt Auffälligkeiten an; für `/etc/shadow` sind Administratorrechte nötig.

```bash
#!/bin/bash
# konten-pruefen.sh - Konten-Hygiene, nur lesend
echo "== Konten mit UID 0 =="
awk -F: '$3 == 0 {print $1}' /etc/passwd

echo "== Konten mit LEEREM Passwort-Feld (kritisch) =="
sudo awk -F: '$2 == "" {print $1}' /etc/shadow

echo "== Normale Benutzer (UID >= 1000) mit Login-Shell =="
awk -F: '$3 >= 1000 && $3 < 65534 && $7 !~ /(nologin|false)$/ {print $1, $7}' /etc/passwd

echo "== Mitglieder privilegierter Gruppen =="
for g in sudo wheel adm docker; do
    getent group "$g" | awk -F: -v g="$g" 'NF && $4 != "" {print g ": " $4}'
done

echo "== Letzte Anmeldung der Benutzer (lastlog) =="
lastlog -t 90 2>/dev/null | head -n 10     # Anmeldungen der letzten 90 Tage
lastlog -b 90 2>/dev/null | head -n 10     # aelter als 90 Tage bzw. nie angemeldet
```

Die ersten beiden Blöcke prüfen die kritischsten Fehler: ein zweites Konto mit UID 0 und Konten ohne Passwort-Hash (das Feld ist leer, das Konto wäre ohne Passwort nutzbar). Der dritte Block listet reguläre Benutzer, die sich anmelden können; jeder Eintrag sollte einer realen, aktiven Person entsprechen. Die Schleife durchsucht privilegierte Gruppen: `getent group` liefert die Zeile, `awk -v g="$g"` übergibt den Gruppennamen, und es werden nur Gruppen mit Mitgliedern angezeigt. `lastlog -t 90` listet Konten mit einer Anmeldung in den letzten 90 Tagen, `lastlog -b 90` dagegen Konten, deren letzte Anmeldung länger zurückliegt oder die sich nie angemeldet haben (dort steht „Never logged in“); Konten mit langer Inaktivität sind Kandidaten zum Sperren. Dienstkonten erscheinen ebenfalls als „nie angemeldet“ und gehören nicht dazu. Ergänzend zeigt `passwd -S benutzer` den Status eines Kontos, `sudo passwd -l benutzer` sperrt es und `sudo chage -E 0 benutzer` lässt es ablaufen.

### Typische Fehler und Stolperfallen.

Falsch: Standardkonten oder Testkonten mit schwachen Passwörtern (`test`, `admin`) auf einem Server zu lassen; sie werden in Angriffsprotokollen ständig durchprobiert. Falsch: `NOPASSWD: ALL` in `sudoers` für ganze Gruppen. Falsch: Passwörter in Skripten oder Chat-Verläufen weitergeben. Richtig: persönliche Konten, Schlüssel für Automatisierung mit begrenzten Befehlen und regelmäßige Überprüfung. Ein Stolperstein bei `passwd -l`: Die Sperre verhindert nur die Passwortanmeldung, nicht die Anmeldung mit SSH-Schlüssel (Abschnitt 5.3).

### Praxisbezug.

Beim Austritt eines Mitarbeiters läuft ein Standardprozess ab: Konto sperren, Schlüssel aus `authorized_keys` entfernen, Dateien sichern, Gruppenmitgliedschaften entfernen, später das Konto löschen. Bei Audits ist der Nachweis einer regelmäßigen Kontenprüfung eine der häufigsten Anforderungen.

## 10.3 Datei- und Verzeichnis-Hardening

Dateirechte sind die zweite Verteidigungslinie, sobald ein Angreifer oder ein fehlerhaftes Programm Zugriff auf das System erhält. Das Ziel der Härtung ist, dass sensible Dateien nur von den wenigen berechtigten Konten gelesen werden können und dass es keine Orte gibt, an denen jeder beliebig schreiben oder Programme ausführen kann. Die Rechtegrundlagen stehen in Modul 5; hier folgen die Prüfungen und Maßnahmen.

Zu den sensiblen Dateien gehören `/etc/shadow` (üblicherweise `640`, Eigentümer `root`, Gruppe `shadow`), private SSH-Schlüssel (`600`), das Verzeichnis `~/.ssh` (`700`) mit der Datei `authorized_keys` (`600`), Konfigurationsdateien mit Zugangsdaten (`640` oder `600`) und Sicherungen. Als Prüfmaßstab dienen vier Muster: *weltweit beschreibbare* Dateien und Verzeichnisse (außer solche mit Sticky Bit wie `/tmp`), Dateien *ohne gültigen Eigentümer oder Gruppe* (oft Reste gelöschter Konten), unerwartete *SUID- und SGID-Programme* und Dateien mit zu offenen Rechten in Home-Verzeichnissen.

Für Verzeichnisse, die jeder beschreiben darf, gibt es Härtung über *Mountoptionen* in `/etc/fstab` (Abschnitt 4.5): `nosuid` ignoriert SUID-Bits, `nodev` verbietet Gerätedateien und `noexec` verhindert das Ausführen von Programmen. Für `/tmp` ist die Kombination aller drei üblich, damit ein hochgeladenes Programm dort nicht gestartet werden kann. Eine zusätzliche Schicht bieten Dateiattribute: `chattr +i datei` macht eine Datei *unveränderlich* (immutable), sodass selbst `root` sie weder ändern noch löschen kann, bis das Attribut mit `chattr -i` entfernt wird; `lsattr` zeigt die Attribute. Für feinere Rechte als Eigentümer, Gruppe und andere gibt es *Access Control Lists* (ACL) mit `setfacl` und `getfacl`.

```bash
# 1. Sensible Dateien kontrollieren
stat -c '%a %U:%G %n' /etc/shadow /etc/passwd /etc/group
ls -ld ~/.ssh ~/.ssh/authorized_keys 2>/dev/null

# 2. Weltweit beschreibbare Dateien in Systemverzeichnissen
sudo find /etc /usr /var /opt -xdev -type f -perm -0002 2>/dev/null

# 3. Weltweit beschreibbare Verzeichnisse OHNE Sticky Bit
sudo find / -xdev -type d -perm -0002 ! -perm -1000 2>/dev/null

# 4. Dateien ohne Eigentuemer oder Gruppe
sudo find / -xdev \( -nouser -o -nogroup \) 2>/dev/null

# 5. SUID-/SGID-Programme als Liste sichern und spaeter vergleichen
sudo find / -xdev \( -perm -4000 -o -perm -2000 \) -type f 2>/dev/null | sort > suid-basis.txt
wc -l suid-basis.txt
```

Der erste Block zeigt Oktalrechte, Eigentümer und Gruppe der wichtigsten Dateien; `stat -c` formatiert die Ausgabe (`%a` Oktalrechte, `%U:%G` Eigentümer und Gruppe). Der zweite Block sucht Dateien mit gesetztem Schreibrecht für „andere“ (`-perm -0002`; das Minus bedeutet: dieses Bit muss gesetzt sein). Der dritte findet Verzeichnisse, die jeder beschreiben darf, aber ohne Sticky Bit (`! -perm -1000`); dort könnten Benutzer gegenseitig Dateien löschen. Der vierte sucht „verwaiste“ Dateien, deren UID oder GID keinem Konto mehr entspricht. Der fünfte speichert eine sortierte Liste aller SUID- und SGID-Dateien als Referenz; ein späterer Vergleich mit `diff` zeigt, was neu hinzugekommen ist. Mit `-xdev` bleibt `find` im jeweiligen Dateisystem und durchläuft keine virtuellen Systeme wie `/proc`.

Eine Härtungszeile in `/etc/fstab` für ein eigenes `/tmp`-Dateisystem sieht so aus (Beispiel, vor dem Einsatz mit Snapshot testen):

```text
tmpfs   /tmp   tmpfs   defaults,nosuid,nodev,noexec,size=1G   0   0
```

Beachten Sie, dass `noexec` auf `/tmp` manche Installationsprogramme stört, die temporär Skripte dort ablegen; solche Ausnahmen müssen bewusst entschieden werden.

### Typische Fehler und Stolperfallen.

Falsch: `chmod -R 777 /var/www`, um ein Rechteproblem „schnell“ zu lösen. Richtig: Eigentümer und Gruppe korrekt setzen (`chown`), Dateien `644` und Verzeichnisse `755` vergeben, nur Upload-Verzeichnisse beschreibbar machen und dort Programmausführung verbieten. Falsch: eine Suche mit `find /` ohne `-xdev` wochenlang durch Netzlaufwerke und `/proc` laufen zu lassen. Richtig: gezielt und mit `-xdev`. Ein dritter Stolperstein sind Dateien in `/tmp`, die vorhersehbare Namen haben und damit Angriffen durch Symlinks Vorschub leisten; Skripte sollten `mktemp` verwenden.

### Praxisbezug.

Die Ergebnisse dieser Prüfungen gehören in einen Basisbericht, der nach jeder größeren Änderung wiederholt und verglichen wird. Werkzeuge für automatisierte Prüfungen (Lynis, OpenSCAP) wenden dieselben Prinzipien in großem Umfang an. Bei Webservern ist das Verbot der Programmausführung in Upload-Verzeichnissen eine der wirksamsten Einzelmaßnahmen.

## 10.4 SSH-Hardening Basics

SSH (Secure Shell) ist der Standardweg für die Fernadministration von Linux-Servern. Das Protokoll verschlüsselt die Verbindung und authentifiziert sowohl den Server (über den *Host Key*) als auch den Benutzer. Wegen seiner Verbreitung ist SSH das meistangegriffene Ziel: Auf jedem Server mit öffentlicher Adresse finden Sie in den Protokollen ständig Anmeldeversuche. Grundlagen und Bedienung von SSH behandelt Abschnitt 9.7; hier geht es um die Absicherung des Servers.

Die wichtigsten Maßnahmen betreffen die Konfigurationsdatei `/etc/ssh/sshd_config` (Server) und Dateien unter `/etc/ssh/sshd_config.d/`, die in vielen Distributionen per `Include` eingebunden werden. **Anmeldung als root verhindern** (`PermitRootLogin no`): Das Konto `root` existiert auf jedem System, ein Angreifer muss also nur das Passwort erraten. **Passwort-Anmeldung abschalten** (`PasswordAuthentication no`) und nur Schlüssel zulassen (`PubkeyAuthentication yes`): Ein Schlüsselpaar ist praktisch nicht durch Probieren zu knacken. **Zugriff einschränken** mit `AllowUsers` oder `AllowGroups`, sodass nur benannte Konten sich anmelden dürfen. **Versuche begrenzen** mit `MaxAuthTries` und `LoginGraceTime`. Schließlich *nur unbedingt nötige Funktionen* aktivieren, etwa X11-Weiterleitung abschalten, wenn sie nicht gebraucht wird.

> **Ergänzung aus der Nachrecherche**
>
> Stand der Abfrage am 24.10.2026, Handbuchseite `sshd_config(5)` (Arch-Linux-Manpage-Server, Fassung des OpenSSH-Projekts): `PermitRootLogin` akzeptiert `yes`, `prohibit-password` (Standardwert), `forced-commands-only` und `no`; bei `prohibit-password` sind Passwort- und Tastatur-interaktive Anmeldung für `root` deaktiviert, Schlüsselanmeldung bleibt erlaubt. `PasswordAuthentication` und `PubkeyAuthentication` haben beide den Standardwert `yes`. `MaxAuthTries` beträgt standardmäßig 6, `LoginGraceTime` 120 Sekunden. `AllowUsers` schränkt die Anmeldung auf passende Benutzer ein; ohne Angabe darf jeder Benutzer. Der Standardwert `prohibit-password` bedeutet, dass der Passwortzugang für `root` bereits gesperrt ist, `PasswordAuthentication yes` für normale Benutzer aber standardmäßig offen bleibt. Distributionen können abweichende Voreinstellungen mitliefern; prüfen Sie die tatsächliche Konfiguration mit `sudo sshd -T`.

Das folgende Beispiel zeigt eine gehärtete Konfiguration als Ergänzungsdatei und den sicheren Ablauf der Umstellung. Das Wichtigste dabei: *Aussperren vermeiden*. Sie testen den Schlüssel, bevor Sie die Passwort-Anmeldung schließen, prüfen die Syntax und lassen eine bestehende Sitzung offen.

```bash
# --- Auf dem CLIENT: Schluessel erzeugen und installieren ---
ssh-keygen -t ed25519 -C "anna@arbeitsplatz"      # erzeugt ~/.ssh/id_ed25519(.pub)
ssh-copy-id anna@server                           # Public Key in authorized_keys eintragen
ssh anna@server                                   # Test: Anmeldung mit Schluessel?

# --- Auf dem SERVER: /etc/ssh/sshd_config.d/10-haertung.conf ---
PermitRootLogin no
PasswordAuthentication no
PubkeyAuthentication yes
AllowUsers anna ben
MaxAuthTries 3
LoginGraceTime 30
X11Forwarding no

# --- Pruefen und neu laden (bestehende Sitzung OFFEN lassen!) ---
sudo sshd -t                           # Syntaxpruefung, keine Ausgabe = OK
sudo sshd -T | grep -Ei 'permitrootlogin|passwordauthentication|allowusers'
sudo systemctl reload ssh              # Debian/Ubuntu (RHEL: sshd)
# In einem ZWEITEN Terminal neu anmelden und testen, erst dann die erste Sitzung schliessen
```

Der erste Block läuft auf Ihrem Arbeitsplatz: `ssh-keygen -t ed25519` erzeugt ein modernes Schlüsselpaar (privater Schlüssel in `~/.ssh/id_ed25519`, öffentlicher in `id_ed25519.pub`); schützen Sie den privaten Schlüssel mit einer Passphrase. `ssh-copy-id` trägt den öffentlichen Schlüssel auf dem Server ein. Erst wenn die Schlüsselanmeldung sicher klappt, wird der zweite Block aktiv. Die Konfigurationsdatei setzt die genannten Maßnahmen; `AllowUsers anna ben` lässt nur diese zwei Konten zu. `sshd -t` prüft die Syntax, `sshd -T` zeigt die *wirksame* Konfiguration (der Dienst heißt je nach Distribution `ssh` oder `sshd`, das Prüfprogramm heißt immer `sshd`). `systemctl reload` lädt die Konfiguration neu, ohne bestehende Verbindungen zu trennen. Der letzte Schritt ist der wichtigste: In einem zweiten Terminal melden Sie sich neu an. Funktioniert das, ist die Änderung sicher; sonst können Sie über die noch offene Sitzung zurückrollen.

### Typische Fehler und Stolperfallen.

Der klassische Fehler ist das Aussperren: `PasswordAuthentication no` setzen, ohne dass der Schlüssel funktioniert, und die Sitzung schließen. Dann hilft nur noch die Konsole des Hypervisors. Ein zweiter Fehler: Rechte im Home-Verzeichnis zu offen halten; SSH verweigert Schlüssel, wenn `~/.ssh` oder `authorized_keys` für andere schreibbar sind (Meldungen wie „bad ownership or modes“ im Protokoll). Ein dritter: den Port von 22 auf einen anderen Wert zu ändern und das für „Sicherheit“ zu halten; das verringert nur das Rauschen in den Protokollen, verhindert aber keinen gezielten Angriff. Und: Eine fehlerhafte `sshd_config` kann den Dienst beim Neustart verhindern; deshalb immer zuerst `sshd -t`. Falls Dateien in `sshd_config.d` von der Hauptdatei überschrieben werden, gilt bei SSH das *erste* gesetzte Vorkommen einer Option, nicht das letzte.

### Praxisbezug.

Auf Servern in der Cloud sind Schlüsselanmeldung und der Verzicht auf Passwörter Standard, oft über `cloud-init` vorkonfiguriert. Für zusätzlichen Schutz setzt man Werkzeuge wie `fail2ban` ein, die nach mehreren Fehlversuchen die Quelladresse temporär sperren, und beschränkt SSH auf Verwaltungsnetze oder VPN. Bastion-Hosts bündeln den administrativen Zugang an einer einzigen, gut überwachten Stelle.

## 10.5 Firewall Grundlagen

Eine *Firewall* steuert, welcher Netzwerkverkehr ein System erreichen darf. Auf Linux übernimmt diese Aufgabe der Kernel selbst über das Framework *Netfilter*; seine moderne Schnittstelle ist *nftables*, die ältere *iptables*. Direkt mit diesen Werkzeugen zu arbeiten ist mächtig, aber unübersichtlich. Deshalb setzen Distributionen *Frontends* obenauf: Ubuntu liefert **ufw** (Uncomplicated Firewall), Red Hat, Fedora und SUSE nutzen **firewalld**.

Das Grundprinzip einer Host-Firewall lautet: *Standardmäßig alles Eingehende blockieren, nur das gezielt freigeben, was gebraucht wird.* Man nennt das *Default Deny*. Eine Regel beschreibt Richtung (eingehend, ausgehend), Protokoll (TCP, UDP), Port und optional Quelladresse. Moderne Firewalls sind *zustandsbehaftet* (stateful): Sie merken sich bestehende Verbindungen, sodass die Antworten auf selbst aufgebaute Verbindungen automatisch zugelassen werden und nur neue, ungefragte Verbindungen den Regeln unterliegen. Die Firewall ersetzt nicht die Absicherung der Dienste, sondern ergänzt sie als eigene Schicht.

**ufw** ist laut der Ubuntu-Dokumentation das Standardwerkzeug dort und zunächst deaktiviert. Typische Befehle sind `ufw enable` und `ufw disable`, `ufw allow 22` zum Öffnen eines Ports, `ufw deny 22` zum Schließen, `ufw status` (auch `verbose` und `numbered`) zur Anzeige und `--dry-run`, um das Ergebnis ohne Anwendung zu sehen. Anwendungsprofile (`ufw app list`) nennen Portlisten für bekannte Dienste. **firewalld** arbeitet mit *Zonen*: Jede Schnittstelle gehört zu einer Zone mit einem Vertrauensniveau, und Dienste werden pro Zone erlaubt. firewalld kennt zwei Konfigurationen: die *Runtime* (sofort wirksam, geht beim Neustart verloren) und die *permanente* Konfiguration (mit `--permanent`, wirksam nach `--reload`).

```bash
# ---------- Ubuntu/Debian: ufw ----------
sudo ufw default deny incoming        # eingehend standardmaessig sperren
sudo ufw default allow outgoing       # ausgehend erlauben
sudo ufw allow 22/tcp                 # SSH ZUERST freigeben!
sudo ufw allow 443/tcp                # HTTPS
sudo ufw --dry-run enable             # zeigt, was passieren wuerde
sudo ufw enable                       # aktivieren
sudo ufw status numbered              # Regeln nummeriert
sudo ufw delete 2                     # Regel Nr. 2 loeschen

# ---------- RHEL/Fedora/SUSE: firewalld ----------
sudo firewall-cmd --state
sudo firewall-cmd --get-active-zones
sudo firewall-cmd --list-all
sudo firewall-cmd --permanent --add-service=https   # dauerhaft erlauben
sudo firewall-cmd --reload                          # permanent -> runtime
sudo firewall-cmd --permanent --remove-service=cockpit
```

Im ufw-Block setzen die `default`-Zeilen die Grundrichtlinie. `allow 22/tcp` erlaubt SSH; das gehört *vor* `enable`, sonst sperrt man sich bei einer SSH-Verbindung selbst aus (der Hinweis ist gängige Praxis; die abgerufene Ubuntu-Dokumentation nennt ihn nicht ausdrücklich). `--dry-run` zeigt die resultierenden Regeln, ohne sie anzuwenden. `status numbered` nummeriert Regeln, damit man sie gezielt mit `delete` entfernen kann. Der firewalld-Block prüft Zustand und aktive Zonen, listet die Konfiguration und erlaubt mit `--permanent --add-service=https` dauerhaft den Dienst `https`; erst `--reload` überträgt die permanente Konfiguration in den laufenden Betrieb. Beide Blöcke konnten auf dem Testsystem dieses Skripts nicht ausgeführt werden (dort fehlen die Werkzeuge); die Befehle und ihr Verhalten beruhen auf der Dokumentation der Hersteller.

### Typische Fehler und Stolperfallen.

Der häufigste Fehler ist, die Firewall per SSH zu aktivieren, ohne SSH vorher freizugeben. Richtig: zuerst die Regel für den eigenen Zugang, dann aktivieren, im Zweifel mit einem Zeitplan, der die Firewall nach wenigen Minuten wieder zurücksetzt (zum Beispiel `sudo sh -c 'sleep 300; ufw disable' &` als Notbremse während des Tests). Falsch: firewalld-Regeln nur in der Runtime anlegen und nach dem Neustart zu vermissen. Richtig: `--permanent` verwenden oder Runtime-Regeln mit `--runtime-to-permanent` sichern. Ein dritter Fehler: mehrere Firewall-Frontends gleichzeitig zu betreiben (etwa ufw und firewalld), die sich gegenseitig stören. Und: eine Firewall *ersetzt* nicht die Aktualisierung von Diensten.

### Praxisbezug.

In Rechenzentren und Cloud-Umgebungen ergänzen *Netzwerkfilter außerhalb des Servers* (Security Groups, Netzwerk-Firewalls) die Host-Firewall. Gute Praxis ist Defense in Depth: Beide Ebenen erlauben nur das Nötige. Bei Fehlersuche im Netzwerk (Modul 12) gehört die Frage „Blockiert die Firewall?“ zu den Standardprüfungen.

## 10.6 Logging und Audit Basics

Ohne Protokolle bleibt ein Einbruch unbemerkt und eine Störung unerklärlich. Linux protokolliert sicherheitsrelevante Ereignisse an mehreren Stellen. Auf Debian und Ubuntu landen Anmeldungen und `sudo`-Aufrufe in `/var/log/auth.log`, auf Red-Hat-Systemen in `/var/log/secure`. Zusätzlich führt `systemd` ein *Journal*, das man mit `journalctl` abfragt (die Bedienung erklärt Abschnitt 8.6). Die Dateien `/var/log/wtmp` und `/var/log/btmp` speichern erfolgreiche beziehungsweise fehlgeschlagene Anmeldungen; sie werden mit den Befehlen `last` und `lastb` gelesen.

Typische Einträge sind leicht zu lesen. Eine fehlgeschlagene SSH-Anmeldung heißt `Failed password for ... from IP port ...`, eine erfolgreiche Schlüsselanmeldung `Accepted publickey for benutzer from IP ...`, ein `sudo`-Aufruf enthält Benutzer, Verzeichnis, Zielbenutzer und den ausgeführten Befehl. Auffällig sind viele Fehlversuche von derselben Adresse, Anmeldungen zu ungewöhnlichen Zeiten, Anmeldungen von unbekannten Adressen, Versuche mit nicht existierenden Benutzern (`invalid user`) und plötzliche Änderungen an Konten oder Rechten.

Das folgende Beispiel wertet Anmeldeversuche aus. Damit Sie es gefahrlos üben können, arbeitet es mit einer selbst erzeugten Beispieldatei, die echten Mustern nachempfunden ist (die IP-Adressen stammen aus den für Dokumentation reservierten Bereichen).

```bash
cat > auth-beispiel.log <<'EOF'
Oct 24 10:01:02 srv sshd[1234]: Failed password for invalid user admin from 203.0.113.5 port 52022 ssh2
Oct 24 10:01:05 srv sshd[1234]: Failed password for invalid user admin from 203.0.113.5 port 52022 ssh2
Oct 24 10:01:09 srv sshd[1240]: Failed password for root from 203.0.113.5 port 52030 ssh2
Oct 24 10:02:11 srv sshd[1251]: Failed password for invalid user test from 198.51.100.7 port 40111 ssh2
Oct 24 10:05:40 srv sshd[1300]: Accepted publickey for anna from 192.0.2.10 port 51515 ssh2
Oct 24 10:09:12 srv sshd[1320]: Failed password for ben from 203.0.113.5 port 52111 ssh2
EOF

# Fehlversuche pro Quelladresse, haeufigste zuerst
grep "Failed password" auth-beispiel.log \
  | awk '{for (i=1; i<=NF; i++) if ($i == "from") print $(i+1)}' \
  | sort | uniq -c | sort -rn

# Fehlversuche pro Benutzername
grep "Failed password" auth-beispiel.log \
  | sed -E 's/.*Failed password for (invalid user )?([^ ]+) from.*/\2/' \
  | sort | uniq -c | sort -rn

# Erfolgreiche Anmeldungen
grep "Accepted" auth-beispiel.log | awk '{print $9, "von", $11}'
```

Die Ausgabe der ersten Auswertung lautet auf dem Testsystem: `4 203.0.113.5` und `1 198.51.100.7`, also vier Fehlversuche von einer Adresse. Die Pipeline arbeitet in Schritten: `grep` wählt die Fehlzeilen, `awk` gibt in jeder Zeile das Feld nach dem Wort „from“ aus (die IP-Adresse), `sort` gruppiert gleiche Einträge, `uniq -c` zählt sie, und `sort -rn` ordnet absteigend. Die zweite Pipeline extrahiert mit einem regulären Ausdruck den Benutzernamen, wobei der optionale Teil „invalid user“ übersprungen wird; sie zeigt, dass `admin` am häufigsten versucht wurde. Die dritte Zeile listet erfolgreiche Anmeldungen. Auf einem echten System ersetzen Sie die Beispieldatei durch `/var/log/auth.log` (mit `sudo`) oder nutzen das Journal:

```bash
sudo journalctl -u ssh --since "1 hour ago" | grep -E "Failed|Accepted"
sudo journalctl -p err --since today          # alle Fehler seit heute
sudo lastb | head                             # fehlgeschlagene Anmeldungen
last -n 10                                    # letzte erfolgreiche Anmeldungen
sudo grep "COMMAND=" /var/log/auth.log | tail -n 5   # letzte sudo-Befehle
```

Mit `-u ssh` wählt `journalctl` den Dienst (auf Red-Hat-Systemen `sshd`), `--since` begrenzt den Zeitraum, `-p err` filtert nach Schweregrad. `lastb` liest die Datei `btmp` und benötigt Administratorrechte. Weitere Bausteine: Das Audit-System `auditd` protokolliert auf Wunsch Dateizugriffe und Systemaufrufe sehr detailliert; `logrotate` dreht und komprimiert Logdateien, damit sie das Dateisystem nicht füllen (Modul 8 und 12); und die Weiterleitung an einen zentralen Logserver verhindert, dass ein Angreifer seine Spuren lokal löscht.

### Typische Fehler und Stolperfallen.

Falsch: Logdateien nie ansehen und erst bei einem Vorfall lesen. Richtig: regelmäßige, möglichst automatisierte Auswertung mit Alarmierung. Falsch: Protokolle für alle lesbar zu lassen, denn sie enthalten Benutzernamen und Adressen (personenbezogene Daten) und helfen Angreifern. Falsch: Logrotation zu vergessen, sodass das Dateisystem vollläuft und das System stehenbleibt. Ein weiterer Stolperstein ist die Zeit: Ohne synchronisierte Uhren sind Ereignisse mehrerer Systeme nicht in die richtige Reihenfolge zu bringen (Abschnitt 2.7).

### Praxisbezug.

In Sicherheitsvorfällen entscheidet die Qualität der Protokolle über die Aufklärbarkeit: Wann begann der Angriff, welches Konto wurde genutzt, was wurde abgerufen? Compliance-Vorgaben (Abschnitt 10.7) verlangen oft Aufbewahrungsfristen und Manipulationsschutz für Logs; Daten, die personenbezogene Informationen enthalten, dürfen aber nicht beliebig lange aufbewahrt werden.

## 10.7 Compliance und Standards

*Compliance* bedeutet, Regeln einzuhalten, die von außen (Gesetze, Verträge, Branchenvorgaben) oder von innen (unternehmensinterne Richtlinien) gesetzt werden, und das nachweisen zu können. Für Administratoren zeigt sich das in vier Alltagsthemen: *Richtlinien* (Policies) wie Passwort- und Zugriffsregeln, *Patchfenster* (definierte Zeiten, in denen Updates eingespielt werden dürfen), *Änderungsmanagement* (jede Änderung wird beantragt, genehmigt, durchgeführt und dokumentiert) und *Dokumentation* (Konfigurationsstände, Berechtigungen, Prüfberichte). Der Kerngedanke lautet: Was nicht dokumentiert ist, ist nicht nachweisbar.

Als *Standards* und Orientierungsrahmen begegnen Ihnen unter anderem die Normenfamilie ISO/IEC 27001 für Informationssicherheits-Managementsysteme, der IT-Grundschutz des deutschen Bundesamts für Sicherheit in der Informationstechnik (BSI) und die *CIS Benchmarks* des Center for Internet Security, die konkrete Härtungsempfehlungen für Linux-Distributionen enthalten. Diese Rahmenwerke geben Kontrollen vor, etwa „Root-Anmeldung per SSH deaktiviert“, und lassen sich mit Werkzeugen wie OpenSCAP oder Lynis automatisiert prüfen. Über allem stehen die *Gesetze*, die für Ihren Einsatz gelten.

> **Ergänzung aus der Nachrecherche**
>
> Stand der Abfrage am 24.10.2026, *keine Rechtsberatung*: Die Datenschutz-Grundverordnung verlangt in **Artikel 32** (Sicherheit der Verarbeitung) laut dem Wortlaut auf gdpr-text.com unter anderem, dass Verantwortliche und Auftragsverarbeiter geeignete technische und organisatorische Maßnahmen treffen, die dem Risiko angemessen sind. Als mögliche Maßnahmen nennt Absatz 1 die Pseudonymisierung und Verschlüsselung personenbezogener Daten, die Fähigkeit, Vertraulichkeit, Integrität, Verfügbarkeit und Belastbarkeit auf Dauer sicherzustellen, die Fähigkeit, die Verfügbarkeit nach einem Zwischenfall rasch wiederherzustellen, sowie ein Verfahren zur regelmäßigen Überprüfung der Wirksamkeit der Maßnahmen. Für Österreich meldet die Wirtschaftskammer Österreich, dass das **Netz- und Informationssystemsicherheitsgesetz 2026 (NISG 2026)**, das die EU-Richtlinie NIS-2 umsetzt, am 1. Oktober 2026 in Kraft getreten ist. Betroffen sind laut dieser Quelle etwa 4 000 Unternehmen in kritischen Sektoren wie Energie, Gesundheit und Fertigung; Pflichten betreffen organisatorische und technische Sicherheitsmaßnahmen, die Meldung von Sicherheitsvorfällen und die Sicherheit der Lieferkette. Die konkreten Maßnahmen sollen laut der Quelle in einer noch ausstehenden Verordnung geregelt werden; Angaben zu Meldefristen und Strafen enthielt die abgerufene Seite nicht. Ob und wie ein bestimmtes Unternehmen betroffen ist, muss fachkundig geprüft werden. Beachten Sie auch, dass Lieferkettenanforderungen kleinere Betriebe indirekt betreffen können.

Aus diesen Anforderungen lassen sich konkrete Administrationsgewohnheiten ableiten: Änderungen nachvollziehbar machen, Konfigurationen vor Änderungen sichern, Sicherheitsupdates innerhalb definierter Fristen einspielen, Ausnahmen begründen und freigeben lassen, Prüfberichte aufbewahren. Das folgende Skript zeigt eine kleine, praktische Hilfe: Es sichert eine Konfigurationsdatei mit Zeitstempel und schreibt einen Änderungseintrag in ein Protokoll.

```bash
#!/bin/bash
# aenderung.sh - sichert eine Datei und protokolliert die Aenderung
# Aufruf: ./aenderung.sh /etc/ssh/sshd_config "Ticket 4711: Root-Login deaktiviert"
set -u
datei="${1:?Datei angeben}"
grund="${2:?Begruendung angeben}"
logdatei="${AENDERUNGSLOG:-$HOME/aenderungen.log}"

if [ ! -f "$datei" ]; then
    echo "Datei nicht gefunden: $datei" >&2
    exit 1
fi

zeit=$(date +%F_%H%M%S)
sicherung="${datei}.bak.${zeit}"
sudo cp -a -- "$datei" "$sicherung" || exit 1

printf '%s | %s@%s | %s | Sicherung: %s | %s\n' \
    "$zeit" "$(whoami)" "$(hostname)" "$datei" "$sicherung" "$grund" >> "$logdatei"
echo "Sicherung: $sicherung"
echo "Eintrag in: $logdatei"
```

Die Zeile `set -u` bricht bei der Verwendung nicht gesetzter Variablen ab. Der Ausdruck `${1:?Datei angeben}` erzwingt das erste Argument und beendet das Skript mit einer Meldung, wenn es fehlt, ebenso das zweite für die Begründung. Die Sicherung entsteht mit `cp -a`, das Rechte und Zeitstempel erhält, und trägt den Zeitstempel im Namen. `printf` schreibt eine Zeile mit Zeit, Benutzer, Rechner, Datei, Sicherung und Begründung ans Ende des Protokolls (`>>` hängt an). Der Ort des Protokolls ist über die Variable `AENDERUNGSLOG` überschreibbar. Im Betrieb nutzt man dafür Ticketsysteme und Versionsverwaltung (zum Beispiel `etckeeper`, das `/etc` in Git ablegt), das Prinzip bleibt gleich.

### Typische Fehler und Stolperfallen.

Falsch: Änderungen „mal eben“ am Produktivsystem ohne Sicherung und ohne Eintrag. Falsch: sich auf mündliche Absprachen zu verlassen. Richtig: Sicherung, Dokumentation, Rückfallplan (Rollback). Ein häufiger Irrtum ist, Compliance mit Sicherheit gleichzusetzen: Ein Unternehmen kann alle Formalien erfüllen und trotzdem unsicher sein, und umgekehrt. Beides gehört zusammen: Standards geben Struktur, Sicherheit entsteht durch die tatsächliche Umsetzung. Ein weiterer Stolperstein: Rechtliche Aussagen aus Foren oder aus diesem Skript unkritisch zu übernehmen; sie ersetzen keine Beratung.

### Praxisbezug.

In Audits legt man Konfigurationsnachweise, Update-Berichte, Zugriffslisten und Änderungsprotokolle vor. Wer von Beginn an sauber dokumentiert, spart Wochen. Für Betriebe, die unter NIS-2-ähnliche Pflichten fallen oder Lieferant für solche sind, gewinnen Nachweise zur Lieferkette und zum Vorfallsmanagement an Bedeutung.

## 10.8 Datenschutz und Geheimnisse

Zwei verwandte Themen schließen dieses Modul ab: der Umgang mit *Geheimnissen* (Secrets) wie Passwörtern, Schlüsseln, Tokens und Zertifikatsschlüsseln, und der Umgang mit *personenbezogenen Daten*, also allen Informationen, die sich auf eine identifizierbare Person beziehen (Namen, Adressen, E-Mail-Adressen, aber auch IP-Adressen in Protokollen).

Die Grundregel für Geheimnisse lautet: *nie im Klartext ablegen und nie weitergeben, wo sie nicht gebraucht werden*. Konkret heißt das: keine Passwörter im Quelltext, in Skripten oder in Versionsverwaltung (einmal veröffentlichte Geheimnisse gelten als kompromittiert und werden getauscht); keine Passwörter als Argument auf der Kommandozeile, weil sie im Prozessverzeichnis für andere Benutzer sichtbar sind (`ps`) und in der History landen; Dateien mit Geheimnissen mit Rechten `600` oder `640` schützen; Zugangsdaten nur mit minimalen Rechten ausstatten; Geheimnisse regelmäßig tauschen. In größeren Umgebungen verwaltet man sie in einem *Secrets-Manager* (zum Beispiel HashiCorp Vault oder den Diensten der Cloud-Anbieter) statt in Dateien.

Für Datenschutz gelten die Grundsätze der Datenminimierung (nur erheben, was nötig ist), der Zweckbindung, der Speicherbegrenzung (löschen, wenn nicht mehr gebraucht) sowie Vertraulichkeit und Integrität durch technische Maßnahmen. Auf Linux-Systemen gehören dazu: Verschlüsselung *ruhender* Daten (Festplattenverschlüsselung mit LUKS, verschlüsselte Backups), Verschlüsselung *übertragener* Daten (SSH, TLS, VPN), Zugriffsbeschränkung per Rechten, Protokolle ohne unnötige personenbezogene Daten und definierte Löschfristen. Die rechtlichen Einzelheiten sind je nach Anwendungsfall verschieden und gehören zur Rechtsberatung.

Das folgende Beispiel zeigt zwei Dinge: wie ein Passwort auf der Kommandozeile für andere sichtbar wird, und wie man eine Datei verschlüsselt, ohne das Passwort als Argument zu übergeben.

```bash
# FALSCH: Geheimnis als Argument -> in ps und History sichtbar
mysql -u anna -pGEHEIM123                 # (nur als Warnung, nicht ausfuehren)
ps -eo args | grep -- "-pGEHEIM"          # jeder Benutzer kann das sehen

# BESSER: interaktiv abfragen lassen, ohne Echo
read -r -s -p "Passwort: " pw; echo       # -s: Eingabe wird nicht angezeigt
# oder das Programm selbst fragen lassen:  mysql -u anna -p

# Schluesseldatei mit engen Rechten
umask 077
echo "meinPasswort" > pass.key            # Datei ist nur fuer den Eigentuemer lesbar
ls -l pass.key                            # -rw-------

# Datei verschluesseln (AES-256) und wieder entschluesseln
echo "Vertraulich" > geheim.txt
openssl enc -aes-256-cbc -pbkdf2 -salt -in geheim.txt -out geheim.enc -pass file:pass.key
openssl enc -d -aes-256-cbc -pbkdf2 -in geheim.enc -pass file:pass.key
shred -u geheim.txt                       # Klartext ueberschreiben und loeschen
```

Der erste Block zeigt die Gefahr: Gibt man ein Passwort als Argument an, erscheint es in der Prozessliste, die jeder Benutzer mit `ps` lesen kann (auf dem Testsystem mit einem Testwert nachgestellt). Besser fragt das Programm selbst nach dem Passwort oder man liest es mit `read -s` ein, was die Eingabe verbirgt. Die `umask 077` sorgt dafür, dass neue Dateien nur für den Eigentümer lesbar sind. Im letzten Block verschlüsselt `openssl enc` die Datei mit AES-256; `-pbkdf2` wählt eine moderne Schlüsselableitung, `-salt` fügt Zufall hinzu, `-pass file:` liest das Passwort aus der Datei statt vom Kommandozeilenargument. Das Entschlüsseln spiegelt den Befehl mit `-d` und liefert „Vertraulich“ zurück. `shred -u` überschreibt die Klartextdatei vor dem Löschen; beachten Sie, dass das auf modernen Dateisystemen (Journaling, Copy-on-Write) und SSDs keine Garantie bietet, die sichere Lösung ist verschlüsselter Speicher von Anfang an. Für den Austausch mit anderen eignet sich außerdem `gpg --symmetric --cipher-algo AES256 datei`, das interaktiv nach der Passphrase fragt.

### Typische Fehler und Stolperfallen.

Falsch: Zugangsdaten in einem Git-Repository ablegen, auch „nur kurz“ oder in einem privaten Repository; die Historie behält sie. Richtig: Geheimnisse außerhalb des Repositories verwalten (Umgebung, Secrets-Manager), Platzhalterdateien (`.env.example`) einchecken und die echte Datei in `.gitignore` aufnehmen. Falsch: dasselbe Passwort für mehrere Systeme. Falsch: Geheimnisse in Umgebungsvariablen ohne Bedacht, weil Kindprozesse sie erben und manche Programme sie ins Protokoll schreiben. Ein weiterer Fehler: Backups unverschlüsselt auf geteilten Speichern zu lagern, obwohl sie dieselben sensiblen Daten enthalten wie das Original.

### Praxisbezug.

Bei Entwicklung und Betrieb gehören Secrets-Scanner (die Repositories nach Schlüsseln durchsuchen), rotierende Zugangsdaten und die Regel „Zugangsdaten gehören nicht in Tickets, Chats oder E-Mails“ zum Standard. Bei Datenschutzanfragen und -vorfällen muss man wissen, wo personenbezogene Daten liegen (auch in Logs, Backups und Dumps), um Auskunft zu geben, zu löschen oder zu melden.

> **Merke**
>
> Geheimnisse nie im Klartext in Skripten, Repositories oder Kommandozeilen. Dateien mit Geheimnissen: Rechte `600` oder `640`. Daten ruhend (LUKS) und übertragen (SSH, TLS) verschlüsseln. Personenbezogene Daten minimieren, schützen und fristgerecht löschen; rechtliche Einzelfragen sind *keine* Frage dieses Skripts, sondern der Rechtsberatung.

## Übungsaufgaben zu Modul 10

**Aufgabe 1.** Nennen Sie die drei Schutzziele der Informationssicherheit und je ein Beispiel für eine Maßnahme, die sie unterstützt.

**Aufgabe 2.** Erklären Sie die Prinzipien *Least Privilege* und *Defense in Depth* mit je einem Beispiel aus der Linux-Administration.

**Aufgabe 3.** Welche Einstellungen in `sshd_config` gehören zu einer Basis-Härtung? Warum sollte man die Passwort-Anmeldung erst nach einem Test der Schlüsselanmeldung abschalten?

**Aufgabe 4.** Was bedeutet *Default Deny* bei einer Firewall, und warum gehört bei ufw die SSH-Freigabe vor `ufw enable`?

**Aufgabe 5.** Woran erkennen Sie in einer Logdatei einen möglichen Angriff auf SSH? Nennen Sie drei Auffälligkeiten.

**Aufgabe 6.** Praktisch: Schreiben Sie ein Skript, das alle Dateien unterhalb von `/home` auflistet, die für *andere* beschreibbar sind, und die Anzahl ausgibt.

**Aufgabe 7.** Praktisch: Erzeugen Sie eine Beispiel-Logdatei mit mindestens fünf Zeilen `Failed password` und werten Sie sie nach Quell-IP aus, sodass die häufigste Adresse zuerst erscheint.

**Aufgabe 8.** Praktisch und anspruchsvoll: Schreiben Sie ein Skript, das eine Datei mit `openssl` verschlüsselt, das Passwort aus einer Datei mit Rechten `600` liest, die Klartextdatei sicher entfernt und danach prüft, dass die Entschlüsselung den Originalinhalt liefert. Das Skript soll abbrechen, wenn die Passwortdatei zu offene Rechte hat.

## Lösungen zu Modul 10

**Lösung 1.** Vertraulichkeit (Verschlüsselung, Zugriffsrechte), Integrität (Prüfsummen, Rechte, Signaturen), Verfügbarkeit (Backups, Redundanz, Updates mit Wartungsfenstern).

**Lösung 2.** Least Privilege: Ein Dienst läuft unter einem eigenen Konto ohne Login-Shell; Benutzer erhalten `sudo` nur für bestimmte Befehle. Defense in Depth: Firewall, Schlüssel-Authentifizierung, restriktive Dateirechte und Protokollierung ergänzen sich, sodass der Ausfall einer Schicht nicht genügt, um das System zu übernehmen.

**Lösung 3.** Typisch: `PermitRootLogin no`, `PasswordAuthentication no`, `PubkeyAuthentication yes`, `AllowUsers` oder `AllowGroups`, `MaxAuthTries` verringern, `X11Forwarding no`. Wer die Passwort-Anmeldung vor einem erfolgreichen Schlüsseltest abschaltet, kann sich aussperren; deshalb vorher testen, mit `sshd -t` prüfen und eine zweite Sitzung offen halten.

**Lösung 4.** Default Deny: Eingehender Verkehr wird grundsätzlich verworfen, nur ausdrücklich erlaubte Dienste sind erreichbar. Wird die Firewall per SSH aktiviert, bevor SSH freigegeben ist, kappt sie die laufende Verbindung und man sperrt sich aus.

**Lösung 5.** Viele `Failed password`-Einträge in kurzer Zeit, Versuche mit nicht existierenden Benutzern (`invalid user`) und häufige Zielkonten wie `root` oder `admin`, viele Versuche von derselben Adresse, Anmeldungen zu ungewöhnlichen Zeiten oder von unbekannten Adressen.

**Lösung 6.** Eine mögliche Lösung:

```bash
#!/bin/bash
# beschreibbar.sh - fuer andere beschreibbare Dateien unter /home
liste=$(sudo find /home -xdev -type f -perm -0002 2>/dev/null)
if [ -z "$liste" ]; then
    echo "Keine gefunden: 0"
else
    echo "$liste"
    echo "Anzahl: $(echo "$liste" | wc -l)"
fi
```

`-perm -0002` sucht Dateien mit gesetztem Schreibbit für andere. Die Prüfung `-z` behandelt den Fall ohne Treffer, da `wc -l` bei leerer Eingabe sonst fälschlich 1 liefern könnte.

**Lösung 7.** Eine mögliche Lösung:

```bash
for i in 1 2 3; do
  echo "Oct 24 10:0$i:00 srv sshd[1]: Failed password for root from 203.0.113.9 port 1 ssh2"
done > test.log
echo "Oct 24 10:05:00 srv sshd[1]: Failed password for ben from 198.51.100.4 port 1 ssh2" >> test.log
echo "Oct 24 10:06:00 srv sshd[1]: Failed password for ben from 203.0.113.9 port 1 ssh2" >> test.log
echo "Oct 24 10:07:00 srv sshd[1]: Failed password for ana from 198.51.100.4 port 1 ssh2" >> test.log
grep "Failed password" test.log \
  | awk '{for (i=1; i<=NF; i++) if ($i == "from") print $(i+1)}' \
  | sort | uniq -c | sort -rn
```

Die Ausgabe zeigt `203.0.113.9` mit 4 Versuchen vor `198.51.100.4` mit 2. `uniq -c` zählt nur direkt aufeinanderfolgende gleiche Zeilen, deshalb muss vorher sortiert werden.

**Lösung 8.** Eine mögliche Lösung:

```bash
#!/bin/bash
# verschluesseln.sh - Datei verschluesseln, Passwort aus Datei
set -eu
datei="${1:?Datei angeben}"
pwdatei="${2:?Passwortdatei angeben}"
rechte=$(stat -c '%a' "$pwdatei")
if [ "$rechte" != "600" ] && [ "$rechte" != "400" ]; then
    echo "Passwortdatei hat Rechte $rechte, erlaubt sind 600 oder 400" >&2
    exit 1
fi
openssl enc -aes-256-cbc -pbkdf2 -salt -in "$datei" -out "$datei.enc" -pass file:"$pwdatei"
openssl enc -d -aes-256-cbc -pbkdf2 -in "$datei.enc" -pass file:"$pwdatei" | cmp -s - "$datei" \
    && { echo "Pruefung OK"; shred -u -- "$datei"; } \
    || { echo "Pruefung FEHLGESCHLAGEN, Original bleibt erhalten" >&2; exit 1; }
```

Das Skript liest die Rechte der Passwortdatei mit `stat -c '%a'` und bricht bei zu offenen Rechten ab. Es verschlüsselt, entschlüsselt zur Probe in eine Pipe und vergleicht den Inhalt mit `cmp -s`; nur bei Gleichheit wird das Original mit `shred -u` entfernt. Das Original wird also erst gelöscht, wenn die Wiederherstellung nachweislich funktioniert.
