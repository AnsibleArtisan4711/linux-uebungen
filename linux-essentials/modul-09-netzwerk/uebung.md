# Übung Modul 09: Netzwerkgrundlagen unter Linux

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung) |
| **Umgebung** | siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf.** Nur in einer Übungsumgebung (VM oder Container) mit erfundenen Daten ausführen. 

## Lernziele

- Netzwerkkonfiguration (Adresse, Route, DNS) anzeigen und deuten.
- Verbindungen mit `ping`, `ss` und `dig` prüfen.
- Dateien mit `scp` oder `rsync` übertragen und SSH-Schlüssel erzeugen.

## Voraussetzungen

Linux-System mit Netzzugang und den Paketen `iproute2`, `iputils-ping`, `dnsutils` (in minimalen Installationen oder Containern oft nicht vorhanden); für Aufgabe 4 ein zweites System im Labor (VM) mit `sshd`. Skript Modul 09.

## Hintergrund

Eine Verbindung hängt an mehreren Ebenen: Schnittstelle und Adresse, Route zum Ziel, Namensauflösung, offener Port. Bei einem Fehler prüft man diese Ebenen von unten nach oben. **SSH** verschlüsselt den Fernzugriff und die Dateiübertragung; statt Kennwörtern werden Schlüsselpaare benutzt.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Gateway** | Router ins andere Netz |
| **DNS** | Namensauflösung |
| **Socket** | Endpunkt aus Adresse und Port |
| **Schlüsselpaar** | privater und öffentlicher SSH-Schlüssel |

## Material

Für die Fernübungen: zweiter Rechner im Labornetz (Beispiel `192.0.2.20`, Dokumentationsadresse; ersetze durch deine). Keine Verbindung zu fremden Systemen.

## Aufgabe

### Aufgabe 1: Konfiguration lesen

Ermittle die eigene Adresse, die Standardroute und den DNS-Server.

### Aufgabe 2: Erreichbarkeit

Prüfe Loopback, Gateway und einen Namen in dieser Reihenfolge.

### Aufgabe 3: Ports

Zeige, welche Dienste auf welchen Ports lauschen, und starte selbst einen Testserver.

### Aufgabe 4: SSH-Schlüssel

Erzeuge ein Schlüsselpaar und kopiere den öffentlichen Schlüssel auf das Labor-System.

## Schritt für Schritt

*Erstellt am 14.12.2026. Befehle im Container (Ubuntu 24.04, Bash) ausgeführt, Ausgaben mit den Erwartungen verglichen; Wortlaut und Zahlen können auf deinem System abweichen. Aufgabe 1 bis 3 liefen (mit nachinstalierten Paketen `iproute2`, `iputils-ping`, `dnsutils`). Nicht ausgeführt: SSH-Schlüsselverteilung (Aufgabe 4), da ein Zielsystem fehlt.*

### Aufgabe 1: Konfiguration lesen

```bash
ip -br addr
ip route
resolvectl status 2>/dev/null | head -10 || cat /etc/resolv.conf
hostname -I
```
Notiere Schnittstelle, Adresse mit Präfix, Standardroute (`default via ...`) und den DNS-Server.

### Aufgabe 2: Erreichbarkeit

```bash
ping -c 2 127.0.0.1
gw=$(ip route | awk '/default/ {print $3; exit}')
ping -c 2 "$gw"
getent hosts example.com
dig +short example.com 2>/dev/null || nslookup example.com
```
Gehe bei einem Fehler zur Schicht darunter: erst Adresse und Route, dann Gateway, dann DNS. `ping` kann durch eine Firewall gesperrt sein; das ist kein Beweis, dass das Ziel aus ist.

### Aufgabe 3: Ports

```bash
ss -tulpn 2>/dev/null | head
python3 -m http.server 8099 --bind 127.0.0.1 &
sleep 1
ss -tln | grep 8099
curl -sI http://127.0.0.1:8099/ | head -1
kill %1
```
Erwartet: Ein Eintrag für Port 8099 und `HTTP/1.0 200 OK`. Der Server hört nur auf `127.0.0.1` und ist von außen nicht erreichbar.

### Aufgabe 4: SSH-Schlüssel

```bash
ssh-keygen -t ed25519 -f ~/.ssh/uebung_ed25519 -C "uebung09"
ls -l ~/.ssh/uebung_ed25519*
ssh-copy-id -i ~/.ssh/uebung_ed25519.pub benutzer@192.0.2.20
ssh -i ~/.ssh/uebung_ed25519 benutzer@192.0.2.20 hostname
```
Setze beim Erzeugen eine Passphrase. Ersetze `benutzer` und die Adresse durch dein Labor-System. Der private Schlüssel (ohne `.pub`) verlässt den Rechner nie.

## Hinweise

- Befehle wie `nmap` nur gegen eigene Laborsysteme verwenden.
- Ältere Werkzeuge (`ifconfig`, `netstat`) sind durch `ip` und `ss` ersetzt.
- Schlüsseldateien müssen die Rechte `600` (privat) haben, sonst weigert sich SSH.

## Kontrollfragen

1. Warum prüft man erst Gateway und dann DNS?
2. Wofür steht `ss -tulpn`?
3. Warum ist der öffentliche Schlüssel unkritisch, der private nicht?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

**Aufgabe 1:** Systemabhängig; richtig ist, wenn Adresse, Route und DNS-Server aus den Befehlen stammen.

**Aufgabe 2:** Reihenfolge Loopback, Gateway, Name. Schlägt nur der Name fehl, liegt es an DNS, nicht am Netz.

**Aufgabe 3:** `ss` zeigt `LISTEN` auf `127.0.0.1:8099`; `curl -sI` zeigt die Statuszeile.

**Aufgabe 4:** Nach `ssh-copy-id` kommt die Anmeldung mit dem Schlüssel; der Befehl gibt den Hostnamen des Zielsystems aus.

**Kontrollfragen:** (1) Wenn schon das Gateway nicht antwortet, kann DNS nicht funktionieren. (2) TCP und UDP, lauschend, mit Prozess und numerischen Ports. (3) Der öffentliche Schlüssel kann nur Signaturen prüfen, nicht erzeugen.

</details>

## Erweiterungen

- Übertrage eine Datei mit `scp` und dann mit `rsync -av` und vergleiche das Verhalten bei wiederholtem Lauf.
- Lege in `~/.ssh/config` einen Eintrag für das Labor-System an.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 09.
- Handbuchseiten (`man`) der verwendeten Werkzeuge auf dem Übungssystem.
