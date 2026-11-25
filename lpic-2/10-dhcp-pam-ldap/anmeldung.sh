#!/usr/bin/env bash
# Modul 10: DHCP-Server, PAM, OpenLDAP (Server auf 127.0.0.1:3389 und Client), Anmeldeintegration. Alles unter /tmp/lpic2; Testkonten und PAM-Dienstdateien werden am Ende entfernt.
. "$(dirname "$0")/../lab.sh"
lab_up; chmod 755 $W
nsclean() { ip netns del dhs 2>/dev/null; ip netns del dhc 2>/dev/null; }
cleanup() { pkill dhcpd 2>/dev/null; pkill slapd 2>/dev/null; nsclean; rm -f /etc/pam.d/lpic2-a /etc/pam.d/lpic2-b; userdel pamana 2>/dev/null; userdel pamben 2>/dev/null; groupdel pamgrp 2>/dev/null; lab_down >/dev/null 2>&1; }
trap cleanup EXIT; nsclean
step "1. DHCP-Server: Konfiguration prüfen"
cat > dhcpd.conf <<'CONF'
default-lease-time 600;
max-lease-time 7200;
authoritative;
subnet 10.70.0.0 netmask 255.255.255.0 {
  range 10.70.0.100 10.70.0.110;
  option routers 10.70.0.1;
  option domain-name-servers 10.70.0.1;
  option domain-name "lab.example";
  host drucker { hardware ethernet 02:00:00:00:00:99; fixed-address 10.70.0.50; }
}
CONF
run "dhcpd -t -cf dhcpd.conf >/dev/null 2>&1; echo Rückgabewert \$?"
printf 'subnet 10.70.0.0 netmask 255.255.255.0 {\n  range 10.70.0.100 10.70.0.110\n}\n' > falsch.conf
run "dhcpd -t -cf falsch.conf 2>&1 | grep -vE 'Internet Systems|Copyright|All rights|For info|^Config file|^Database|^PID' | head -4 | sed 's|$W/||'"
run "dhcpd -t -cf falsch.conf >/dev/null 2>&1; echo Rückgabewert \$?"
step "2. DHCP in zwei Namensräumen: Server (dhs) vergibt, Client (dhc) bekommt eine Adresse"
ip netns add dhs; ip netns add dhc; ip link add s0 type veth peer name c0; ip link set s0 netns dhs; ip link set c0 netns dhc
ip -n dhs addr add 10.70.0.1/24 dev s0; ip -n dhs link set s0 up; ip -n dhs link set lo up; ip -n dhc link set c0 up
touch leases c.leases
(ip netns exec dhs dhcpd -f -cf dhcpd.conf -lf $W/leases -pf $W/d.pid s0 >d.out 2>&1 &); sleep 2
run "ip netns exec dhc dhclient -1 -v -lf $W/c.leases -pf $W/c.pid c0 2>&1 | grep -E '^DHCP' | sed 's/ (xid=.*//; s/ interval.*//'"
run "ip -n dhc -br addr show c0 | awk '{print \$3}'"
run "ip -n dhc route | head -1"
run "grep -E '^lease|binding state' leases | head -2"
run "ip netns exec dhc dhclient -r -lf $W/c.leases -pf $W/c.pid c0 2>&1 | tail -1 | cut -c1-40"
pkill dhcpd; sleep 1
step "3. PAM: Dienstdateien, Module, Steuerwerte (pamtester, Testkonten pamana und pamben)"
H=$(openssl passwd -6 -salt labsalt 'Labor1')
groupadd pamgrp; useradd -M -s /usr/sbin/nologin -p "$H" pamana; useradd -M -s /usr/sbin/nologin -p "$H" pamben; usermod -aG pamgrp pamana
run "ls /lib/x86_64-linux-gnu/security | grep -E '^pam_(unix|deny|permit|succeed_if|listfile|limits|faillock|pwquality|access)\\.so\$' | tr '\\n' ' '; echo"
run "ls /etc/pam.d | head -4 | tr '\\n' ' '; echo"
printf 'auth required pam_unix.so\naccount required pam_permit.so\n' > /etc/pam.d/lpic2-a
printf 'auth requisite pam_succeed_if.so user ingroup pamgrp\nauth required pam_unix.so\naccount required pam_permit.so\n' > /etc/pam.d/lpic2-b
for u in pamana pamben; do for s in a b; do echo "# Benutzer $u, Dienst lpic2-$s"; echo Labor1 | pamtester lpic2-$s $u authenticate 2>&1 | grep -o -E 'successfully authenticated|Authentication failure'; done; done
run "echo falsch | pamtester lpic2-a pamana authenticate 2>&1 | grep -o -E 'successfully authenticated|Authentication failure'"
step "4. PAM-Konfiguration: Aufbau einer Zeile und Fehlersuche"
run "grep -vE '^(#|\$)' /etc/pam.d/common-auth | head -1 | cut -c1-70"
printf 'auth required pam_gibtsnicht.so\n' > /etc/pam.d/lpic2-a
run "echo Labor1 | pamtester lpic2-a pamana authenticate 2>&1 | grep -oE 'Module is unknown|Authentication failure|Permission denied|failed' | head -1"
rm -f /etc/pam.d/lpic2-a /etc/pam.d/lpic2-b
step "5. OpenLDAP-Server (slapd) mit eigener Konfiguration auf Port 3389"
cat > slapd.conf <<CONF
include /etc/ldap/schema/core.schema
include /etc/ldap/schema/cosine.schema
include /etc/ldap/schema/inetorgperson.schema
include /etc/ldap/schema/nis.schema
modulepath /usr/lib/ldap
moduleload back_mdb
pidfile $W/slapd.pid
argsfile $W/slapd.args
database mdb
suffix "dc=lab,dc=example"
rootdn "cn=admin,dc=lab,dc=example"
rootpw geheim
directory $W/db
access to attrs=userPassword by self write by anonymous auth by * none
access to * by * read
CONF
mkdir db
run "slaptest -f slapd.conf -u 2>&1 | tail -1"
bgstart slapd 3389 slapd -f $W/slapd.conf -h ldap://127.0.0.1:3389 -u root -g root
cat > basis.ldif <<'LDIF'
dn: dc=lab,dc=example
objectClass: top
objectClass: dcObject
objectClass: organization
o: Labor
dc: lab

