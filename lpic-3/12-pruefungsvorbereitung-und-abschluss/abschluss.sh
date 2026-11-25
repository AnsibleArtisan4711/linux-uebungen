#!/usr/bin/env bash
# Modul 12: Wiederholung und Abschluss-Labor (Priorität 3): Werkzeugübersicht, Prüfbefehle je Dienst, drei Szenarien (Mixed Environment, Security, Virtualisierung/HA), Lernplan. Keine Prüfungsfragen. Alles unter /tmp/lpic3.
. "$(dirname "$0")/../lab.sh"
lab_up; chmod 755 $W
stopall() { pkill -x smbd 2>/dev/null; pkill -x samba-dcerpcd 2>/dev/null; userdel smbab 2>/dev/null; }
trap 'stopall; lab_down >/dev/null 2>&1' EXIT
step "1. Auswahl der Spezialisierung: Module und Werkzeuge im Überblick"
cat > werkzeuge.txt <<'LST'
2:samba,samba-tool,smbclient,net,testparm
3:smbd,smbcacls,setfacl,exportfs
4:openssl,gpg,cryptsetup
5:aide,auditctl,ausearch,setcap,apparmor_parser
6:nft,suricata,wg,nmap,fail2ban-regex
7:qemu-img,virsh,virt-xml-validate
8:podman,buildah,skopeo,runc,ansible,cloud-init
9:corosync,crm_verify,crm_simulate,stonith_admin
10:drbdadm,tgtadm,multipath,haproxy,keepalived
11:promtool,rsyslogd,restic,git,logrotate
LST
run "while IFS=: read m l; do fehlt=''; for c in \$(echo \$l | tr , ' '); do command -v \$c >/dev/null || fehlt=\"\$fehlt \$c\"; done; echo \"Modul \$m:\${fehlt:- alle vorhanden}\"; done < werkzeuge.txt"
step "2. Zielübersicht: Ziele je Spezialisierung (nur Themen, keine Fragen)"
cat <<'TXT'
300 Mixed Environments:   Samba-Grundlagen, Active-Directory-Domänen, Freigaben, Clients, FreeIPA, NFS
303 Security:             Kryptografie und PKI, Host-Sicherheit, Netzwerksicherheit, Schwachstellenanalyse
305 Virtualization:       Xen, KVM/QEMU, libvirt, Abbilder, Container, Provisionierung
306 HA und Speicher:      Cluster (Corosync, Pacemaker), Quorum, Fencing, DRBD, iSCSI, Lastverteilung
TXT
step "3. Prüfbefehle: ein Befehl je Dienst (Syntax prüfen, bevor man neu lädt)"
mkdir t; cd t
printf '[global]\n  workgroup = LAB\n[daten]\n  path = /tmp\n' > smb.conf
run "testparm -s smb.conf >/dev/null 2>&1 && echo 'samba:      OK'"
printf 'table inet f {\n  chain c {\n    type filter hook input priority 0;\n    tcp dport 80 accept\n  }\n}\n' > x.nft
run "nft -c -f x.nft && echo 'nftables:   OK'"
printf 'defaults\n  mode http\n  timeout connect 1s\n  timeout client 1s\n  timeout server 1s\nfrontend f\n  bind 127.0.0.1:8100\n  default_backend b\nbackend b\n  server s 127.0.0.1:8101\n' > h.cfg
run "haproxy -c -f h.cfg >/dev/null 2>&1 && echo 'haproxy:    OK'"
printf '<domain type="test"><name>x</name><memory>256</memory><os><type arch="x86_64">hvm</type></os></domain>\n' > d.xml
run "virt-xml-validate d.xml domain >/dev/null 2>&1 && echo 'libvirt:    OK'"
printf '#cloud-config\nhostname: x\n' > ud
run "cloud-init schema -c ud >/dev/null 2>&1 && echo 'cloud-init: OK'"
printf 'global_defs {\n  router_id x\n}\n' > k.conf
run "keepalived -t -f k.conf >/dev/null 2>&1 && echo 'keepalived: OK'"
printf 'global:\n  scrape_interval: 15s\n' > p.yml
run "promtool check config p.yml >/dev/null 2>&1 && echo 'prometheus: OK'"
run "qemu-img create -f qcow2 a.qcow2 8M >/dev/null && qemu-img check a.qcow2 >/dev/null 2>&1 && echo 'qemu-img:   OK'"
step "4. Szenario Mixed Environment: Dateiserver mit Gruppenzugriff und zwei Konten"
mkdir -p share priv lock state cache pid; groupadd team 2>/dev/null; useradd -M -s /usr/sbin/nologin -G team smbab; useradd -M -s /usr/sbin/nologin smbfremd 2>/dev/null
echo hallo > share/info.txt; chgrp team share share/info.txt; chmod 2770 share; chmod 660 share/info.txt
cat > smb.conf <<CONF
[global]
  workgroup = LAB
  security = user
  map to guest = never
  smb ports = 4457
  interfaces = 127.0.0.1
  bind interfaces only = yes
  disable netbios = yes
  passdb backend = tdbsam:$W/t/priv/passdb.tdb
  private dir = $W/t/priv
  lock directory = $W/t/lock
  state directory = $W/t/state
  cache directory = $W/t/cache
  pid directory = $W/t/pid
  log file = $W/t/log.%m
