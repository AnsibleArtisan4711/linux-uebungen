#!/usr/bin/env bash
# Modul 6: Netzwerksicherheit: Härtung, nftables, Suricata, WireGuard-Schlüssel, Routing-Schutz, Angriffsmuster, Portscan. Zwei Namensräume (ns6s = Server 10.60.0.1, ns6c = Client 10.60.0.2). Alles unter /tmp/lpic3.
. "$(dirname "$0")/../lab.sh"
lab_up
stopall() { pkill -f 'http.server 8080' 2>/dev/null; pkill -x tcpdump 2>/dev/null; ip netns del ns6s 2>/dev/null; ip netns del ns6c 2>/dev/null; }
trap 'stopall; lab_down >/dev/null 2>&1' EXIT
ip netns add ns6s; ip netns add ns6c; ip link add va type veth peer name vb; ip link set va netns ns6s; ip link set vb netns ns6c
ip -n ns6s addr add 10.60.0.1/24 dev va; ip -n ns6c addr add 10.60.0.2/24 dev vb; ip -n ns6s link set va up; ip -n ns6c link set vb up; ip -n ns6s link set lo up
(ip netns exec ns6s python3 -m http.server 8080 --bind 10.60.0.1 >/dev/null 2>&1 &)
for i in $(seq 1 20); do ip netns exec ns6s ss -ltn | grep -q ':8080 ' && break; sleep 0.3; done
step "1. Netzwerk-Härtung: Kernel-Parameter und lauschende Dienste"
run "sysctl net.ipv4.tcp_syncookies net.ipv4.conf.all.accept_redirects net.ipv4.conf.all.send_redirects net.ipv4.icmp_echo_ignore_broadcasts 2>&1 | tr -s ' '"
run "ip netns exec ns6s ss -ltn | awk 'NR>1 {print \$4}' | tr '\n' ' '; echo"
step "2. Paketfilter: Server mit Standard-Verwerfen, Ausnahme für Port 8080 und Ping mit Begrenzung"
cat > fw.nft <<'NFT'
table inet filter {
  chain input {
    type filter hook input priority 0; policy drop;
    iif lo accept
    ct state established,related accept
    tcp dport 8080 ip saddr 10.60.0.0/24 accept
    icmp type echo-request limit rate 5/second accept
    counter drop comment "verworfen"
  }
}
NFT
run "ip netns exec ns6s nft -c -f fw.nft && echo Syntax-OK"
ip netns exec ns6s nft -f fw.nft
run "ip netns exec ns6c curl -s -o /dev/null -w '%{http_code}\n' --max-time 3 http://10.60.0.1:8080/"
run "ip netns exec ns6c curl -s -o /dev/null -w '%{http_code}\n' --max-time 2 http://10.60.0.1:8081/ ; echo curl-Rückgabewert \$?"
run "ip netns exec ns6c ping -c3 -i 0.2 -W1 10.60.0.1 | grep transmitted | sed 's/, time.*//'"
run "ip netns exec ns6s nft list chain inet filter input | grep -E 'policy|dport|limit|drop' | sed 's/^\s*//'"
run "ip netns exec ns6s nft list chain inet filter input | awk '/drop comment/ {for (i=1;i<=NF;i++) if (\$i==\"packets\") print (\$(i+1)>0 ? \"Zähler der Verwerfen-Regel steht über 0: ja\" : \"Zähler der Verwerfen-Regel steht über 0: nein\")}'"
step "3. Netzwerk-IDS mit Suricata: Mitschnitt auslesen und eine eigene Regel anwenden"
(ip netns exec ns6s timeout 5 tcpdump -Z root -U -n -i va -w c.pcap tcp port 8080 >/dev/null 2>&1 &); sleep 1
ip netns exec ns6c curl -s -o /dev/null http://10.60.0.1:8080/geheim/x; ip netns exec ns6c curl -s -o /dev/null http://10.60.0.1:8080/normal; sleep 1.5; pkill -x tcpdump; sleep 0.5
echo 'alert http any any -> any any (msg:"LAB Zugriff auf /geheim"; http.uri; content:"/geheim"; sid:1000001; rev:1;)' > lokal.rules
run "suricata -T -S lokal.rules -c /etc/suricata/suricata.yaml 2>&1 | grep -E 'Configuration provided was successfully loaded|ERROR|Error' | head -1 | sed 's/^[0-9\/ :-]*- <[A-Za-z]*> - //'"
mkdir out; suricata -r c.pcap -S lokal.rules -l out -k none --runmode single >/dev/null 2>&1
run "grep -c . out/fast.log | sed 's/^/Alarme: /'; sed 's/^.*\[\*\*\] \[[0-9:]*\] //; s/ \[\*\*\].*//' out/fast.log"
run "grep -o '\"event_type\":\"[a-z]*\"' out/eve.json | sort | uniq -c | sort -k1,1nr -k2 | head -3 | tr -s ' '"
step "4. VPN: WireGuard-Schlüssel erzeugen und Konfiguration prüfen"
run "ip link add wg0 type wireguard 2>&1 | head -1"
umask 077; wg genkey > priv.key; wg pubkey < priv.key > pub.key; wg genpsk > psk.key
run "wc -c < pub.key | sed 's/^/Länge des öffentlichen Schlüssels (mit Zeilenende): /'"
cat > wg0.conf <<CONF
[Interface]
PrivateKey = $(cat priv.key)
Address = 10.99.0.1/24
ListenPort = 51820
[Peer]
PublicKey = $(wg genkey | wg pubkey)
PresharedKey = $(cat psk.key)
AllowedIPs = 10.99.0.2/32
CONF
run "wg-quick strip ./wg0.conf | grep -vE 'PrivateKey|PresharedKey|PublicKey' | tr '\n' ';'; echo"
umask 022
run "openvpn --version | head -1 | cut -d' ' -f1,2"
step "5. Sicheres Routing: Weiterleitung, Quelladressprüfung, Anti-Spoofing-Regel"
run "ip netns exec ns6s sysctl -n net.ipv4.ip_forward net.ipv4.conf.all.rp_filter | tr '\n' ' '; echo"
ip netns exec ns6s sysctl -qw net.ipv4.conf.all.rp_filter=1
run "ip netns exec ns6s sysctl -n net.ipv4.conf.all.rp_filter"
cat > antispoof.nft <<'NFT'
table inet routing {
  chain prerouting {
    type filter hook prerouting priority -300; policy accept;
    fib saddr . iif oif missing counter drop
  }
}
NFT
run "ip netns exec ns6s nft -c -f antispoof.nft && echo Syntax-OK"
step "6. Typische Angriffe: Anmeldeversuche erkennen (fail2ban-regex)"
printf 'Nov 25 10:00:01 vm sshd[1]: Failed password for root from 192.0.2.5 port 40000 ssh2\nNov 25 10:00:03 vm sshd[1]: Failed password for ana from 192.0.2.5 port 40001 ssh2\nNov 25 10:00:05 vm sshd[1]: Accepted password for ben from 192.0.2.9 port 40002 ssh2\nNov 25 10:00:07 vm sshd[1]: Failed password for root from 192.0.2.6 port 40003 ssh2\n' > auth.log
run "fail2ban-regex auth.log 'Failed password for \\S+ from <HOST> port' 2>&1 | grep -E '^Lines|Failregex'"
run "awk '/Failed password/ {a[\$11]++} END {for (i in a) print i, a[i]}' auth.log | sort"
step "7. Schwachstellenanalyse: Portscan und Diensterkennung mit nmap"
ip netns exec ns6s nft flush ruleset
run "ip netns exec ns6c nmap -sT -sV -p 8079-8081 --open 10.60.0.1 2>&1 | grep -E '^[0-9]+/tcp' | sed 's/ *(Python.*//' | tr -s ' '"
run "ip netns exec ns6c nmap -sn 10.60.0.1 2>&1 | grep -E 'Host is up|Nmap done' | sed 's/ (.*//; s/ scanned in.*//' | head -2"
step "8. Fehlersuche: nftables-Syntax, Suricata-Regel, WireGuard-Konfiguration, geschlossener Port"
printf 'table inet x {\n  chain c {\n    tcp dport 80 acept\n  }\n}\n' > falsch.nft
run "nft -c -f falsch.nft 2>&1 | head -1 | sed 's|/tmp/lpic3/||'"
echo 'alert http any any -> any any (msg:"kaputt"; content:"x" sid:1;)' > kaputt.rules
run "suricata -T -S kaputt.rules -c /etc/suricata/suricata.yaml 2>&1 | grep -iE 'error|invalid' | head -1 | sed 's/^[0-9\/ :-]*- <[A-Za-z]*> - //' | cut -c1-90"
printf '[Interface]\nPrivateKey = nichtgueltig\n' > wgfalsch.conf
run "echo nichtgueltig | wg pubkey 2>&1; echo Rückgabewert \${PIPESTATUS[1]}"
run "ip netns exec ns6c curl -s -o /dev/null --max-time 2 http://10.60.0.1:8099/; echo curl-Rückgabewert \$?"
