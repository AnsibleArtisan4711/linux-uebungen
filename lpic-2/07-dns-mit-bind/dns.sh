#!/usr/bin/env bash
# Modul 7: DNS mit BIND 9: Zonen, Übertragung, Cache und Weiterleitung, DNSSEC-Grundlagen, Prüfung. Zwei named-Instanzen auf 127.0.0.1:5301/5302 (nur im Sandkasten).
. "$(dirname "$0")/../lab.sh"
lab_up
stopn() { pkill -f "named -u root" 2>/dev/null; }
step "1. DNS-Grundlagen: Datensätze und Abfrage der Standardwerkzeuge"
run "getent hosts localhost | head -1"
run "dig -v 2>&1"
run "dig +short -t A example.invalid @127.0.0.1 -p 5399 +time=1 +tries=1 2>&1 | head -1"
step "2. BIND installieren und Aufbau: Pakete und Dateien"
run "command -v named rndc named-checkconf named-checkzone dig | sed 's|.*/||' | tr '\n' ' '; echo"
run "ls /etc/bind/named.conf /etc/bind/named.conf.options /etc/bind/named.conf.local"
run "named-checkconf -p /etc/bind/named.conf >/dev/null 2>&1 && echo 'Standardkonfiguration in Ordnung'"
step "3. Zonendatei: Primärserver für lab.example"
mkdir -p p1 p2
cat > p1/lab.example.zone <<'ZONE'
$TTL 3600
@   IN SOA ns1.lab.example. admin.lab.example. ( 2026112501 3600 900 604800 300 )
    IN NS  ns1.lab.example.
    IN NS  ns2.lab.example.
    IN MX  10 mail.lab.example.
ns1  IN A 192.0.2.10
ns2  IN A 192.0.2.11
www  IN A 192.0.2.20
mail IN A 192.0.2.25
web  IN CNAME www
ZONE
cat > p1/2.0.192.in-addr.arpa.zone <<'ZONE'
$TTL 3600
@   IN SOA ns1.lab.example. admin.lab.example. ( 2026112501 3600 900 604800 300 )
    IN NS  ns1.lab.example.
20  IN PTR www.lab.example.
ZONE
run "named-checkzone lab.example p1/lab.example.zone"
run "named-checkzone 2.0.192.in-addr.arpa p1/2.0.192.in-addr.arpa.zone"
cat > p1/kaputt.zone <<'ZONE'
$TTL 3600
@   IN SOA ns1.lab.example. admin.lab.example. ( 1 3600 900 604800 300 )
www IN A 192.0.2.300
ZONE
run "named-checkzone lab.example p1/kaputt.zone 2>&1 | head -2"
step "4. Primärserver starten (Port 5301) und abfragen"
cat > p1/named.conf <<CONF
options { directory "$W/p1"; listen-on port 5301 { 127.0.0.1; }; listen-on-v6 { none; }; pid-file "$W/p1.pid"; session-keyfile "$W/p1.key";
  recursion no; allow-transfer { 127.0.0.1; }; also-notify { 127.0.0.1 port 5302; }; dnssec-validation no; };
zone "lab.example" { type primary; file "lab.example.zone"; };
zone "2.0.192.in-addr.arpa" { type primary; file "2.0.192.in-addr.arpa.zone"; };
CONF
run "named-checkconf p1/named.conf && echo Konfiguration-OK"
bgstart p1 5301 named -u root -c $W/p1/named.conf -g
run "dig +short @127.0.0.1 -p 5301 www.lab.example A"
run "dig +short @127.0.0.1 -p 5301 web.lab.example CNAME"
run "dig +short @127.0.0.1 -p 5301 lab.example MX"
run "dig +short @127.0.0.1 -p 5301 -x 192.0.2.20"
run "dig @127.0.0.1 -p 5301 nichtda.lab.example A | grep -E 'status:' | sed 's/.*status: \\([A-Z]*\\).*/Status: \\1/'"
run "dig @127.0.0.1 -p 5301 www.lab.example A | grep -oE 'flags: [a-z ]+' "
step "5. Zonenübertragung: Zweitserver (Port 5302)"
cat > p2/named.conf <<CONF
options { directory "$W/p2"; listen-on port 5302 { 127.0.0.1; }; listen-on-v6 { none; }; pid-file "$W/p2.pid"; session-keyfile "$W/p2.key";
  recursion no; dnssec-validation no; };
