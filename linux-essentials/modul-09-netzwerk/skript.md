# Modul 09 - Netzwerkgrundlagen unter Linux

> **Hinweis zu diesem Kapitel:** Das ist das Kapitel des Skripts „Linux Essentials – Lernmodule“, aus der LaTeX-Quelle in Markdown umgewandelt (Text und Listings unverändert, farbige Boxen als Zitatblöcke mit fettem Titel, Aufgaben und Lösungen als fortlaufend nummerierte Absätze). Laut Skript wurden die Beispiele, soweit es in einer Testumgebung möglich war, auf einem Ubuntu-24.04-System mit Bash ausprobiert; systemabhängige Ausgaben (Datum, Benutzernamen, Kernelversionen) sind Beispielausgaben. Für dieses Repository wurden die Listings **nicht erneut ausgeführt**. Befehle, die Daten löschen oder Systembereiche verändern, sind im Text gekennzeichnet; führen Sie sie nur in einer Übungsumgebung (zum Beispiel einer virtuellen Maschine) aus. Übersicht zum Modul: [README](README.md).

**Geplante Dauer:** 8 Stunden, **Priorität:** 2 (1 = höchste)

Fast jeder Linux-Rechner ist vernetzt, und die meisten Server existieren ausschließlich, um über das Netz Dienste anzubieten. Netzwerkkenntnisse gehören daher zum Handwerkszeug: Man muss wissen, wie ein Rechner adressiert wird, wie er Namen auflöst, wie man Verbindungen testet, welche Dienste auf welchen Ports lauschen, wie man Dateien sicher überträgt und wie man sich aus der Ferne anmeldet. Dieses Modul führt Schritt für Schritt von den Grundbegriffen zur systematischen Fehlersuche.

## Lerneinheiten dieses Moduls

| **Nr.** | **Lerneinheit**                            | **Dauer (h)** | **Prio** |
|--------:|:-------------------------------------------|--------------:|---------:|
|     9.1 | TCP/IP Grundlagen                          |           1,0 |        2 |
|     9.2 | Netzwerkkonfiguration anzeigen             |           1,0 |        2 |
|     9.3 | Connectivity testen                        |           1,0 |        2 |
|     9.4 | Namensauflösung                            |           1,0 |        2 |
|     9.5 | Ports und Sockets                          |           1,0 |        2 |
|     9.6 | Dateitransfer Basics                       |           1,0 |        2 |
|     9.7 | SSH Grundlagen                             |           1,0 |        2 |
|     9.8 | Netzwerk-Troubleshooting                   |           1,0 |        2 |
|         | **Summe der Lerneinheiten**                |       **8,0** |          |
|         | **Dauer laut Blatt „Lehrplan in Modulen“** |       **8,0** |          |

**Zur Testgrundlage:** Die Befehle `ip`, `ss`, `ping`, `traceroute`, `getent`, `dig`, `curl`, `nc`, `ssh`, `scp`, `sftp` und `ssh-keygen` wurden auf einem Ubuntu-24.04-System ausgeführt (OpenSSH 9.6). Die Testumgebung hatte keine Verbindung ins Internet; Abfragen an echte Server (zum Beispiel DNS-Auflösung von `example.com`) liefen deshalb ins Leere. Den SSH-Teil habe ich gegen einen eigens gestarteten SSH-Server auf dem Testrechner selbst (Port 2222) geprüft. Nicht ausgeführt wurden `nmcli` (kein NetworkManager vorhanden), `netstat` und `tracepath`; entsprechende Beispiele sind als „Beispielausgabe“ gekennzeichnet.

## 9.1 TCP/IP Grundlagen

Rechner können nur miteinander sprechen, wenn alle Beteiligten dieselben Regeln einhalten. Diese Regeln heißen *Protokolle*, und die Protokollfamilie des Internets heißt *TCP/IP*. Sie ist in Schichten aufgebaut, in denen jede Schicht auf der darunterliegenden aufsetzt und der darüberliegenden einen einfachen Dienst bietet. Für den Alltag genügt ein vereinfachtes Vier-Schichten-Bild: Die *Netzzugangsschicht* (Kabel, WLAN, Ethernet) bringt Bits zum Nachbarn im selben Netz. Die *Internetschicht* (IP) adressiert Rechner und leitet Pakete durch viele Netze zum Ziel. Die *Transportschicht* (TCP und UDP) sorgt dafür, dass die Daten dem richtigen Programm auf dem Zielrechner zugestellt werden. Die *Anwendungsschicht* enthält die eigentlichen Dienste wie HTTP, SSH und DNS. Das ausführlichere Siebenschichtenmodell (OSI) nutzt man vor allem zur Fehlersuche (Abschnitt 9.8).

**IP-Adressen.** Jede Schnittstelle in einem IP-Netz hat eine *IP-Adresse*. Eine IPv4-Adresse besteht aus 32 Bit und wird als vier Dezimalzahlen von 0 bis 255 geschrieben, getrennt durch Punkte, etwa `192.0.2.2`. Sie hat zwei Teile: den *Netzanteil*, der das Netz bezeichnet, und den *Hostanteil*, der den Rechner innerhalb dieses Netzes bezeichnet. Wo die Grenze verläuft, sagt die *Subnetzmaske* oder die gleichwertige Kurzschreibweise *CIDR* (Präfixlänge): `192.0.2.2/24` bedeutet, dass die ersten 24 Bit das Netz bezeichnen, die Maske lautet `255.255.255.0`. Das Netz heißt dann `192.0.2.0/24`, die erste Adresse (`.0`) bezeichnet das Netz selbst, die letzte (`.255`) ist die *Broadcast-Adresse* für alle Rechner im Netz, und dazwischen bleiben 254 Adressen für Rechner. Zwei Rechner im selben Netz erreichen sich direkt; für alles andere schicken sie die Pakete an das *Gateway* (auch *Standardgateway* oder *Default Route*), den Router, der das Netz mit der Außenwelt verbindet.

Wer rechnen möchte, kann es mit einem kleinen Befehl überprüfen. Das folgende Beispiel nutzt das Python-Modul `ipaddress`, das auf den meisten Systemen vorhanden ist, und wurde auf dem Testsystem ausgeführt.

```bash
$ python3 - <<'EOF'
import ipaddress
n = ipaddress.ip_interface('192.0.2.2/24')
print(n.network, n.network.netmask, n.network.broadcast_address, n.network.num_addresses - 2)
k = ipaddress.ip_network('192.0.2.0/26')
print(k, k.netmask, k[1], k[-2], k.broadcast_address, k.num_addresses - 2)
print(ipaddress.ip_address('192.0.2.200') in k)
EOF
192.0.2.0/24 255.255.255.0 192.0.2.255 254
192.0.2.0/26 255.255.255.192 192.0.2.1 192.0.2.62 192.0.2.63 62
False
```

Die erste Ausgabezeile besagt: Zur Adresse `192.0.2.2/24` gehört das Netz `192.0.2.0/24` mit Maske `255.255.255.0`, Broadcast `192.0.2.255` und 254 nutzbaren Rechneradressen. Die zweite zeigt, was ein längeres Präfix bewirkt: Das Netz `192.0.2.0/26` ist nur ein Viertel so groß (62 nutzbare Adressen), und die Adresse `192.0.2.200` liegt nicht darin. Eine Faustregel: Jedes zusätzliche Präfix-Bit halbiert das Netz.

**Private und reservierte Bereiche.** Nicht jede Adresse ist im Internet erreichbar. Die Bereiche `10.0.0.0/8`, `172.16.0.0/12` und `192.168.0.0/16` sind für *private Netze* reserviert (RFC 1918) und werden im Internet nicht geroutet; Heimnetze und Firmennetze nutzen sie, und ein Router mit *NAT* (Network Address Translation) tauscht beim Ausgang ins Internet die private gegen seine öffentliche Adresse. `127.0.0.0/8` ist der *Loopback*: `127.0.0.1` bezeichnet immer den eigenen Rechner (Name `localhost`). Die Bereiche `192.0.2.0/24`, `198.51.100.0/24` und `203.0.113.0/24` sind für Dokumentation und Beispiele reserviert; sie werden deshalb auch in diesem Skript verwendet, und es gibt dort keine echten Rechner.

