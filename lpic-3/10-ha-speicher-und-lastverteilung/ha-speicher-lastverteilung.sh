#!/usr/bin/env bash
# Modul 10: HA-Speicher und Lastverteilung: DRBD-Konfiguration (ohne Kernelmodul), iSCSI-Ziel mit tgtd, Multipath-Voreinstellungen, HAProxy mit zwei Backends, keepalived mit zwei Namensräumen. Alles unter /tmp/lpic3.
. "$(dirname "$0")/../lab.sh"
lab_up
stopall() { pkill -f 'http.server 810' 2>/dev/null; pkill -x haproxy 2>/dev/null; pkill -x keepalived 2>/dev/null; pkill -9 -x tgtd 2>/dev/null; ip netns del dr10 2>/dev/null; ip netns del ka1 2>/dev/null; ip netns del ka2 2>/dev/null; }
trap 'stopall; lab_down >/dev/null 2>&1' EXIT
step "1. DRBD: Ressource beschreiben und die Konfiguration einlesen"
cat > r0.res <<CONF
resource r0 {
  protocol C;
  device /dev/drbd0;
  disk /dev/loop9;
  meta-disk internal;
  on node1 { node-id 0; address 10.0.0.1:7789; }
  on node2 { node-id 1; address 10.0.0.2:7789; }
  connection-mesh { hosts node1 node2; }
}
CONF
echo "include \"$W/r0.res\";" > drbd.conf
ip netns add dr10; ip -n dr10 link set lo up; ip -n dr10 addr add 10.0.0.1/32 dev lo
echo "# drbdadm erkennt den eigenen Knoten an Rechnername und Adresse: Test im Namensraum dr10 mit Adresse 10.0.0.1 und Rechnername node1"
run "ip netns exec dr10 unshare --uts bash -c 'hostname node1; drbdadm -c drbd.conf dump 2>/dev/null' | grep -E 'resource|protocol|device|meta-disk|address|node-id|hosts' | sed 's/^ *//' | tr -s ' '"
run "ip netns exec dr10 unshare --uts bash -c 'hostname node1; drbdadm -c drbd.conf up r0' 2>&1 | grep -v modinfo | head -2 | cut -c1-110"
echo "# Das Kernelmodul drbd fehlt im Container: Betrieb (up, primary, Synchronisation) nicht ausgeführt"
step "2. Geclusterte Dateisysteme: Voraussetzungen prüfen"
run "grep -E 'gfs2|ocfs2' /proc/filesystems | wc -l | sed 's/^/gfs2 oder ocfs2 im Kernel: /'"
run "command -v mkfs.gfs2 mkfs.ocfs2 dlm_controld >/dev/null && echo vorhanden || echo 'GFS2/OCFS2-Werkzeuge und dlm_controld nicht installiert: nicht ausgeführt'"
step "3. iSCSI: Ziel (Target) mit tgtd bereitstellen und auslesen"
truncate -s 16M lun.img
(tgtd -f --iscsi portal=127.0.0.1:3260 > tgtd.log 2>&1 &); for i in $(seq 1 20); do ss -ltn | grep -q ':3260 ' && break; sleep 0.3; done
run "tgtadm --lld iscsi --op new --mode target --tid 1 -T iqn.2026-11.example.lab:disk1; echo Rückgabewert \$?"
run "tgtadm --lld iscsi --op new --mode logicalunit --tid 1 --lun 1 -b $W/lun.img; echo Rückgabewert \$?"
run "tgtadm --lld iscsi --op bind --mode target --tid 1 -I 127.0.0.1; echo Rückgabewert \$?"
run "tgtadm --lld iscsi --op show --mode target | grep -E '^Target|LUN: 1|Size|Backing store path|^        [0-9]' | sed 's|$W/||' | sed 's/^ *//'"
run "iscsiadm -m discovery -t sendtargets -p 127.0.0.1:3260 2>&1 | tail -1 | cut -c1-80"
echo "# Initiator (nicht ausgeführt, benötigt iscsid): iscsiadm -m discovery -t sendtargets -p <Ziel>; iscsiadm -m node -T iqn... -p <Ziel> --login"
pkill -9 -x tgtd; sleep 1; rm -f /var/run/tgtd.ipc_abstract_namespace.0 2>/dev/null
step "4. Multipath: Voreinstellungen und Konfigurationsdatei"
run "multipath -t 2>/dev/null | grep -E '^\s+(polling_interval|path_grouping_policy|no_path_retry|path_checker) ' | head -4 | tr -s ' \t' ' '"
run "multipath -ll >/dev/null 2>&1; echo Rückgabewert von multipath -ll: \$?"
echo "# Mit Device-Mapper (nicht im Container) würde multipath -ll die Pfadgruppen je Gerät zeigen"
step "5. Lastverteilung: Verfahren (Konzepte)"
run "awk 'BEGIN {for (i=0;i<6;i++) printf \"Anfrage %d -> Server %s\\n\", i+1, (i%2==0 ? \"A\" : \"B\")}'"
echo "# Verfahren laut Fachwissen: roundrobin, leastconn, source (Sitzungsbindung über die Quelladresse), Gewichte (weight)"
step "6. HAProxy: zwei Backends, Zustandsprüfung und Ausfall eines Servers"
mkdir wa wb; echo "Antwort A" > wa/index.html; echo "Antwort B" > wb/index.html
(cd wa && python3 -m http.server 8101 --bind 127.0.0.1 >/dev/null 2>&1 &); (cd wb && python3 -m http.server 8102 --bind 127.0.0.1 >/dev/null 2>&1 &)
cat > haproxy.cfg <<CONF
global
  stats socket $W/hap.sock mode 600 level admin