zone "lab.example" { type secondary; primaries { 127.0.0.1 port 5301; }; file "lab.example.sec"; };
CONF
bgstart p2 5302 named -u root -c $W/p2/named.conf -g
sleep 3
run "dig +short @127.0.0.1 -p 5302 www.lab.example A"
run "dig +short @127.0.0.1 -p 5302 lab.example SOA | awk '{print \$3}' | sed 's/^/Seriennummer am Zweitserver: /'"
run "dig @127.0.0.1 -p 5301 lab.example AXFR | grep -c 'IN' | sed 's/^/Datensätze in der Übertragung: /'"
run "ls p2 | tr '\n' ' '; echo"
step "6. Cache und Weiterleitung: Zwischenspeicher-Server auf Port 5303 leitet an 5301 weiter"
mkdir -p p3
cat > p3/named.conf <<CONF
options { directory "$W/p3"; listen-on port 5303 { 127.0.0.1; }; listen-on-v6 { none; }; pid-file "$W/p3.pid"; session-keyfile "$W/p3.key";
  recursion yes; allow-recursion { 127.0.0.1; }; forwarders { 127.0.0.1 port 5301; }; forward only; dnssec-validation no; };
CONF
run "named-checkconf p3/named.conf && echo Konfiguration-OK"
bgstart p3 5303 named -u root -c $W/p3/named.conf -g
run "dig @127.0.0.1 -p 5303 www.lab.example A +noall +answer +comments | grep -E 'flags|IN' | sed 's/;; .*flags: \\([a-z ]*\\);.*/flags: \\1/'"
sleep 2
run "dig @127.0.0.1 -p 5303 www.lab.example A +noall +answer | awk '{print \"TTL im Cache:\", \$2}'"
run "dig @127.0.0.1 -p 5303 www.lab.example A +noall +answer | awk '{print (\$2 < 3600 ? \"aus dem Cache (TTL < 3600)\" : \"frisch\")}'"
step "7. Zonenänderung und Benachrichtigung"
sed -i 's/2026112501/2026112502/; s/^www  IN A 192.0.2.20/www  IN A 192.0.2.21/' p1/lab.example.zone
run "named-checkzone lab.example p1/lab.example.zone | tail -1"
run "rndc -h 2>&1 | head -1 | cut -c1-40"
kill -HUP $(cat $W/p1.pid); sleep 3
run "dig +short @127.0.0.1 -p 5301 www.lab.example A"
run "dig +short @127.0.0.1 -p 5302 www.lab.example A"
step "8. DNSSEC-Grundlagen: Schlüssel erzeugen und Zone signieren (Schlüsselnummern sind zufällig)"
cd p1
run "dnssec-keygen -a ECDSAP256SHA256 -f KSK -n ZONE lab.example 2>/dev/null | sed -E 's/\\+013\\+[0-9]+/+013+<Nummer>/'"
run "dnssec-keygen -a ECDSAP256SHA256 -n ZONE lab.example 2>/dev/null | sed -E 's/\\+013\\+[0-9]+/+013+<Nummer>/'"
run "ls | grep -c '^Klab.example.*key' | sed 's/^/öffentliche Schlüsseldateien: /'"
run "dnssec-signzone -S -o lab.example -K . -N increment lab.example.zone 2>&1 | tail -2"
run "grep -c RRSIG lab.example.zone.signed | sed 's/^/Zeilen mit RRSIG: /'"
run "grep -c DNSKEY lab.example.zone.signed | sed 's/^/Zeilen mit DNSKEY: /'"
run "ls dsset-lab.example. | sed 's/^/DS-Datei für die übergeordnete Zone: /'"
cd ..
step "9. Testen und Fehlersuche: dig, host, named-checkconf"
run "host -p 5301 www.lab.example 127.0.0.1 2>&1 | tail -1"
run "dig @127.0.0.1 -p 5301 www.fremd.example A | grep -E 'status:' | sed 's/.*status: \\([A-Z]*\\).*/Status ohne Zone und ohne Rekursion: \\1/'"
run "dig +time=1 +tries=1 @127.0.0.1 -p 5399 www.lab.example 2>&1 | grep -E 'no servers|timed out' | head -1"
stopn; sleep 1
