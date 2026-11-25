#!/usr/bin/env bash
# Modul 11: Netzwerk: Adressen, Routen, Namensauflösung, Werkzeuge. Zwei Netzwerk-Namensräume (Router in der Mitte), verbunden mit virtuellen Leitungen; das echte Netz wird nicht angefasst.
. "$(dirname "$0")/../lab.sh"
nsclean() { for n in lpa lpr lpb; do ip netns del $n 2>/dev/null; done; rm -rf /etc/netns/lpa; }
lab_up; nsclean
step "1. Aufbau: lpa (Client) - lpr (Router) - lpb (Server)"
ip netns add lpa; ip netns add lpr; ip netns add lpb
ip link add va type veth peer name ra; ip link add vb type veth peer name rb
ip link set va netns lpa; ip link set ra netns lpr; ip link set rb netns lpr; ip link set vb netns lpb
ip -n lpa addr add 192.168.10.2/24 dev va; ip -n lpr addr add 192.168.10.1/24 dev ra
ip -n lpr addr add 192.168.20.1/24 dev rb; ip -n lpb addr add 192.168.20.2/24 dev vb
for n in lpa lpr lpb; do ip -n $n link set lo up; done
for p in "lpa va" "lpr ra" "lpr rb" "lpb vb"; do set -- $p; ip -n $1 link set $2 up; done
run "ip -n lpa -br addr show dev va"
run "ip -n lpr -br addr | grep -v lo"
step "2. Ohne Weiterleitung und Route: Server unerreichbar"
run "ip netns exec lpa ping -c1 -W1 192.168.20.2 2>&1 | tail -2"
step "3. Standardroute und Weiterleitung einrichten"
cmd ip -n lpa route add default via 192.168.10.1
cmd ip -n lpb route add default via 192.168.20.1
run "ip netns exec lpr sysctl -w net.ipv4.ip_forward=1"
run "ip -n lpa route"
run "ip -n lpa route get 192.168.20.2"
run "ip netns exec lpa ping -c2 -W1 192.168.20.2 2>&1 | grep -E 'transmitted|ttl' | sed 's/time=.*//; s/, time [0-9a-z]*//'"
step "4. Werkzeuge: ss, ip neigh, traceroute"
(ip netns exec lpb python3 -c "import socketserver, http.server as h; socketserver.TCPServer(('192.168.20.2', 8080), h.SimpleHTTPRequestHandler).serve_forever()" >$W/http.log 2>&1 &)
sleep 2
run "ip netns exec lpb ss -ltn | awk '/8080/ {print \$1, \$4}'"
run "ip netns exec lpa python3 -c \"import urllib.request as u; print(u.urlopen('http://192.168.20.2:8080/', timeout=3).status)\""
run "ip netns exec lpa traceroute -n -m3 -w1 192.168.20.2 2>&1 | awk 'NR>1 {print \$1, \$2}'"
run "ip -n lpa neigh | awk '{print \$1, \$3, \$NF}'"
pkill -f 'serve_forever' 2>/dev/null
step "5. Namensauflösung: /etc/hosts, nsswitch.conf, resolv.conf (nur im Namensraum lpa)"
mkdir -p /etc/netns/lpa
echo '192.168.20.2 server.lab.example' > /etc/netns/lpa/hosts
printf 'nameserver 192.0.2.53\nsearch lab.example\n' > /etc/netns/lpa/resolv.conf
run "ip netns exec lpa getent hosts server.lab.example"
run "ip netns exec lpa cat /etc/resolv.conf"
run "grep '^hosts:' /etc/nsswitch.conf"
run "ip netns exec lpa host -W1 unbekannt.example 2>&1 | head -2"
step "6. Hostname"
run "hostname | sed 's/.*/<Rechnername>/'; cat /etc/hostname 2>/dev/null | wc -l"
nsclean