**IPv6.** Der IPv4-Adressraum ist erschöpft. Der Nachfolger *IPv6* verwendet 128-Bit-Adressen, geschrieben als acht Gruppen aus je vier Hexadezimalziffern, getrennt durch Doppelpunkte, wobei aufeinanderfolgende Nullgruppen einmal durch `::` abgekürzt werden dürfen, etwa `2001:db8::1` (der Bereich `2001:db8::/32` ist für Dokumentation reserviert). Üblich sind Netze mit `/64`, was pro Netz $2^{64}$ Adressen bedeutet (auf dem Testsystem wurde für `2001:db8:1::/64` die Zahl 18 446 744 073 709 551 616 berechnet). Die Loopback-Adresse ist `::1`. Es gibt kein Broadcast mehr, und Rechner erhalten meist mehrere Adressen gleichzeitig. Im Betrieb laufen IPv4 und IPv6 oft parallel (*Dual Stack*). Für die Prüfung genügt, die Länge, die Schreibweise und die Rolle zu kennen.

**TCP und UDP, Ports.** Auf einem Rechner laufen viele Programme gleichzeitig. Damit ein Paket dem richtigen Programm zugestellt wird, trägt es eine *Portnummer* (0 bis 65535). Dienste lauschen auf festgelegten Ports, etwa SSH auf 22, HTTP auf 80, HTTPS auf 443, DNS auf 53; die Zuordnung steht in `/etc/services`. *TCP* baut zuerst eine Verbindung auf (Handshake), garantiert, dass Daten vollständig und in der richtigen Reihenfolge ankommen, und ist deshalb Grundlage von Web, SSH und E-Mail. *UDP* ist verbindungslos: Pakete werden einfach abgeschickt, ohne Garantie; das ist schneller und passt zu DNS-Abfragen, Streaming und Sprache. Eine Verbindung wird durch das Quartett aus Quell-IP, Quellport, Ziel-IP und Zielport eindeutig bestimmt.

**DNS.** Menschen merken sich Namen, Rechner brauchen Adressen. Das *Domain Name System* (DNS) übersetzt Namen wie `www.example.org` in IP-Adressen; ein *DNS-Server* beantwortet solche Abfragen. Abschnitt 9.4 behandelt die Konfiguration unter Linux.

### Typische Fehler und Stolperfallen.

Falsch: zu denken, das Gateway sei der DNS-Server; es sind zwei verschiedene Dinge. Falsch: Subnetzmaske und Gateway zu verwechseln oder ein Gateway außerhalb des eigenen Netzes einzutragen; es muss im selben Netz liegen. Falsch: private Adressen für aus dem Internet erreichbar zu halten. Falsch: IPv6 zu ignorieren; auch wer es nicht nutzt, sollte wissen, ob es aktiv ist, weil Dienste und Firewall-Regeln dafür gelten.

### Praxisbezug.

In Konfigurationen, Firewallregeln und Fehlermeldungen begegnen Ihnen ständig Adressen in CIDR-Schreibweise. Wer sie lesen kann, erkennt sofort, ob zwei Rechner im selben Netz liegen und ob eine Regel zu großzügig ist (`0.0.0.0/0` bedeutet „alle IPv4-Adressen“).

> **Merke**
>
> IP-Adresse = Netzanteil + Hostanteil, die Präfixlänge (zum Beispiel `/24`) trennt beide. Außerhalb des eigenen Netzes geht es über das Gateway. Ports adressieren Programme, TCP ist zuverlässig, UDP schnell und verbindungslos. DNS übersetzt Namen in Adressen.

## 9.2 Netzwerkkonfiguration anzeigen

Bevor man etwas ändert oder repariert, muss man den Ist-Zustand kennen: Welche Schnittstellen gibt es, welche Adressen haben sie, wohin führt die Standardroute? Dafür dient das Programm `ip` aus dem Paket `iproute2`, das die älteren Befehle `ifconfig` und `route` ersetzt. Es ist ein Werkzeug mit *Unterbefehlen*: `ip address` (oder kurz `ip a`) für Adressen, `ip link` für die Schnittstellen selbst, `ip route` für die Routingtabelle, `ip neigh` für die Nachbartabelle (ARP). Mit `-br` erhält man eine kurze Übersicht, mit `-4` oder `-6` beschränkt man auf eine Protokollfamilie.

```bash
$ ip -br address
lo               UNKNOWN        127.0.0.1/8
eth0             UP             192.0.2.2/24
$ ip route
default via 192.0.2.1 dev eth0
192.0.2.0/24 dev eth0 proto kernel scope link src 192.0.2.2
$ ip -4 -o addr show eth0
4: eth0    inet 192.0.2.2/24 brd 192.0.2.255 scope global eth0\       valid_lft forever preferred_lft forever
$ ip -s link show lo | head -4
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN mode DEFAULT group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    RX:  bytes packets errors dropped  missed   mcast
        139312     361      0       0       0       0
```

Die Ausgaben stammen vom Testsystem (gekürzt). Die erste Tabelle zeigt zwei Schnittstellen: `lo` ist der Loopback, `eth0` die Netzwerkkarte, im Zustand `UP`, mit der Adresse `192.0.2.2/24`. Bei einer physischen Schnittstelle ohne Kabel stünde dort `DOWN`. Die Routingtabelle enthält zwei Einträge. Die Zeile `default via 192.0.2.1 dev eth0` sagt: Alles, wofür keine genauere Route existiert, geht an den Router `192.0.2.1` über `eth0`. Die zweite Zeile nennt das direkt angeschlossene Netz `192.0.2.0/24`, das ohne Router erreicht wird. Fehlt die `default`-Zeile, gibt es kein Gateway, und nur das eigene Netz ist erreichbar (Fehlermeldung „Network is unreachable“, Abschnitt 9.8). Die Zeile von `ip -s link` zeigt zusätzlich Zähler für empfangene Bytes, Pakete und *Fehler*; steigende Fehler- oder Verlustzähler deuten auf ein Problem mit Kabel, WLAN oder Treiber hin.

Welche Software die Netzwerkkonfiguration *setzt*, hängt von der Distribution ab: *NetworkManager* (Desktop und viele Server, Steuerung mit `nmcli`), *systemd-networkd* mit *netplan* (bei Ubuntu-Server) oder klassische Dateien. Wichtig für die Prüfung: `ip` *zeigt* und ändert den *laufenden* Zustand, die Änderung geht beim Neustart verloren; dauerhafte Einstellungen gehören in die Konfiguration des jeweiligen Netzwerkdienstes. `nmcli` liest und setzt Verbindungen von NetworkManager.

```bash
# Beispielausgabe (auf dem Testsystem nicht ausgefuehrt: kein NetworkManager)
$ nmcli device status
DEVICE  TYPE      STATE      CONNECTION
eth0    ethernet  connected  Kabelverbindung 1
lo      loopback  unmanaged  --
$ nmcli connection show
$ nmcli device show eth0 | grep -E 'IP4.ADDRESS|IP4.GATEWAY|IP4.DNS'
```

`nmcli device status` listet die Schnittstellen und ihren Verwaltungszustand, `connection show` die gespeicherten Verbindungsprofile, `device show` die Details wie Adresse, Gateway und DNS-Server. Die dargestellten Namen sind Beispielwerte. Zum Ändern der Adressen *im laufenden Betrieb* (nur zu Übungszwecken, nie per Fernzugriff auf die einzige Schnittstelle) gibt es `sudo ip address add 192.0.2.50/24 dev eth0` und `sudo ip address del ...`; ein falscher Eingriff kann die Verbindung kappen, über die man arbeitet.

Zum Ermitteln einer *eigenen öffentlichen Adresse* ist ein Blick auf lokale Ausgaben nicht genug, denn hinter einem NAT-Router weiß der Rechner sie nicht; man fragt einen externen Dienst. Die Hardwareadresse der Karte (MAC-Adresse) steht in der Zeile `link/ether` von `ip link`. Die Alternative `hostname -I` gibt alle Adressen des Rechners in einer Zeile aus.

### Typische Fehler und Stolperfallen.

Falsch: `ifconfig` in Anleitungen zu suchen und zu wundern, dass es nicht installiert ist; es gehört zum veralteten Paket `net-tools` (dasselbe gilt für `netstat`). Richtig: `ip` und `ss`. Falsch: Änderungen mit `ip` für dauerhaft zu halten. Falsch: Schnittstelle `lo` mit der Netzwerkkarte zu verwechseln, wenn man „die IP-Adresse des Servers“ sucht. Falsch: Netzwerkeinstellungen über SSH ohne Rückweg zu ändern.