defaults
  mode http
  timeout connect 1s
  timeout client 5s
  timeout server 5s
frontend f
  bind 127.0.0.1:8100
  default_backend b
backend b
  balance roundrobin
  option httpchk GET /
  server a 127.0.0.1:8101 check inter 500ms fall 2 rise 1
  server b 127.0.0.1:8102 check inter 500ms fall 2 rise 1
CONF
run "haproxy -c -f haproxy.cfg 2>&1 | tail -1"
haproxy -f haproxy.cfg -D -p $W/hap.pid; sleep 2
run "for i in 1 2 3 4 5 6; do curl -s http://127.0.0.1:8100/; done | tr '\n' ';'; echo"
pkill -f 'http.server 8102'; sleep 2
run "echo 'show stat' | socat stdio unix-connect:$W/hap.sock | awk -F, 'NR==1 {for (i=1;i<=NF;i++) c[\$i]=i} \$2==\"a\" || \$2==\"b\" {print \$2, \$(c[\"status\"])}'"
run "for i in 1 2 3 4; do curl -s http://127.0.0.1:8100/; done | sort | uniq -c | tr -s ' '"
pkill -f 'http.server 8101'; sleep 2
run "curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8100/"
pkill -x haproxy
step "7. keepalived: VRRP mit zwei Knoten (Namensräume ka1 und ka2), virtuelle Adresse 10.77.0.100"
ip netns add ka1; ip netns add ka2; ip link add ba type veth peer name bb; ip link set ba netns ka1; ip link set bb netns ka2
ip -n ka1 addr add 10.77.0.1/24 dev ba; ip -n ka2 addr add 10.77.0.2/24 dev bb
for n in ka1:ba ka2:bb; do ip -n ${n%%:*} link set ${n##*:} up; ip -n ${n%%:*} link set lo up; done
mk() { printf 'global_defs {\n  router_id %s\n}\nvrrp_instance VI_1 {\n  state %s\n  interface %s\n  virtual_router_id 51\n  priority %s\n  advert_int 1\n  virtual_ipaddress {\n    10.77.0.100/24\n  }\n}\n' $1 $2 $3 $4 > $1.conf; }
mk ka1 MASTER ba 150; mk ka2 BACKUP bb 100
run "ip netns exec ka1 keepalived -t -f ka1.conf 2>&1 | wc -l | sed 's/^/Meldungen des Konfigurationstests: /'; ip netns exec ka1 keepalived -t -f ka1.conf >/dev/null 2>&1; echo Rückgabewert \$?"
(ip netns exec ka1 keepalived -n -f ka1.conf -p $W/k1.pid -r $W/v1.pid -l -D > k1.log 2>&1 &); (ip netns exec ka2 keepalived -n -f ka2.conf -p $W/k2.pid -r $W/v2.pid -l -D > k2.log 2>&1 &); sleep 6
cat > vip.sh <<'VIP'
for n in ka1:ba ka2:bb; do echo "${n%%:*}: $(ip -n ${n%%:*} -4 -br addr show ${n##*:} | grep -c 10.77.0.100 | sed 's/^1$/hat die virtuelle Adresse/; s/^0$/ohne virtuelle Adresse/')"; done
VIP
echo "# vor dem Ausfall:"; run "bash vip.sh"
pkill -f 'keepalived -n -f ka1.conf'; sleep 5
echo "# nach dem Ausfall von ka1 (Prozess beendet):"; run "bash vip.sh"
pkill -x keepalived; sleep 2
step "8. Fehlersuche: DRBD- und HAProxy-Konfiguration, keepalived, tgtadm"
printf 'resource r0 {\n  protocol Z;\n}\n' > falsch.res; echo "include \"$W/falsch.res\";" > falsch.conf
run "drbdadm -c falsch.conf dump 2>&1 | grep -v modinfo | head -2 | sed 's|$W/||' | cut -c1-100"
printf 'frontend f\n  bind 127.0.0.1:8100\n  default_backend gibtsnicht\n' > hap-falsch.cfg
run "haproxy -c -f hap-falsch.cfg 2>&1 | grep -E 'ALERT' | head -1 | sed 's/([0-9]*) //'"
printf 'vrrp_instance X {\n  state MASTER\n  interface gibtsnicht\n  virtual_router_id 1\n  priority 100\n}\n' > ka-falsch.conf
run "keepalived -t -f ka-falsch.conf 2>&1 | head -1 | cut -c1-100 | sed 's|$W/||'"
run "tgtadm --lld iscsi --op show --mode target 2>&1 | head -1 | cut -c1-90"
