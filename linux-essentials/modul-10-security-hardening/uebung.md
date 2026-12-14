# Übung Modul 10: Security, Hardening und Compliance-Basics

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Das Prinzip der geringsten Rechte am Beispiel von Benutzern und Dateien anwenden.
- SSH und eine Host-Firewall grundlegend absichern.
- Logs auf Anmeldeversuche auswerten und mit Geheimnissen sicher umgehen.

## Voraussetzungen

Eine VM, die du ohne Folgen verändern darfst, mit `sudo`. Zweite Sitzung offen halten, solange du SSH oder die Firewall änderst. Skript Modul 10.

## Hintergrund

Sicherheit beginnt mit wenigen Grundregeln: nur die nötigen Rechte vergeben, nur die nötigen Dienste und Ports offen halten, Änderungen nachvollziehbar machen und Geheimnisse nie in Dateien oder Skripten ablegen, die jeder lesen kann. **Hardening** heißt, ein System Schritt für Schritt auf diese Regeln auszurichten und jede Änderung zu prüfen.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Least Privilege** | so wenig Rechte wie nötig |
| **Hardening** | Härtung durch Abschalten und Beschränken |
| **Firewall** | Filter für Netzverkehr |
| **Audit** | Nachprüfung durch Logs und Kontrollen |

## Material

Eine Test-VM. Nichts davon auf einem produktiven oder entfernten System ohne zweiten Zugang ausprobieren.

## Aufgabe

### Aufgabe 1: Bestandsaufnahme

Liste Konten mit Anmeldeshell, offene Ports und Dateien mit weiten Rechten auf.

### Aufgabe 2: SSH härten

Prüfe die SSH-Einstellungen und schlage Änderungen vor; wende sie in der VM an.

### Aufgabe 3: Firewall

Richte eine Regel ein, die nur SSH erlaubt, und prüfe sie.

### Aufgabe 4: Logs und Geheimnisse

Finde fehlgeschlagene Anmeldungen und stelle sicher, dass keine Kennwörter in Skripten stehen.

## Schritt für Schritt

*Erstellt am 14.12.2026. Nicht ausgeführt, bis auf die Konten-Abfrage in Aufgabe 1. Änderungen an SSH und Firewall sind nicht erprobt, Befehle von `ufw` und `sshd` nach Standardverwendung.*

### Aufgabe 1: Bestandsaufnahme

```bash
awk -F: '$7 !~ /(nologin|false)$/ {print $1, $7}' /etc/passwd
ss -tulpn 2>/dev/null | head
find /etc -maxdepth 1 -type f -perm -o+w 2>/dev/null
find /home -maxdepth 2 -type f -perm -o+w 2>/dev/null | head
```
Erwartet: wenige Konten mit Shell; keine weltweit schreibbaren Dateien in `/etc`. Notiere jeden Fund und entscheide, ob er so bleiben soll.

### Aufgabe 2: SSH härten

```bash
sudo sshd -T | grep -Ei '^(permitrootlogin|passwordauthentication|pubkeyauthentication|x11forwarding|maxauthtries)'
```
Plane danach in einer Drop-in-Datei, zum Beispiel `/etc/ssh/sshd_config.d/90-haertung.conf`:

```text
PermitRootLogin no
PasswordAuthentication no
MaxAuthTries 3
```
Wende das nur an, wenn ein funktionierender Schlüsselzugang besteht. Prüfe mit `sudo sshd -t`, lade neu mit `sudo systemctl reload ssh` (oder `sshd`) und teste in einer **zweiten** Sitzung, bevor du die erste schließt.

### Aufgabe 3: Firewall

Ubuntu mit `ufw`:

```bash
sudo ufw status verbose
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow 22/tcp
sudo ufw enable
sudo ufw status numbered
```
Erlaube SSH, **bevor** du die Firewall aktivierst, sonst sperrst du dich aus. Auf Fedora/RHEL entsprechend `firewall-cmd`; die Befehle stehen im Skript.

### Aufgabe 4: Logs und Geheimnisse

```bash
sudo journalctl -u ssh --since "1 day ago" --no-pager | grep -i 'failed' | tail
sudo grep -i 'failed password' /var/log/auth.log 2>/dev/null | tail
grep -rIl -E '(password|passwd|secret)[[:space:]]*=' ~ 2>/dev/null | head
ls -l ~/.ssh
```
Prüfe, ob Fundstellen echte Geheimnisse enthalten. Dateien mit Zugangsdaten gehören auf `600`, besser in einen Passwortspeicher.

## Hinweise

- SSH-Konfiguration nie in der einzigen Sitzung ändern.
- Firewall-Regeln erst anwenden, wenn SSH erlaubt ist.
- Kennwörter nie als Argument in der Befehlszeile oder in der History hinterlassen.

## Kontrollfragen

1. Warum lädt man `sshd` neu und startet es nicht hart neu?
2. Was bedeutet `default deny incoming`?
3. Wie vermeidest du Kennwörter in Skripten?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Systemabhängig; Bewertung durch dich.

**Aufgabe 2:** `sshd -T` zeigt die wirksame Konfiguration. Die vorgeschlagenen Werte erhöhen die Sicherheit, setzen aber einen Schlüsselzugang voraus.

**Aufgabe 3:** `ufw status numbered` zeigt die Regel für 22/tcp.

**Aufgabe 4:** Je nach System erscheinen fehlgeschlagene Versuche oder nicht. Wichtig ist der Weg: Journal oder `auth.log`.

**Kontrollfragen:** (1) Ein Neustart könnte bei einem Konfigurationsfehler den Zugang verlieren; `reload` übernimmt die Datei, nachdem `sshd -t` sie geprüft hat. (2) Eingehender Verkehr ist verboten, außer er ist ausdrücklich erlaubt. (3) Umgebungsvariablen, Passwortspeicher oder Dateien mit `600`, nie im Skript selbst.

</details>

## Erweiterungen

- Setze `fail2ban` in der VM auf und löse absichtlich Fehlversuche aus.
- Lies einen Auszug aus dem CIS-Benchmark und ordne drei Punkte deinem System zu.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 10.
- Handbuchseiten (`man`) der verwendeten Werkzeuge auf dem Übungssystem.
