#!/usr/bin/env bash
# Modul 12 (Priorität 3): Wiederholung und Abschluss-Labor. Befehlsübersicht, Konfigurationsprüfer, ein kleines Gesamtlabor (DNS-Name -> Webserver hinter einem Router) und Fehlersuche mit eingebauten Fehlern. Keine Prüfungsfragen.
. "$(dirname "$0")/../lab.sh"
lab_up; chmod 755 $W
nsclean() { for n in lr lc ls; do ip netns del $n 2>/dev/null; done; }
cleanup() { pkill -f 'named -u root' 2>/dev/null; pkill -f http.server 2>/dev/null; nsclean; lab_down >/dev/null 2>&1; }
trap cleanup EXIT; nsclean
step "1. Befehlsübersicht: Welche Werkzeuge des Kurses sind vorhanden? (Wiederholung der Module 2 bis 11)"
printf '%s\n' "2:vmstat,iostat,mpstat,sar" "3:sysctl,modprobe,cpio,mkinitramfs" "4:mkfs.ext4,mkfs.xfs,mdadm,pvcreate,vgcreate,lvcreate" "5:ip,bridge,nft,tcpdump,traceroute" "6:gcc,make,ldconfig,rsync,tar" "7:named,named-checkconf,named-checkzone,dig,rndc" "8:apache2ctl,squid,nginx" "9:smbd,testparm,smbclient,exportfs" "10:dhcpd,pamtester,slapd,ldapsearch" "11:postfix,doveconf,vsftpd,sshd,openvpn" > werkzeuge.txt
run "while IFS=: read m l; do fehlt=''; for c in \$(echo \$l | tr , ' '); do command -v \$c >/dev/null || fehlt=\"\$fehlt \$c\"; done; echo \"Modul \$m: \${fehlt:- alle vorhanden}\"; done < werkzeuge.txt | sed 's/: /:/'"
step "2. Konfigurationsprüfer: ein Befehl je Dienst (Syntax prüfen, bevor man neu lädt)"
printf 'options { directory "/tmp"; };\n' > named.conf
printf 'events {}\nhttp { server { listen 127.0.0.1:8099; } }\n' > nginx.conf
printf '[global]\n  workgroup = LAB\n' > smb.conf
printf 'subnet 10.1.0.0 netmask 255.255.255.0 { range 10.1.0.10 10.1.0.20; }\n' > dhcpd.conf
printf 'Port 2222\nListenAddress 127.0.0.1\n' > sshd.conf
printf 'ana ALL=(root) /usr/bin/systemctl status ssh\n' > sudoers.test
printf 'ServerRoot "/tmp"\nListen 127.0.0.1:8098\n' > apache.conf
run "named-checkconf named.conf && echo 'named:   OK'"
run "nginx -t -c $W/nginx.conf 2>&1 | grep -c 'syntax is ok' | sed 's/^1$/nginx:   OK/'"
run "testparm -s smb.conf >/dev/null 2>&1 && echo 'samba:   OK'"
run "dhcpd -t -cf dhcpd.conf >/dev/null 2>&1 && echo 'dhcpd:   OK'"
run "sshd -t -f $W/sshd.conf >/dev/null 2>&1; echo \"sshd:    Rückgabewert \$?\""
run "visudo -cf sudoers.test | sed 's/^.*: /sudo:    /'"
run "postconf -d mail_version >/dev/null && echo 'postfix: Werkzeug vorhanden'"
step "3. Gesamtlabor: Namensauflösung, Router und Webserver (BIND auf 5301, Web auf 8080, drei Namensräume)"
ip netns add lc; ip netns add lr; ip netns add ls
ip link add c0 type veth peer name r0; ip link add s0 type veth peer name r1
ip link set c0 netns lc; ip link set r0 netns lr; ip link set r1 netns lr; ip link set s0 netns ls
ip -n lc addr add 10.100.1.2/24 dev c0; ip -n lr addr add 10.100.1.1/24 dev r0; ip -n lr addr add 10.100.2.1/24 dev r1; ip -n ls addr add 10.100.2.2/24 dev s0
for n in lc lr ls; do ip -n $n link set lo up; done; for p in "lc c0" "lr r0" "lr r1" "ls s0"; do set -- $p; ip -n $1 link set $2 up; done
ip -n lc route add default via 10.100.1.1; ip -n ls route add default via 10.100.2.1; ip netns exec lr sysctl -qw net.ipv4.ip_forward=1
mkdir -p dns; cat > dns/lab.zone <<'ZONE'
$TTL 300
@   IN SOA ns.lab.example. admin.lab.example. ( 1 3600 900 604800 300 )
    IN NS ns.lab.example.