### Praxisbezug.

Jede Netzwerkstörung beginnt mit `ip -br address` und `ip route`: Hat die Schnittstelle eine Adresse? Gibt es eine Standardroute? Die zwei Befehle beantworten oft schon, ob das Problem lokal oder weiter draußen liegt. In Cloud-Umgebungen bekommen Server ihre Adresse per DHCP; ein Blick in die Ausgabe zeigt, ob sie sie erhalten haben.

## 9.3 Connectivity testen

*Connectivity* (Erreichbarkeit) prüft man in Schritten, die sich von nah nach fern bewegen. Das Standardwerkzeug ist `ping`. Es sendet ICMP-Echo-Anfragen (*ICMP*, Internet Control Message Protocol, das Diagnose- und Fehlermeldungen transportiert) an einen Rechner und wartet auf die Antwort. Das Ergebnis zeigt, ob der Rechner erreichbar ist, wie lange ein Paket hin und zurück braucht (*Round-Trip-Time*, RTT) und ob Pakete verloren gehen. Unter Linux läuft `ping` ohne Begrenzung, bis man `Strg+C` drückt; mit `-c 4` sendet man vier Pakete, mit `-W 2` wartet man höchstens zwei Sekunden auf eine Antwort.

```bash
$ ping -c 2 -W 1 127.0.0.1
PING 127.0.0.1 (127.0.0.1) 56(84) bytes of data.
64 bytes from 127.0.0.1: icmp_seq=1 ttl=64 time=0.030 ms
64 bytes from 127.0.0.1: icmp_seq=2 ttl=64 time=0.024 ms

--- 127.0.0.1 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1032ms
rtt min/avg/max/mdev = 0.013/0.019/0.026/0.006 ms
$ ping -c 1 -W 1 192.0.2.1 >/dev/null && echo "Gateway erreichbar" || echo "Gateway NICHT erreichbar"
```

Gelesen wird die Ausgabe so: Jede Zeile `64 bytes from ...` ist eine Antwort mit der laufenden Nummer, dem *TTL*-Wert (Time To Live: Lebensdauer des Pakets, die bei jedem Router um eins sinkt, damit Pakete nicht ewig kreisen) und der Zeit. Die Zusammenfassung nennt gesendete und empfangene Pakete und den Verlust in Prozent sowie Minimum, Durchschnitt, Maximum der Zeit. Der Test gegen `127.0.0.1` prüft nur den eigenen Netzwerkstack und kann praktisch nicht scheitern. Die letzte Zeile nutzt den Exit Code von `ping` (0 bei Antwort), um in einem Skript eine Meldung auszugeben (Abschnitt 3.7). Auf dem Testsystem antwortete der Router `192.0.2.1` in der Testumgebung; in Ihrem Netz ist es Ihre Gateway-Adresse aus `ip route`.

Wichtig für die Auswertung: Ein ausbleibender Ping beweist *nicht* zwingend, dass der Rechner ausgefallen ist. Viele Firewalls und Cloud-Umgebungen verwerfen ICMP absichtlich. Dann ist der Rechner trotzdem erreichbar, nur eben nicht per Ping. Aussagekräftiger ist ein Test des eigentlichen Dienstes, etwa mit `curl` oder `nc` (Abschnitt 9.5). Umgekehrt beweist eine Antwort nur, dass die IP-Schicht funktioniert, nicht dass der Dienst läuft.

Wenn die Verbindung nicht klappt, interessiert, *wo* sie unterbrochen ist. Dafür gibt es `traceroute` und `tracepath`. Sie senden Pakete mit schrittweise steigender TTL: Jeder Router, der die TTL auf null senkt, schickt eine Fehlermeldung zurück und verrät sich so; die Folge der Antworten ist der *Pfad* zum Ziel. `traceroute` (muss meist nachinstalliert werden) benötigt in manchen Konfigurationen Administratorrechte, `tracepath` (Paket `iputils-tracepath`) kommt ohne aus und ermittelt zusätzlich die kleinste Paketgröße (*MTU*) des Weges. Die Option `-n` verzichtet auf die Namensauflösung und beschleunigt das Ergebnis.

```bash
$ traceroute -n -m 2 127.0.0.1
traceroute to 127.0.0.1 (127.0.0.1), 2 hops max, 60 byte packets
 1  127.0.0.1  0.029 ms  0.003 ms  0.003 ms
# Beispielausgabe fuer einen Weg ins Internet (nicht auf dem Testsystem moeglich):
$ traceroute -n 198.51.100.10
 1  192.0.2.1      0.4 ms   0.3 ms   0.3 ms
 2  203.0.113.1    5.2 ms   5.1 ms   5.3 ms
 3  * * *
 4  198.51.100.10  19.8 ms  19.9 ms  20.1 ms
```

Der erste Aufruf ist ein echter Test (Ziel ist der eigene Rechner, ein einziger Schritt). Das zweite Beispiel ist erfunden und zeigt, wie man ein Ergebnis liest: Jede Zeile ist ein Router auf dem Weg mit drei Messwerten. Die Zeile `* * *` bedeutet, dass dieser Router nicht antwortet; das ist oft harmlos (er filtert die Rückmeldung), denn der Weg geht dahinter weiter. Bricht die Kette dauerhaft ab, ohne dass das Ziel erreicht wird, liegt die Störung ungefähr bei dem letzten antwortenden Router oder dahinter. Einen Hinweis auf ein Problem liefern auch plötzlich stark steigende Zeiten.

### Typische Fehler und Stolperfallen.

Falsch: aus einem fehlgeschlagenen Ping auf einen ausgefallenen Rechner zu schließen (ICMP gefiltert). Falsch: nur gegen einen Namen zu pingen und bei einem Fehler nicht zu wissen, ob DNS oder Routing das Problem ist: erst die IP-Adresse testen (Abschnitt 9.8). Falsch: `* * *` in `traceroute` immer als Fehler zu sehen. Falsch: `ping` ohne `-c` in Skripten, die dadurch endlos laufen.

### Praxisbezug.

Ping gegen Gateway, gegen eine bekannte Internetadresse und gegen einen Namen ist die schnellste Dreistufenprüfung bei „Internet geht nicht“. Netzwerkteams verlangen in Tickets den `traceroute`-Auszug, um zu sehen, auf welchem Abschnitt die Störung liegt.

## 9.4 Namensauflösung

Programme sprechen Rechner meist mit Namen an. Die *Namensauflösung* (*name resolution*) übersetzt sie in IP-Adressen, und unter Linux läuft sie über mehrere Stufen. Die Reihenfolge legt die Datei `/etc/nsswitch.conf` fest. Die Zeile `hosts: files dns` auf dem Testsystem bedeutet: zuerst die lokale Datei (`files`), dann DNS (`dns`). Auf manchen Systemen kommen weitere Quellen wie `mdns` oder `resolve` hinzu.

Die erste Stufe ist die Datei `/etc/hosts`, eine einfache Tabelle mit je einer Zeile aus Adresse, Name und eventuellen Alias-Namen. Sie gilt nur für diesen Rechner, hat Vorrang vor DNS und eignet sich für feste Zuordnungen, Tests und das Umleiten eines Namens, ohne DNS zu ändern. Die zweite Stufe ist DNS; die zu fragenden Server stehen in `/etc/resolv.conf` als Zeilen `nameserver adresse`, optional mit `search domain` (Suchdomänen, die an kurze Namen angehängt werden) und `options`. Das Beispiel des Testsystems zeigt zwei Server und Optionen für Wartezeit und Wiederholungen.

```bash
$ cat /etc/hosts
127.0.0.1 localhost
127.0.0.1 runsc
127.0.0.1 vm
$ cat /etc/resolv.conf
nameserver 8.8.8.8
nameserver 8.8.4.4
options timeout:2 attempts:3
$ grep ^hosts /etc/nsswitch.conf
hosts:          files dns
$ getent hosts localhost
127.0.0.1       localhost
$ getent ahosts localhost | head -2
127.0.0.1       STREAM localhost
127.0.0.1       DGRAM
```