[projekt]
  path = $W/t/share
  valid users = @team
  force group = team
  read only = no
CONF
printf 'Labor1\nLabor1\n' | smbpasswd -c smb.conf -a -s smbab >/dev/null; printf 'Labor2\nLabor2\n' | smbpasswd -c smb.conf -a -s smbfremd >/dev/null
bgstart smbd 4457 smbd -s $W/t/smb.conf -D; sleep 1
run "testparm -s smb.conf 2>&1 | grep -E 'Loaded services|Server role'"
run "smbclient -p 4457 //127.0.0.1/projekt -U smbab%Labor1 -c 'ls' 2>&1 | grep -c 'info.txt' | sed 's/^/Mitglied von team sieht info.txt: /'"
run "smbclient -p 4457 //127.0.0.1/projekt -U smbfremd%Labor2 -c 'ls' 2>&1 | grep -oE 'NT_STATUS_[A-Z_]+' | head -1"
kill $(cat $W/t/pid/smbd.pid) 2>/dev/null; sleep 1; userdel smbfremd 2>/dev/null
step "5. Szenario Security: Zertifikat ausstellen, prüfen, Dateien überwachen"
run "openssl req -x509 -newkey rsa:2048 -nodes -keyout ca.key -out ca.pem -days 30 -subj '/CN=Abschluss CA' -addext basicConstraints=critical,CA:TRUE 2>&1 | tail -1; echo Rückgabewert \${PIPESTATUS[0]}"
run "openssl req -newkey rsa:2048 -nodes -keyout s.key -out s.csr -subj '/CN=www.lab.example' 2>&1 | tail -1; echo Rückgabewert \${PIPESTATUS[0]}"
printf 'subjectAltName=DNS:www.lab.example\nextendedKeyUsage=serverAuth\n' > ext.cnf
run "openssl x509 -req -in s.csr -CA ca.pem -CAkey ca.key -CAcreateserial -out s.pem -days 7 -extfile ext.cnf 2>&1 | grep -E 'Certificate request self-signature ok|subject' | head -1 | sed 's/^/x509: /'"
run "openssl verify -CAfile ca.pem s.pem"
run "openssl x509 -in s.pem -noout -checkhost www.lab.example"
mkdir ueb db; echo a > ueb/a.txt
printf "database_in=file:$W/t/db/aide.db\ndatabase_out=file:$W/t/db/aide.db.neu\nreport_url=stdout\nRegel = p+u+g+s+sha256\n$W/t/ueb Regel\n" > aide.conf
run "aide -c aide.conf --init 2>&1 | grep -E 'AIDE successfully'"
mv db/aide.db.neu db/aide.db; echo b >> ueb/a.txt
run "aide -c aide.conf --check 2>&1 | grep -E '^Changed entries|^f > '| sed 's|$W/t/||; s/^f > .*: /geändert: /'"
step "6. Szenario Virtualisierung und Hochverfügbarkeit: Abbild, Domäne, Lastverteiler, Cluster-Konfiguration"
run "qemu-img create -f qcow2 -b a.qcow2 -F qcow2 o.qcow2 >/dev/null 2>&1; qemu-img info o.qcow2 | grep -E '^(backing file:|virtual size)' | sed 's|/tmp/lpic3/t/||'"
run "printf 'define d.xml\nstart x\nlist\n' | virsh -c test:///default 2>&1 | grep -E '^Domain|running' | tr -s ' '"
run "export OCF_ROOT=/usr/lib/ocf; printf '<cib crm_feature_set=\"3.19.0\" validate-with=\"pacemaker-3.9\" epoch=\"1\" num_updates=\"0\" admin_epoch=\"0\" have-quorum=\"1\" dc-uuid=\"1\"><configuration><crm_config><cluster_property_set id=\"c\"><nvpair id=\"o1\" name=\"stonith-enabled\" value=\"false\"/></cluster_property_set></crm_config><nodes><node id=\"1\" uname=\"n1\"/></nodes><resources><primitive id=\"d\" class=\"ocf\" provider=\"pacemaker\" type=\"Dummy\"/></resources><constraints/></configuration><status><node_state id=\"1\" uname=\"n1\" in_ccm=\"true\" crmd=\"online\" join=\"member\" expected=\"member\" crm-debug-origin=\"x\"/></status></cib>' > cib.xml; crm_verify -x cib.xml; echo crm_verify Rückgabewert \$?"
run "crm_simulate -x cib.xml -S 2>/dev/null | sed -n '/Transition Summary/,/^\$/p' | grep Start | tr -s ' '"
step "7. Prüfungsstrategie: Zeitplan rechnen (selbst gewählte Werte, keine Vorgaben von LPI)"
run "awk 'BEGIN {n=40; t=120; printf \"Beispiel: %d Aufgaben in %d Minuten = %.1f Minuten je Aufgabe\\n\", n, t, t/n}'"
echo "# Eigene Regeln: schwierige Aufgaben markieren und zuletzt lösen; Befehle im Labor üben statt nur lesen; keine Prüfungsfragen sammeln"
step "8. Lernplan: Werkzeug, Konfigurationsdatei, Fehlerbild je Modul (eigene Notizen)"
cat > lernplan.tsv <<'TSV'
Modul	Werkzeug zur Prüfung	Konfigurationsdatei	typisches Fehlerbild
2	samba-tool, testparm	smb.conf	NT_STATUS_LOGON_FAILURE
3	smbclient, exportfs	smb.conf, /etc/exports	NT_STATUS_ACCESS_DENIED
4	openssl verify, gpg	openssl.cnf	unable to get local issuer certificate
5	aide, auditctl	aide.conf, audit.rules	Konfigurationsfehler
6	nft, suricata	nftables.conf, suricata.rules	Syntaxfehler
7	virsh, qemu-img	Domänen-XML	fehlendes Backing File
8	podman, ansible	Containerfile, Playbook	Abbild nicht gefunden
9	crm_verify, corosync -t	corosync.conf, CIB	Quorum verloren
10	haproxy -c, keepalived -t	haproxy.cfg, keepalived.conf	503 Service Unavailable
11	promtool, restic check	prometheus.yml	Sicherung beschädigt
TSV
run "awk -F'\t' 'NR>1 {n++} END {print n, \"Zeilen im Lernplan\"}' lernplan.tsv"
run "cut -f1,4 lernplan.tsv | sed -n '2,4p'"