ns  IN A 10.100.2.2
www IN A 10.100.2.2
ZONE
cat > dns/named.conf <<CONF
options { directory "$W/dns"; listen-on port 5301 { 10.100.2.2; }; listen-on-v6 { none; }; pid-file "$W/named.pid"; session-keyfile "$W/named.key"; recursion no; dnssec-validation no; };
zone "lab.example" { type primary; file "lab.zone"; };
CONF
run "named-checkconf dns/named.conf && named-checkzone lab.example dns/lab.zone | tail -1"
(ip netns exec ls named -u root -c $W/dns/named.conf -g >$W/named.log 2>&1 &)
(ip netns exec ls python3 -c "import socketserver, http.server as h; socketserver.TCPServer(('10.100.2.2', 8080), h.SimpleHTTPRequestHandler).serve_forever()" >$W/http.log 2>&1 &)
sleep 3
run "ip netns exec lc dig +short @10.100.2.2 -p 5301 www.lab.example A"
run "A=\$(ip netns exec lc dig +short @10.100.2.2 -p 5301 www.lab.example A); ip netns exec lc python3 -c \"import urllib.request as u; print(u.urlopen('http://\$A:8080/', timeout=3).status)\""
run "ip netns exec lc traceroute -n -m3 -w1 10.100.2.2 2>&1 | awk 'NR>1 {print \$1, \$2}'"
step "4. Fehlersuche mit drei eingebauten Fehlern (Symptom, Prüfwerkzeug, Ursache)"
echo "# Fehler 1: Zonendatei hat eine ungültige Adresse"
printf '$TTL 300\n@ IN SOA ns.lab.example. admin.lab.example. ( 2 3600 900 604800 300 )\n IN NS ns.lab.example.\nns IN A 10.100.2.2\nwww IN A 10.100.2.256\n' > dns/lab-fehler.zone
run "named-checkzone lab.example dns/lab-fehler.zone 2>&1 | head -1 | sed 's|$W/||'"
echo "# Fehler 2: Rückroute am Server fehlt"
ip -n ls route del default
run "ip netns exec lc python3 -c \"import urllib.request as u; u.urlopen('http://10.100.2.2:8080/', timeout=2)\" 2>&1 | tail -1 | cut -c1-45"
run "ip -n ls route"
ip -n ls route add default via 10.100.2.1
echo "# Fehler 3: Dienst lauscht auf dem falschen Port"
run "ip netns exec lc python3 -c \"import urllib.request as u; u.urlopen('http://10.100.2.2:8081/', timeout=2)\" 2>&1 | tail -1 | cut -c1-60"
run "ip netns exec ls ss -ltn | awk '/8080|5301/ {print \$4}' | sort -u"
step "5. Lernplan: Werkzeug, Konfigurationsdatei, Fehlerbild je Modul als Tabelle (eigene Notizen)"
cat > lernplan.tsv <<'TSV'
Modul	Werkzeug zur Prüfung	Konfigurationsdatei	typisches Fehlerbild
2	vmstat, iostat	-	hohe Wartezeit, Auslagerung
3	sysctl, modprobe -c	/etc/sysctl.d/*.conf	Parameter wirkt nicht
4	e2fsck, pvs, mdadm	/etc/fstab	Gerät fehlt beim Start
5	ip, nft, tcpdump	Netzwerkkonfiguration	keine Route
7	named-checkconf, dig	named.conf, Zonendatei	NXDOMAIN, SERVFAIL
8	apache2ctl -t, nginx -t	Virtual-Host-Dateien	403, 404, 502
9	testparm, exportfs -v	smb.conf, /etc/exports	NT_STATUS_...
10	dhcpd -t, pamtester, ldapsearch	dhcpd.conf, /etc/pam.d/*	Fehlercode 49, 32
11	postfix check, sshd -t	main.cf, sshd_config	Bad configuration option
TSV
run "awk -F'\\t' 'NR>1 {n++} END {print n, \"Zeilen im Lernplan\"}' lernplan.tsv"
run "cut -f1,4 lernplan.tsv | sed -n '2,4p'"