`getent hosts name` fragt das System *auf dem Weg, den normale Programme nehmen*: also alle Quellen aus `nsswitch.conf` in der dort angegebenen Reihenfolge. Das macht `getent` zum besten Test dafür, ob ein Name für Programme auflösbar ist. Die Variante `ahosts` liefert alle Adressen (IPv4 und IPv6) je Protokolltyp. Die Dateien `/etc/hosts` und `/etc/resolv.conf` sind dagegen nur Datenquellen; `/etc/resolv.conf` wird auf vielen Systemen *automatisch erzeugt* und sollte dort nicht von Hand bearbeitet werden, weil die Änderung beim nächsten Netzwerkereignis überschrieben wird.

> **Ergänzung aus der Nachrecherche**
>
> Stand der Abfrage 24.10.2026: Laut der Handbuchseite zu `systemd-resolved.service` (Mirror bei mankier.com) stellt der Dienst einen lokalen *DNS-Stub* auf der Adresse `127.0.0.53` bereit, der „den vollen Funktionsumfang des lokalen Resolvers“ bietet. Er pflegt die Datei `/run/systemd/resolve/stub-resolv.conf`, die genau diesen einen Nameserver nennt; Anwendungen sollen sie nicht direkt lesen, sondern nur über einen symbolischen Link von `/etc/resolv.conf`. Das erklärt, warum auf manchen Systemen als Nameserver `127.0.0.53` erscheint, obwohl gar kein DNS-Server im eigenen Netz so heißt. Die eigentlichen DNS-Server und den Zustand zeigt dann `resolvectl status`; die Handbuchseite nennt `resolvectl` als empfohlenes Werkzeug zur Laufzeitsteuerung. Auf dem Testsystem dieses Skripts lief kein `systemd-resolved`, das Verhalten ist daher nur aus der Dokumentation belegt.

Zum Untersuchen von DNS selbst, ohne die lokale Datei `/etc/hosts`, dienen `dig` und `nslookup` (Paket `dnsutils` beziehungsweise `bind-utils`). Sie fragen einen DNS-Server direkt und zeigen die Antwort samt Typ des Eintrags. Wichtige Eintragstypen: `A` (IPv4-Adresse), `AAAA` (IPv6-Adresse), `CNAME` (Alias auf einen anderen Namen), `MX` (Mailserver), `NS` (zuständige Namensserver), `TXT` (Text, etwa für Verifizierungen). `dig +short name` gibt nur das Ergebnis aus, `dig name TYPE` wählt den Typ, `dig @server name` fragt einen bestimmten Server.

```bash
$ dig +short example.com A            # nur Antwort
$ dig example.com MX +short           # Mailserver
$ dig @8.8.8.8 example.com            # bestimmten DNS-Server fragen
$ nslookup localhost
Server:		8.8.8.8
Address:	8.8.8.8#53

** server can't find localhost: NXDOMAIN
```

In der Testumgebung gab es kein Internet, `dig` lieferte deshalb keine Antwort; das Beispiel von `nslookup localhost` zeigt dafür etwas Lehrreiches: `nslookup` fragt *nur* DNS (hier den Server `8.8.8.8`), der `localhost` nicht kennt (`NXDOMAIN`: „Name existiert nicht“), während `getent` den Namen über `/etc/hosts` fand. Die Aussage „der Name ist nicht auflösbar“ hängt also vom Werkzeug ab. Für die Frage „Kann *mein Programm* den Namen auflösen?“ ist `getent` richtig, für „Was antwortet der DNS-Server?“ ist es `dig`.

Häufige Fehlerbilder bei der Namensauflösung: „Temporary failure in name resolution“ meint, dass kein DNS-Server erreichbar ist (falscher Eintrag, Netzwerk, Firewall). „Name or service not known“ bedeutet, dass der Name nicht existiert oder falsch geschrieben ist. Alte Antworten können zwischengespeichert (*gecacht*) sein; die Gültigkeit steuert die *TTL* im DNS-Eintrag. Wer eine DNS-Änderung vorgenommen hat, sieht sie deshalb unter Umständen erst nach Ablauf der TTL.

### Typische Fehler und Stolperfallen.

Falsch: `/etc/resolv.conf` auf einem System mit automatischer Verwaltung zu bearbeiten. Falsch: `nslookup` oder `dig` zur Entscheidung zu nutzen, ob *Programme* den Namen sehen; Einträge in `/etc/hosts` sehen sie nicht. Falsch: einen veralteten `/etc/hosts`-Eintrag zu vergessen, der einen Namen dauerhaft auf eine alte Adresse zeigen lässt (häufige Ursache für „geht nur auf diesem Rechner nicht“). Falsch: DNS und Routing zu verwechseln (Abschnitt 9.8).

### Praxisbezug.

Bei Migrationen werden DNS-Einträge umgestellt (Abschnitt 12.6); Administratoren prüfen mit `dig` gegen verschiedene Server, ob die Änderung verteilt ist. Für Tests tragen sie vorübergehend einen Namen in `/etc/hosts` ein, um eine neue Maschine vor der Umstellung anzusprechen.

## 9.5 Ports und Sockets

Ein *Socket* ist der Endpunkt einer Netzwerkverbindung: die Kombination aus IP-Adresse, Port und Protokoll, mit der ein Programm Daten sendet oder empfängt. Ein Programm, das auf Verbindungen wartet, *lauscht* (englisch *listen*) an einem Socket; so entsteht ein Dienst. Ob ein Dienst lauscht und auf welcher Adresse, entscheidet über seine Erreichbarkeit und Angriffsfläche. Das Werkzeug dafür heißt `ss` (*socket statistics*) und ersetzt das ältere `netstat`, dessen Paket `net-tools` oft nicht mehr installiert ist; die Optionen sind weitgehend gleich.

Die wichtigsten Optionen lassen sich einprägen: `-t` zeigt TCP-Sockets, `-u` UDP, `-l` nur *lauschende* Sockets, `-n` gibt Adressen und Ports *numerisch* aus (ohne Namensauflösung, schneller und eindeutig), `-p` nennt den zugehörigen *Prozess* (benötigt Administratorrechte, um Prozesse anderer Benutzer zu sehen), `-a` zeigt alle. Die häufigste Kombination ist `ss -tulpn`: alle lauschenden TCP- und UDP-Sockets, numerisch, mit Prozess. Für den Testlauf wurde mit `python3 -m http.server 8099 --bind 127.0.0.1` ein kleiner Webserver gestartet.

```bash
$ ss -tlnp | grep 8099
LISTEN 0  5   127.0.0.1:8099   0.0.0.0:*   users:(("python3",pid=2753,fd=3))
$ ss -tln
State  Recv-Q Send-Q Local Address:Port  Peer Address:PortProcess
LISTEN 0      128          0.0.0.0:2024       0.0.0.0:*
LISTEN 0      512        127.0.0.1:39613      0.0.0.0:*
$ ss -s | head -3
Total: 42
TCP:   34 (estab 20, closed 11, orphaned 0, timewait 11)
```

Die Spalte `Local Address:Port` ist der Kern der Ausgabe. Die Adresse zeigt, *wo* der Dienst lauscht. `127.0.0.1:8099` bedeutet: nur auf dem Loopback, also nur vom Rechner selbst erreichbar; `0.0.0.0:2024` bedeutet: auf *allen* IPv4-Schnittstellen, also aus dem Netz erreichbar (bei IPv6 entsprechend `[::]:port`). Genau diese Unterscheidung ist für die Sicherheit wichtig: Ein Datenbankdienst, der nur auf `127.0.0.1` lauscht, ist von außen nicht ansprechbar, einer auf `0.0.0.0` dagegen schon, sofern keine Firewall dazwischen steht. Die Spalte `Process` (nur mit `-p`) nennt das Programm und die PID. `ss -s` fasst die Zahlen zusammen. `Recv-Q` und `Send-Q` zeigen bei lauschenden Sockets die Warteschlange; große Werte deuten auf einen überlasteten Dienst hin.

Wer einen Port von außen prüfen will, nutzt `nc` (Netcat): `nc -zv -w1 host port` versucht nur eine Verbindung aufzubauen (`-z`) und meldet das Ergebnis. Eine Bash-eigene Alternative ohne Zusatzprogramm ist der Pseudo-Pfad `/dev/tcp/host/port`. Mit `curl` prüft man Webdienste vollständig: `curl -sI URL` zeigt nur die Antwortkopfzeilen, `curl -s -o /dev/null -w "%{http_code}\n" URL` gibt nur den HTTP-Statuscode aus.