dn: ou=people,dc=lab,dc=example
objectClass: organizationalUnit
ou: people

dn: uid=ana,ou=people,dc=lab,dc=example
objectClass: inetOrgPerson
objectClass: posixAccount
uid: ana
cn: Ana Beispiel
sn: Beispiel
uidNumber: 3001
gidNumber: 3001
homeDirectory: /home/ana
loginShell: /bin/bash
userPassword: Labor1
LDIF
LD="-x -H ldap://127.0.0.1:3389"
run "ldapadd $LD -D cn=admin,dc=lab,dc=example -w geheim -f basis.ldif 2>&1 | grep -c 'adding new entry' | sed 's/^/neue Einträge: /'"
step "6. LDAP-Client: Suchen, Filter, Ändern, Bind"
run "ldapsearch $LD -LLL -b dc=lab,dc=example '(uid=ana)' dn uidNumber loginShell"
run "ldapsearch $LD -LLL -s one -b ou=people,dc=lab,dc=example dn"
run "ldapsearch $LD -LLL -b dc=lab,dc=example '(&(objectClass=posixAccount)(uidNumber>=3000))' uid"
printf 'dn: uid=ana,ou=people,dc=lab,dc=example\nchangetype: modify\nreplace: loginShell\nloginShell: /bin/sh\n' > mod.ldif
run "ldapmodify $LD -D cn=admin,dc=lab,dc=example -w geheim -f mod.ldif 2>&1"
run "ldapsearch $LD -LLL -b dc=lab,dc=example '(uid=ana)' loginShell | grep loginShell"
run "ldapwhoami $LD -D uid=ana,ou=people,dc=lab,dc=example -w Labor1"
run "ldapwhoami $LD -D uid=ana,ou=people,dc=lab,dc=example -w falsch 2>&1 | tail -1"
run "ldapsearch $LD -LLL -b dc=lab,dc=example '(uid=ana)' userPassword | grep -c userPassword | sed 's/^/userPassword für anonyme Abfrage sichtbar (Anzahl): /'"
step "7. Anmeldeintegration: NSS und PAM mit LDAP"
run "grep -E '^(passwd|group|shadow):' /etc/nsswitch.conf"
run "ls /lib/x86_64-linux-gnu/security | grep -cE 'ldap|sss' | sed 's/^0\$/kein pam_ldap und kein pam_sss installiert (nicht ausgeführt)/'"
run "command -v sssd nslcd || echo 'weder sssd noch nslcd installiert (nicht ausgeführt)'"
echo "# Beispielzeile, nicht ausgeführt: passwd: files ldap   (NSS)   und   auth sufficient pam_ldap.so   (PAM)"
step "8. Fehlersuche: typische LDAP-Fehler"
run "ldapsearch $LD -LLL -b dc=nichtda,dc=example '(uid=ana)' 2>&1 | tail -1"
run "ldapadd $LD -D cn=admin,dc=lab,dc=example -w geheim -f basis.ldif 2>&1 | grep -E 'Already exists' | head -1 | sed 's/.*\\(Already exists.*\\)/\\1/'"
run "ldapadd $LD -D cn=admin,dc=lab,dc=example -w falsch -f basis.ldif 2>&1 | tail -1"
run "ldapsearch -x -H ldap://127.0.0.1:3390 -b dc=lab,dc=example 2>&1 | tail -1"
