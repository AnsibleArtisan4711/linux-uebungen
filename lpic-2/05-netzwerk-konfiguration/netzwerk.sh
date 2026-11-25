#!/usr/bin/env bash
# Modul 5: Erweiterte Netzwerkkonfiguration in Namensräumen: IPv4/IPv6, Routing, Bridge, VLAN, Bonding, Firewall, Diagnose. Das echte Netz bleibt unberührt.
. "$(dirname "$0")/../lab.sh"
nsclean() { for n in n5a n5r n5b; do ip netns del $n 2>/dev/null; done; }
lab_up; nsclean
step "1. Aufbau: zwei Rechner und ein Router, drei Namensräume"
ip netns add n5a; ip netns add n5r; ip netns add n5b
ip link add a0 type veth peer name r0; ip link add b0 type veth peer name r1
ip link set a0 netns n5a; ip link set r0 netns n5r; ip link set r1 netns n5r; ip link set b0 netns n5b
ip -n n5a addr add 10.50.1.2/24 dev a0; ip -n n5r addr add 10.50.1.1/24 dev r0
ip -n n5r addr add 10.50.2.1/24 dev r1; ip -n n5b addr add 10.50.2.2/24 dev b0
for n in n5a n5r n5b; do ip -n $n link set lo up; done
for p in "n5a a0" "n5r r0" "n5r r1" "n5b b0"; do set -- $p; ip -n $1 link set $2 up; done
ip -n n5a route add default via 10.50.1.1; ip -n n5b route add default via 10.50.2.1
ip netns exec n5r sysctl -qw net.ipv4.ip_forward=1
run "ip netns exec n5a ping -c1 -W1 10.50.2.2 | grep -E 'ttl|transmitted' | sed 's/time=.*//; s/, time.*//'"
step "2. IPv6 und Adressen: Kurzschreibweise und Unicast-Typen (IPv6 ist im Container teils deaktiviert)"
run "python3 -c \"import ipaddress as i; a=i.ip_address('2001:db8:0:0:0:0:0:1'); print(a, a.exploded)\""
run "python3 -c \"import ipaddress as i; n=i.ip_network('2001:db8:10::/48'); print(n.num_addresses == 2**80, next(n.subnets(new_prefix=64)))\""
run "[ -d /proc/sys/net/ipv6 ] && echo 'IPv6 im Kernel vorhanden' || echo 'kein /proc/sys/net/ipv6: IPv6 im Container nicht verfügbar'"
step "3. Erweitertes Routing: statische Route, Policy-Routing, Tabelle"
ip -n n5a addr add 10.50.9.1/32 dev lo
run "ip -n n5a route add 10.60.0.0/24 via 10.50.1.1 && ip -n n5a route show | sed -n '2,3p'"
run "ip -n n5a rule add from 10.50.9.1 table 100 && ip -n n5a route add default via 10.50.1.1 table 100 && ip -n n5a rule | head -3"
run "ip -n n5a route show table 100"
run "ip -n n5a route get 10.50.2.2 | head -1 | sed 's/ uid.*//'"
step "4. Bonding, Bridge und VLAN: Befehle und Ergebnis im Container (Bridge geht, Bonding und VLAN gehen nicht)"
cat <<'TXT'
# Auf einer VM mit passendem Kernel (hier nicht ausgeführt):
#   ip link add bond0 type bond mode active-backup miimon 100
#   ip link add br0 type bridge
#   ip link add link eth0 name eth0.10 type vlan id 10
TXT
run "ip -n n5r link add bond0 type bond mode active-backup miimon 100 2>&1 | head -1"
ip -n n5r link add x0 type veth peer name x1
run "ip -n n5r link add br0 type bridge && ip -n n5r link set x0 master br0 && ip -n n5r -d link show br0 | grep -oE 'bridge forward_delay [0-9]+' | head -1"
run "ip netns exec n5r bridge link show | grep -oE 'master br0 state [a-z]+'"
run "ip -n n5r link add link r0 name r0.10 type vlan id 10 2>&1 | head -1"
run "[ -d /proc/net/bonding ] && echo vorhanden || echo 'kein /proc/net/bonding: Bonding-Treiber fehlt'"
cat > bond-beispiel.netplan <<'YAML'
network:
  version: 2
  bonds:
    bond0:
      interfaces: [eth1, eth2]
      parameters: {mode: active-backup, mii-monitor-interval: 100}
  vlans:
    vlan10: {id: 10, link: bond0}
YAML
run "python3 -c \"import yaml,sys; d=yaml.safe_load(open('bond-beispiel.netplan')); print(sorted(d['network']))\" 2>&1 | tail -1"
step "5. Firewall und Verbindungsverfolgung (nftables im Namensraum)"
cat > fw.nft <<'NFT'
table inet filter {
  chain forward {
    type filter hook forward priority 0; policy accept;
    ip daddr 10.50.2.2 tcp dport 8080 drop
  }
}
NFT
run "ip netns exec n5r nft -c -f fw.nft && echo Syntax-OK"
run "ip netns exec n5r nft -f fw.nft && ip netns exec n5r nft list chain inet filter forward | sed -n '2,5p'"
run "ip netns exec n5r iptables -S 2>&1 | head -2"
step "6. Diagnose: ARP, Ports, Messung mit traceroute und tcpdump (kurz)"
(ip netns exec n5b python3 -c "import socketserver, http.server as h; socketserver.TCPServer(('10.50.2.2', 8080), h.SimpleHTTPRequestHandler).serve_forever()" >$W/http.log 2>&1 &)
(ip netns exec n5b python3 -c "import socketserver, http.server as h; socketserver.TCPServer(('10.50.2.2', 8081), h.SimpleHTTPRequestHandler).serve_forever()" >$W/http2.log 2>&1 &)
sleep 2
run "ip netns exec n5a python3 -c \"import urllib.request as u; print(u.urlopen('http://10.50.2.2:8081/', timeout=3).status)\""
run "ip netns exec n5a python3 -c \"import urllib.request as u; u.urlopen('http://10.50.2.2:8080/', timeout=2)\" 2>&1 | tail -1 | cut -c1-40; ip netns exec n5r nft list chain inet filter forward | grep -c drop | sed 's/^/Regeln mit drop: /'"
run "ip netns exec n5a traceroute -n -m3 -w1 10.50.2.2 2>&1 | awk 'NR>1 {print \$1, \$2}'"
run "ip -n n5a neigh | awk '{print \$1, \$NF}'"
run "ip netns exec n5r timeout 3 tcpdump -n -i r0 -c 2 icmp 2>&1 | grep -c 'ICMP' | sed 's/.*/ICMP-Pakete mitgeschnitten: &/' & sleep 1; ip netns exec n5a ping -c2 -W1 10.50.2.2 >/dev/null; wait"
step "7. Fehlersuche: Route entfernt, Fehler eingrenzen"
run "ip -n n5b route del default; ip netns exec n5a ping -c1 -W1 10.50.2.2 2>&1 | grep -E 'transmitted' | sed 's/, time.*//'"
run "ip -n n5b route show | head -2"
run "ip -n n5b route add default via 10.50.2.1; ip netns exec n5a ping -c1 -W1 10.50.2.2 2>&1 | grep -E 'transmitted' | sed 's/, time.*//'"
pkill -f "TCPServer(('10.50.2.2'" 2>/dev/null; nsclean