```bash
$ nc -zv -w1 127.0.0.1 2024
Connection to 127.0.0.1 2024 port [tcp/*] succeeded!
$ bash -c 'exec 3<>/dev/tcp/127.0.0.1/22'
bash: connect: Connection refused
$ curl -sI http://127.0.0.1:8099/ | head -2
HTTP/1.0 200 OK
Server: SimpleHTTP/0.6 Python/3.13.17
$ curl -s -o /dev/null -w "%{http_code}\n" http://127.0.0.1:8099/nichtda
404
$ curl -sS --max-time 3 http://127.0.0.1:9/
curl: (7) Failed to connect to 127.0.0.1 port 9 after 0 ms: Couldn't connect to server
$ curl -sS -m 3 http://192.0.2.77/
curl: (28) Connection timed out after 3002 milliseconds
```

Die Ergebnisse veranschaulichen die Unterscheidung, die in Abschnitt 9.8 zentral wird. Auf dem lauschenden Port gelingt die Verbindung. Auf einem Port, auf dem nichts lauscht (hier 22 beziehungsweise 9), antwortet der Rechner sofort mit *Connection refused*: Er ist erreichbar, aber kein Dienst nimmt an. Gegen eine Adresse, hinter der niemand antwortet oder eine Firewall alles verwirft, vergeht die gesamte Wartezeit bis zum *Timeout* (Fehler 28 von `curl`). Der HTTP-Statuscode `404` zeigt dagegen: Die Verbindung klappt, der Server läuft, nur die Ressource fehlt. Der Statuscode ist eine Antwort der Anwendungsschicht; `2xx` heißt Erfolg, `3xx` Umleitung, `4xx` Fehler des Clients, `5xx` Fehler des Servers.

### Typische Fehler und Stolperfallen.

Falsch: `ss` ohne `-n` zu verwenden und Dienstnamen statt Portnummern zu erhalten, die man dann nicht zuordnen kann; für die Fehlersuche ist `-n` besser. Falsch: ohne `sudo` nach Prozessnamen zu suchen und leere `Process`-Spalten zu bekommen. Falsch: aus `0.0.0.0` auf „erreichbar aus dem Internet“ zu schließen (Firewall und NAT entscheiden). Falsch: zu vergessen, dass ein Dienst, der auf `127.0.0.1` lauscht, von anderen Rechnern nie erreichbar ist, auch wenn die Firewall offen ist. Falsch: einen Test auf den falschen Port durchzuführen: Dienste können auf anderen als den Standardports laufen.

### Praxisbezug.

„Läuft der Dienst, und lauscht er auf dem richtigen Port und der richtigen Adresse?“ ist die Standardfrage bei jeder Störung und bei der Sicherheitsprüfung (Abschnitt 10.5): Offene Ports, die niemand kennt, sind ein Befund. Wer `ss -tulpn` regelmäßig prüft, erkennt unerwartete Dienste.

## 9.6 Dateitransfer Basics

Dateien zwischen Rechnern zu übertragen gehört zu den Standardaufgaben. Man unterscheidet *sichere* Protokolle, die die Übertragung verschlüsseln und die Gegenseite prüfen, von *unsicheren*, die Daten und Passwörter im Klartext senden. Unsichere Protokolle wie klassisches FTP und Telnet sind abzulehnen; auch HTTP ohne *S* verschlüsselt nichts.

Für sichere Übertragungen nutzt man die Werkzeuge der SSH-Familie, die auf dem SSH-Protokoll aufsetzen (Abschnitt 9.7). `scp` (*secure copy*) kopiert wie `cp`, aber über das Netz: `scp datei benutzer@host:/ziel/` lädt hoch, `scp benutzer@host:/pfad/datei .` lädt herunter, `-r` kopiert Verzeichnisse, `-P port` wählt einen anderen Port (großes P, anders als bei `ssh -p`). `sftp` bietet eine interaktive Sitzung mit Befehlen wie `ls`, `cd`, `get`, `put` und `bye`, ähnlich einem FTP-Client, aber verschlüsselt. Für große oder wiederholte Übertragungen eignet sich `rsync` über SSH (Abschnitt 12.5), weil es nur Änderungen überträgt.

```bash
$ echo inhalt > /tmp/uebertrag.txt
$ scp -P 2222 /tmp/uebertrag.txt root@127.0.0.1:/tmp/kopie.txt
$ ls -l /tmp/kopie.txt
-rw-r--r-- 1 root root 7 Oct 24 23:22 /tmp/kopie.txt
$ printf 'ls /tmp/kopie.txt\nbye\n' | sftp -P 2222 root@127.0.0.1
sftp> ls /tmp/kopie.txt
/tmp/kopie.txt
sftp> bye
```

Der Test lief gegen einen SSH-Server auf dem Testrechner selbst (Port 2222), deshalb `-P 2222` und das Ziel `127.0.0.1`; auf einem echten Server ersetzen Sie Benutzer, Host und Pfad. (Für den Test wurden außerdem Schlüsseldatei und `known_hosts`-Datei per Option angegeben, was hier zur Lesbarkeit weggelassen ist.) Beim ersten Mal fragt `scp` nach dem Vertrauen in den Host (Abschnitt 9.7) und anschließend, falls nötig, nach dem Passwort oder verwendet einen Schlüssel. Beachten Sie die Schreibweise des Ziels: `host:pfad` mit Doppelpunkt; ohne Doppelpunkt kopiert `scp` nur lokal in eine Datei namens `root@127.0.0.1`.

> **Ergänzung aus der Nachrecherche**
>
> Stand der Abfrage 24.10.2026: Ein Bericht über OpenSSH 9.0 (rubenerd.com, Drittquelle) nennt, dass `scp(1)` ab dieser Version standardmäßig das *SFTP-Protokoll* statt des alten SCP/RCP-Protokolls verwendet; das beseitige die „heiklen und brüchigen“ Quoting-Probleme der Shell-Zeichen in Dateinamen. Wer das alte Verhalten braucht, kann es mit der Option `-O` erzwingen. Für den Anwender bleibt die Bedienung gleich. Die Seite nennt kein Erscheinungsdatum; die Version des Testsystems (OpenSSH 9.6) liegt über 9.0.

Webinhalte lädt man mit `wget` oder `curl` herunter. `wget URL` speichert die Datei im aktuellen Verzeichnis, `-O name` gibt einen Dateinamen vor, `-c` setzt einen abgebrochenen Download fort, `-r` lädt rekursiv. `curl` ist vielseitiger: Es gibt die Antwort standardmäßig auf der Standardausgabe aus; mit `-O` speichert es unter dem Namen der Quelle, mit `-o name` unter einem eigenen Namen, `-L` folgt Weiterleitungen, `-f` behandelt Serverfehler als Fehler (wichtig in Skripten), `-s` unterdrückt die Fortschrittsanzeige, `-S` zeigt trotzdem Fehler, `-I` holt nur die Kopfzeilen. Die Kombination `curl -fsSL URL` ist in Anleitungen verbreitet.

Eine Sicherheitsfrage verdient eigene Aufmerksamkeit: Heruntergeladene Dateien sollte man auf Integrität prüfen. Viele Anbieter nennen Prüfsummen (SHA-256) oder Signaturen; `sha256sum -c` vergleicht (Abschnitt 7.7). Und das berüchtigte Muster `curl ... | sudo bash` führt unbesehen fremden Code mit Administratorrechten aus; besser lädt man das Skript zuerst in eine Datei, liest es und führt es dann aus.

### Typische Fehler und Stolperfallen.

Falsch: `scp` mit kleinem `-p` für den Port zu verwenden (`-p` erhält Zeitstempel); bei `scp` und `sftp` heißt es `-P`, bei `ssh` `-p`. Falsch: FTP oder Telnet zu nutzen, weil „es schon immer ging“. Falsch: Datei- und Zielpfad zu verwechseln oder bestehende Dateien unbemerkt zu überschreiben: `scp` fragt nicht nach. Falsch: einen Download ohne Integritätsprüfung zu installieren. Falsch: mit `curl` ohne `-f` Fehlerseiten (404) als Datei zu speichern und in einem Skript für gültig zu halten.

### Praxisbezug.

Konfigurationsdateien, Logs und Sicherungen wandern täglich per `scp` oder `rsync` zwischen Rechnern. In Automatisierungen laufen Downloads mit `curl -fsSL` und anschließender Prüfsumme. Wo die Sicherheitsvorgaben es verlangen, ist die Verwendung unverschlüsselter Protokolle verboten (Abschnitt 10.7).

## 9.7 SSH Grundlagen

*SSH* (Secure Shell) ist das Standardverfahren, um einen entfernten Linux-Rechner über das Netz zu bedienen: verschlüsselt, mit Prüfung der Gegenseite und Anmeldung per Passwort oder, besser, per Schlüssel. Auf dem entfernten Rechner läuft der *SSH-Server* (`sshd`, Paket `openssh-server`), auf dem eigenen der *Client* (`ssh`, Paket `openssh-client`). Der Server lauscht standardmäßig auf Port 22. Die Anmeldung geschieht mit `ssh benutzer@host`; ohne Benutzername verwendet `ssh` den eigenen Benutzernamen, mit `-p` wählt man einen anderen Port. Ein Befehl am Ende führt ihn auf dem Server aus und beendet die Verbindung: `ssh benutzer@host uptime`.

Beim *ersten Verbindungsaufbau* zu einem Rechner zeigt SSH den *Fingerabdruck* (*Fingerprint*) seines *Host-Schlüssels* und fragt, ob man ihm vertraut. Der Host-Schlüssel identifiziert den *Server*: Jeder SSH-Server besitzt ein eigenes Schlüsselpaar, dessen öffentlicher Teil dem Client beim Verbinden gezeigt wird. Der Client merkt sich den Schlüssel in `~/.ssh/known_hosts` und prüft ihn bei jedem künftigen Verbinden. Ändert sich der Schlüssel unerwartet, warnt SSH laut („REMOTE HOST IDENTIFICATION HAS CHANGED“), weil das auf einen Angriff (jemand gibt sich als Server aus) oder auf eine Neuinstallation des Servers hindeuten kann. Deshalb ist es wichtig, den Fingerabdruck beim ersten Mal über einen zweiten Weg zu vergleichen, etwa mit der Ausgabe von `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub` auf dem Server.

```bash
$ ssh -p 2222 root@127.0.0.1 'echo verbunden als $(whoami) auf $(hostname -s)'
Warning: Permanently added '[127.0.0.1]:2222' (ED25519) to the list of known hosts.
verbunden als root auf vm
$ ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub          # auf dem Server
256 SHA256:2pMCLKfP6TuQB9mwQwyBsuepOUp1HPw7fWrf9Stguyk root@vm (ED25519)
$ ssh-keygen -lf ~/.ssh/known_hosts                         # beim Client gespeichert
256 SHA256:2pMCLKfP6TuQB9mwQwyBsuepOUp1HPw7fWrf9Stguyk |1|umY/...= (ED25519)
```

Der erste Aufruf verband sich mit dem Testserver und führte den Befehl aus; beim ersten Kontakt wurde der Host-Schlüssel gespeichert (in der Testumgebung wurde die Option `StrictHostKeyChecking=accept-new` verwendet, die neue Hosts ohne Rückfrage übernimmt, aber geänderte Schlüssel weiter ablehnt; im Alltag antworten Sie auf die Frage mit `yes`, nachdem Sie den Fingerabdruck geprüft haben). Der Fingerabdruck in `known_hosts` stimmt mit dem des Servers überein: Der Client hat dem richtigen Server vertraut. Bemerkenswert ist der Eintrag `|1|...` in `known_hosts`: Die Hostnamen sind dort *gehasht*, damit eine gestohlene Datei nicht verrät, welche Server man besucht. Einen veralteten Eintrag, etwa nach einer Neuinstallation, entfernt man mit `ssh-keygen -R host`.

**Schlüsselbasierte Anmeldung.** Passwörter lassen sich erraten und abfangen; ein Schlüsselpaar ist erheblich sicherer. Das Prinzip: Man erzeugt ein Paar aus *privatem* und *öffentlichem* Schlüssel. Der private Schlüssel bleibt geheim auf dem eigenen Rechner (und sollte durch eine Passphrase geschützt sein); der öffentliche wird auf dem Server in die Datei `~/.ssh/authorized_keys` des Zielbenutzers eingetragen. Beim Anmelden beweist der Client mit einer Signatur, dass er den privaten Schlüssel besitzt, ohne ihn zu übertragen. Moderne Schlüsselart ist `ed25519`.

```bash
$ ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519 -C "anna@beispiel"   # Passphrase eingeben!
$ ls -l ~/.ssh/id_ed25519*
-rw------- 1 anna anna  399 ... id_ed25519          # privat: nur Besitzer
-rw-r--r-- 1 anna anna   96 ... id_ed25519.pub      # oeffentlich
$ ssh-keygen -lf ~/.ssh/id_ed25519.pub
256 SHA256:ciqpYMQVF4N5LpkRrX38ws72sn3kyBMlzZK+Q/KRzYM test@beispiel (ED25519)
$ ssh-copy-id -i ~/.ssh/id_ed25519.pub anna@server     # Schluessel auf den Server bringen
$ ssh anna@server                                       # jetzt ohne Passwort, nur Passphrase
```

Der Befehl `ssh-keygen` legt zwei Dateien an. Auf dem Testsystem hatten sie die Rechte `600` (privat) und `644` (öffentlich); der private Schlüssel *muss* nur für den Besitzer lesbar sein, sonst weigert sich SSH, ihn zu verwenden. Die Größen und Zeitstempel der Beispielzeilen sind Platzhalter, der Fingerabdruck stammt von einem Testschlüssel. `ssh-copy-id` trägt den öffentlichen Schlüssel auf dem Server ein (es fragt dabei einmal nach dem Passwort; `ssh-copy-id` wurde auf dem Testsystem nicht ausgeführt, den Eintrag in `authorized_keys` habe ich dort von Hand vorgenommen). Danach genügt die Passphrase beziehungsweise bei einem Agenten (`ssh-agent`) gar keine Eingabe. Auf dem Server müssen `~/.ssh` die Rechte `700` und `authorized_keys` `600` haben und dem Benutzer gehören, sonst ignoriert `sshd` sie (Abschnitt 10.4).

Komfort bringt die Datei `~/.ssh/config`, in der man Verbindungen mit Kurznamen definiert. Das folgende Beispiel wurde so getestet, dass `ssh testserver` die Verbindung herstellte.

```bash
# ~/.ssh/config
Host testserver
    HostName 127.0.0.1
    Port 2222
    User root
    IdentityFile ~/.ssh/id_ed25519

$ ssh testserver                 # statt: ssh -p 2222 -i ~/.ssh/id_ed25519 root@127.0.0.1
$ ssh -G testserver | grep -E '^(hostname|port|user|identityfile) '
user root
hostname 127.0.0.1
port 2222
identityfile ~/.ssh/id_ed25519
```

Die Konfiguration fasst Adresse, Port, Benutzer und Schlüssel unter dem Namen `testserver` zusammen. Mit `ssh -G name` zeigt SSH, welche Einstellungen am Ende tatsächlich gelten, was bei Verwirrung um die Konfiguration sehr hilft. Ausführliche Fehlersuche ermöglicht `ssh -v` (mehr Details mit `-vv`, `-vvv`): Man sieht, welche Schlüssel angeboten werden und warum die Anmeldung scheitert. Die Meldung `Permission denied (publickey)` bedeutet, dass der Server keinen passenden Schlüssel akzeptiert hat; im Test entstand sie, als eine nicht vorhandene Schlüsseldatei angegeben wurde. Die Meldung `Connection refused` heißt, dass auf dem Port kein SSH-Server lauscht, was im Test beim Verbinden mit einem Rechner ohne `sshd` auftrat.

### Typische Fehler und Stolperfallen.

Falsch: die Warnung wegen eines geänderten Host-Schlüssels reflexartig zu ignorieren oder die Prüfung ganz abzuschalten (`StrictHostKeyChecking=no`); damit verliert SSH seinen Schutz vor Angreifern in der Mitte. Falsch: den *privaten* Schlüssel weiterzugeben, in ein Repository zu legen oder ohne Passphrase auf gemeinsam genutzten Rechnern zu speichern. Falsch: zu laxe Rechte auf `~/.ssh` und den Schlüsseldateien. Falsch: öffentlichen und privaten Schlüssel zu verwechseln; nur `.pub` geht auf den Server. Falsch: sich per Passwort als `root` anzumelden. Falsch: bei Zugriffsproblemen mit der Firewall zu experimentieren, statt `ssh -v` und das Serverprotokoll zu lesen.

### Praxisbezug.

SSH ist das Standardwerkzeug der Remote-Administration und Grundlage von `scp`, `sftp`, `rsync` und Git über SSH. Der Server selbst wird mit wenigen Einstellungen abgesichert: Passwort-Anmeldung und `root`-Login abschalten, nur Schlüssel zulassen, wer sich anmelden darf einschränken (Abschnitt 10.4). Bei jedem Server, auf den Sie sich zum ersten Mal verbinden, ist der Vergleich des Fingerabdrucks die kleine Übung, die Angriffe verhindert.

> **Merke**
>
> SSH: Host-Schlüssel identifiziert den *Server* (`known_hosts`), der Benutzer-Schlüssel authentifiziert den *Benutzer* (`authorized_keys`). Privater Schlüssel bleibt geheim (Rechte `600`, Passphrase), nur der öffentliche geht auf den Server.

## 9.8 Netzwerk-Troubleshooting

Netzwerkprobleme erscheinen als vage Beschwerden („Die Anwendung ist langsam“, „Ich komme nicht auf den Server“). Eine systematische Eingrenzung folgt einem *Schichtenmodell*, das die Kommunikation in Ebenen zerlegt. Die Idee: Jede Ebene baut auf der darunterliegenden auf; ist eine untere Ebene gestört, ist jede Prüfung darüber sinnlos. Deshalb prüft man von *unten nach oben* und hört beim ersten Fehler auf. Dieser Abschnitt enthält das ausführliche Schichtenmodell, auf das andere Module verweisen (Abschnitt 12.4).

Das *OSI-Modell* unterscheidet sieben Schichten. **Schicht 1, Bitübertragung:** Kabel, Stecker, Funk. Fragen: Steckt das Kabel? Leuchtet die Link-LED? Ist das WLAN verbunden? **Schicht 2, Sicherung:** Ethernet und WLAN, MAC-Adressen, VLANs, Switches. Fragen: Ist die Schnittstelle `UP`? Sieht man das Gateway in der Nachbartabelle (`ip neigh`)? Zählt `ip -s link` Fehler? **Schicht 3, Vermittlung:** IP-Adressen und Routing. Fragen: Hat die Schnittstelle eine gültige Adresse? Gibt es eine Standardroute? Antwortet das Gateway auf `ping`? Erreicht man eine Internetadresse? **Schicht 4, Transport:** TCP und UDP, Ports. Fragen: Lauscht der Dienst (`ss`)? Kann man den Port erreichen (`nc`, `curl`)? Blockiert eine Firewall? **Schichten 5 bis 7, Sitzung, Darstellung, Anwendung:** die Dienste selbst: DNS, HTTP, SSH, TLS-Zertifikate, Anmeldedaten, Fehlerseiten. Fragen: Löst der Name auf? Ist das Zertifikat gültig? Antwortet die Anwendung mit einem Fehlercode? In der Praxis fasst man 5 bis 7 oft zusammen, und DNS wird als Voraussetzung für Namen vor den Anwendungsfragen geprüft.

Für das Arbeiten am Linux-Rechner hat sich folgende Reihenfolge bewährt, die jeweils eine Schicht abdeckt. Sie ist zugleich die Grundlage des Skripts in Abschnitt 12.4:

1.  Schnittstelle und Adresse prüfen (`ip -br address`, Schichten 1 bis 3).

2.  Standardgateway prüfen: Route vorhanden, Gateway pingbar (`ip route`, `ping`).

3.  Routing ins Internet testen *per IP-Adresse*, ohne DNS (`ping 1.1.1.1` oder eine andere bekannte Adresse; Schicht 3).

4.  Namensauflösung testen (`getent hosts name`, `dig`; Schicht 7, DNS).

5.  Zielport testen (`nc -zv`, `curl`; Schicht 4).

6.  Anwendung prüfen: Statuscode, Zertifikat, Logs des Dienstes (`curl -v`, `journalctl`; Schichten 5 bis 7).

Das folgende Beispiel zeigt eine Eingrenzung mit echten Messungen. Zuerst testet es die Anwendung, dann eine bewusst falsche Ziel-IP und einen toten Port, damit die verschiedenen Fehlerbilder nebeneinander zu sehen sind.

```bash
$ curl -s -o /dev/null -w "HTTP %{http_code}, Verbindung %{time_connect}s, gesamt %{time_total}s\n" http://127.0.0.1:2024/
HTTP 200, Verbindung 0.000154s, gesamt 0.000284s
$ curl -sS -m 3 http://127.0.0.1:9/                 # kein Dienst auf Port 9
curl: (7) Failed to connect to 127.0.0.1 port 9 after 0 ms: Couldn't connect to server
$ curl -sS -m 3 http://192.0.2.77/                  # Adresse antwortet nicht
curl: (28) Connection timed out after 3002 milliseconds
$ ping -c 1 -W 1 192.0.2.77 | tail -1
1 packets transmitted, 0 received, 100% packet loss, time 0ms
```

Die drei Aufrufe unterscheiden sich im Fehlerbild. Der erste gelingt, und `time_connect` zeigt, wie lange der Verbindungsaufbau dauerte, gegenüber der Gesamtzeit; eine große Differenz zwischen Verbindung und gesamt weist auf einen langsamen *Server* (Anwendung) hin, eine große Verbindungszeit auf das *Netz*. Der zweite Aufruf endet sofort mit „Failed to connect“ (*Connection refused*): Die Adresse ist erreichbar, aber nichts lauscht. Der dritte läuft in einen Timeout: Es kommt keine Antwort, nicht einmal auf `ping`; Ursachen sind ein nicht vorhandener Rechner, ein Routingproblem oder eine Firewall, die Pakete *verwirft*. Der Unterschied *refused* gegen *timeout* ist einer der aussagekräftigsten Hinweise bei der Fehlersuche, denn er trennt „Dienst-Problem“ von „Weg-Problem“.

Eine Übersicht der typischen Meldungen hilft bei der Zuordnung:

| **Meldung**                            | **Bedeutung / nächste Prüfung**                                                  | **Schicht** |
|:---------------------------------------|:---------------------------------------------------------------------------------|:------------|
| Network is unreachable                 | Keine passende Route, meist fehlt das Gateway; `ip route` prüfen                  | 3           |
| No route to host                       | Ziel im lokalen Netz nicht erreichbar oder Firewall-Reject; `ip neigh`, Firewall  | 2 bis 3     |
| Connection timed out                   | Keine Antwort; Pakete werden verworfen oder Route fehlt; Firewall, Routing       | 3 bis 4     |
| Connection refused                     | Rechner erreichbar, aber kein Dienst auf dem Port; `ss` auf dem Zielrechner | 4           |
| Temporary failure in name resolution   | Kein DNS-Server erreichbar; `resolv.conf`, Netz                                      | 7 (DNS)     |
| Name or service not known              | Name existiert nicht oder ist falsch geschrieben; `getent`, `dig`           | 7 (DNS)     |
| Certificate verify failed / abgelaufen | Verbindung steht, Vertrauen fehlt; Zertifikat, Uhrzeit                           | 5 bis 7     |
| HTTP 5xx                               | Verbindung steht, Anwendung antwortet mit Fehler; Server-Log                     | 7           |

Zusätzlich gilt: Oft liegt die Ursache nicht „im Netzwerk“, sondern auf dem Zielrechner (Dienst gestoppt, voller Datenträger, Abschnitt 12.3) oder in einer *Firewall*, die Dienste nur für bestimmte Adressen zulässt (Abschnitt 10.5). Auch die *Uhrzeit* spielt eine Rolle: Zertifikatsprüfungen scheitern bei falscher Systemzeit. Bei sporadischen Fehlern helfen längere Messungen, etwa `ping -c 100` (Paketverlust) oder `mtr` (kombiniert `ping` und `traceroute`, falls installiert), und das Mitschneiden des Verkehrs mit `tcpdump`, was aber über Linux Essentials hinausgeht.

### Typische Fehler und Stolperfallen.

Falsch: auf der obersten Schicht zu beginnen (Anwendung neu starten, Zertifikate tauschen), obwohl das Kabel nicht steckt. Falsch: mehrere Dinge gleichzeitig zu ändern (Abschnitt 12.1). Falsch: DNS und Routing zu verwechseln: Funktioniert `ping 1.1.1.1`, aber nicht `ping name`, ist es DNS. Falsch: `ping` als alleiniges Kriterium zu nutzen, denn ICMP wird oft gefiltert. Falsch: ohne Dokumentation zu arbeiten: Wer die Ergebnisse jeder Stufe notiert, erspart sich und anderen Zeit.

### Praxisbezug.

Dieses Schema ist die Grundlage jeder Störungsbearbeitung im Netzwerkumfeld. Support-Teams fordern bei Tickets genau die Ergebnisse dieser Schritte, damit man weiß, welches Team zuständig ist: Netzwerk (Schicht 1 bis 3), Betriebssystem oder Firewall (Schicht 4) oder Anwendung (Schicht 7).

> **Merke**
>
> Von unten nach oben prüfen: Schnittstelle und Adresse, Gateway, Internet per IP, Namensauflösung, Port, Anwendung. *Refused* = erreichbar, aber kein Dienst. *Timeout* = keine Antwort (Weg oder Firewall). *Ping per IP* funktioniert, *per Name* nicht: DNS.

## Übungsaufgaben zu Modul 9

**Aufgabe 1.** Erklären Sie die Begriffe IP-Adresse, Subnetzmaske, Gateway und DNS-Server. Welche Funktion hat welches?

**Aufgabe 2.** Bestimmen Sie für `10.20.30.77/26`: Netzadresse, Broadcast-Adresse und die Zahl nutzbarer Hostadressen. Liegt `10.20.30.100` im selben Netz?

**Aufgabe 3.** Was ist der Unterschied zwischen TCP und UDP? Nennen Sie je ein Beispiel für ein Protokoll, das darauf aufsetzt, und die Standardports von SSH, HTTP, HTTPS und DNS.

**Aufgabe 4.** Praktisch: Ermitteln Sie mit `ip` die Adresse, das Netz und das Standardgateway Ihres Rechners und schreiben Sie die Befehle samt der Antwort auf.

**Aufgabe 5.** Erklären Sie, was die Zeile `hosts: files dns` in `/etc/nsswitch.conf` bedeutet und warum `getent hosts` und `dig` zu unterschiedlichen Ergebnissen kommen können.

**Aufgabe 6.** Praktisch: Starten Sie mit `python3 -m http.server 8099 --bind 127.0.0.1` einen Webserver. Zeigen Sie mit `ss`, dass er nur lokal lauscht, prüfen Sie ihn mit `curl` (Statuscode) und mit `nc`, und beenden Sie ihn wieder.

**Aufgabe 7.** Praktisch: Erzeugen Sie ein SSH-Schlüsselpaar vom Typ `ed25519`, zeigen Sie den Fingerabdruck, prüfen Sie die Dateirechte und erstellen Sie einen Eintrag für `~/.ssh/config`, der unter dem Namen `lab` den Host `192.0.2.10` mit dem Benutzer `anna` und diesem Schlüssel beschreibt.

**Aufgabe 8.** Praktisch und anspruchsvoll: Schreiben Sie ein Skript `netz-check.sh`, das nacheinander Gateway, eine Internetadresse, die Namensauflösung eines übergebenen Namens und den TCP-Port 443 prüft, je Schritt `OK` oder `FEHLER` ausgibt, beim ersten Fehler anhält und die wahrscheinliche Fehlerschicht nennt.

## Lösungen zu Modul 9

**Lösung 1.** Die IP-Adresse identifiziert eine Schnittstelle im Netz. Die Subnetzmaske (oder Präfixlänge) trennt Netz- und Hostanteil. Das Gateway ist der Router, über den man Ziele außerhalb des eigenen Netzes erreicht. Der DNS-Server übersetzt Namen in IP-Adressen.

**Lösung 2.** `/26` bedeutet 26 Netzbit, Maske `255.255.255.192`, Blockgröße 64. Die Adresse `.77` liegt im Block `.64` bis `.127`: Netzadresse `10.20.30.64`, Broadcast `10.20.30.127`, nutzbar sind 62 Hostadressen (`.65` bis `.126`). Die Adresse `10.20.30.100` liegt ebenfalls in diesem Block, also im selben Netz.

**Lösung 3.** TCP baut eine Verbindung auf und garantiert vollständige, geordnete Zustellung (zum Beispiel HTTP, SSH); UDP ist verbindungslos und ohne Garantie, dafür schnell (zum Beispiel DNS-Abfragen, Streaming). Ports: SSH 22, HTTP 80, HTTPS 443, DNS 53.

**Lösung 4.** Mit `ip -br address` (Adresse und Präfix, etwa `192.0.2.2/24`, daraus das Netz `192.0.2.0/24`) und `ip route` (die Zeile `default via ...` nennt das Gateway). Die Werte hängen von Ihrem Netz ab; auf dem Testsystem waren es `192.0.2.2/24` und das Gateway `192.0.2.1`.

**Lösung 5.** Die Zeile legt fest, dass Programme Namen zuerst in lokalen Dateien (`/etc/hosts`) und danach per DNS suchen. `getent hosts` folgt dieser Reihenfolge, `dig` fragt ausschließlich einen DNS-Server. Ein Name, der nur in `/etc/hosts` steht, wird deshalb von `getent` gefunden, von `dig` nicht.

**Lösung 6.** Eine mögliche Lösung:

```bash
python3 -m http.server 8099 --bind 127.0.0.1 >/dev/null 2>&1 &
sleep 1
ss -tlnp | grep 8099               # Local Address 127.0.0.1:8099 = nur lokal
curl -s -o /dev/null -w "%{http_code}\n" http://127.0.0.1:8099/    # 200
nc -zv -w1 127.0.0.1 8099          # succeeded
kill %1                            # Job beenden
```

Die Adresse `127.0.0.1:8099` in der `ss`-Ausgabe zeigt, dass der Dienst nur lokal erreichbar ist; mit `--bind 0.0.0.0` (Standard) lauschte er auf allen Schnittstellen. `kill %1` beendet den Hintergrundjob (Abschnitt 8.3). Alternativ beendet man den Prozess über seine PID, die `ss -tlnp` ausgibt.

**Lösung 7.** Eine mögliche Lösung:

```bash
ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519 -C "anna@beispiel"
ssh-keygen -lf ~/.ssh/id_ed25519.pub
stat -c '%a %n' ~/.ssh/id_ed25519 ~/.ssh/id_ed25519.pub     # 600 und 644
cat >> ~/.ssh/config <<'EOF'
Host lab
    HostName 192.0.2.10
    User anna
    IdentityFile ~/.ssh/id_ed25519
EOF
chmod 600 ~/.ssh/config
```

Der private Schlüssel erhält Rechte `600`, der öffentliche `644`. Die Konfigurationsdatei sollte ebenfalls nur für den Besitzer beschreibbar sein.

**Lösung 8.** Eine mögliche Lösung:

```bash
#!/bin/bash
# netz-check.sh - schrittweise Eingrenzung, haelt beim ersten Fehler an
name="${1:?Namen angeben, z. B. example.org}"
schritt() {   # Beschreibung, Schicht, Befehl...
    local text="$1" schicht="$2"; shift 2
    if "$@" >/dev/null 2>&1; then echo "OK      $text"
    else echo "FEHLER  $text  (wahrscheinlich Schicht $schicht)"; exit 1; fi
}
gw=$(ip route | awk '/^default/ {print $3; exit}')
[ -n "$gw" ] || { echo "FEHLER  kein Standardgateway (Schicht 3)"; exit 1; }
schritt "Gateway $gw erreichbar"       "2-3" ping -c 2 -W 2 "$gw"
schritt "Internet per IP (1.1.1.1)"    "3"   ping -c 2 -W 2 1.1.1.1
schritt "Name $name aufloesbar"        "7 (DNS)" getent hosts "$name"
schritt "TCP $name:443 erreichbar"     "4"   timeout 5 bash -c "exec 3<>/dev/tcp/$name/443"
echo "Alle Stufen in Ordnung."
```

Die Funktion `schritt` führt den übergebenen Befehl still aus und wertet den Exit Code aus. Bei einem Fehler nennt sie die wahrscheinliche Schicht und beendet das Skript, damit nicht nachfolgende, sinnlose Prüfungen folgen. Das Gateway wird zuerst aus der Routingtabelle gelesen; fehlt es, ist die Diagnose bereits eindeutig. Im geschützten Testsystem ohne Internet bricht das Skript bei Schritt 2 oder 3 ab, in einem normalen Netz sollte es alle Stufen bestehen.
