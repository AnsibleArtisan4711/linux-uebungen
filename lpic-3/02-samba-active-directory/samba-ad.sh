#!/usr/bin/env bash
# Modul 2: Samba als Active-Directory-Domänencontroller (Domäne lab.example) und Linux-Mitglied. DC und Mitglied laufen in zwei Netzwerk-Namensräumen. Alles unter /tmp/lpic3.
. "$(dirname "$0")/../lab.sh"
lab_up
export PW='Labor-Passwort1!'
stopall() { pkill -x winbindd 2>/dev/null; pkill -x samba 2>/dev/null; pkill -x smbd 2>/dev/null; pkill -x samba-dcerpcd 2>/dev/null; sleep 1; ip netns del dct 2>/dev/null; ip netns del mbt 2>/dev/null; }
trap 'stopall; lab_down >/dev/null 2>&1' EXIT
step "1. Samba-Architektur: Programme und Rollen"
run "samba --version; command -v samba smbd nmbd winbindd samba-tool net wbinfo | sed 's|.*/||' | tr '\n' ' '; echo"
run "SAMBA_TOOL domain --help 2>&1 | grep -oE '^  (provision|join|info|level|passwordsettings|demote|backup) ' | tr -d ' ' | tr '\n' ' '; echo"
step "2. Domäne anlegen (Provisioning) mit eigenem Verzeichnis, nur lokale Schnittstellen"
SAMBA_TOOL domain provision --use-rfc2307 --realm=LAB.EXAMPLE --domain=LAB --host-name=dc1 --adminpass="$PW" --server-role=dc --dns-backend=SAMBA_INTERNAL --targetdir=$W/dc --option='interfaces=lo v0' --option='bind interfaces only=yes' --option="log file=$W/dc/log.%m" --option='dns forwarder=127.0.0.1' > prov.log 2>&1
echo "\$ samba-tool domain provision ... (Rückgabewert $?)"
run "grep -E 'Server Role|NetBIOS Domain|DNS Domain|Hostname' prov.log | sed 's/^.*#[0-9]*: //';"
run "ls dc/private | grep -E '^(sam.ldb|secrets.ldb|krb5.conf|tls)' | tr '\n' ' '; echo"
step "3. Konfiguration des Domänencontrollers"
run "testparm -s dc/etc/smb.conf 2>&1 | grep -E 'Loaded services|Server role|^\s*(realm|workgroup|netbios name) ' | sed 's/^\s*//'"
run "testparm -s dc/etc/smb.conf 2>/dev/null | grep -E '^\[' | tr '\n' ' '; echo"
step "4. Domänencontroller im Namensraum starten (eigene Umgebung dct, 10.200.1.1)"
ip netns add dct; ip -n dct link set lo up; ip netns add mbt; ip -n mbt link set lo up
ip link add v0 type veth peer name v1; ip link set v0 netns dct; ip link set v1 netns mbt
ip -n dct addr add 10.200.1.1/24 dev v0; ip -n dct link set v0 up; ip -n mbt addr add 10.200.1.2/24 dev v1; ip -n mbt link set v1 up
(ip netns exec dct samba -s $W/dc/etc/smb.conf -i -M single > samba.log 2>&1 &)
for i in $(seq 1 40); do ip netns exec dct ss -ltn | grep -q '10.200.1.1:389 ' && break; sleep 0.5; done; sleep 2
run "ip netns exec dct ss -ltn | awk '{print \$4}' | grep '^10.200.1.1:' | cut -d: -f2 | awk '\$1<1024 || \$1==3268' | sort -n | tr '\n' ' '; echo"
step "5. DNS im Active Directory: SRV-Einträge der Dienste"
run "ip netns exec mbt dig +short @10.200.1.1 -t SRV _ldap._tcp.lab.example"
run "ip netns exec mbt dig +short @10.200.1.1 -t SRV _kerberos._tcp.lab.example"
run "ip netns exec mbt dig +short @10.200.1.1 dc1.lab.example A | wc -l | sed 's/^/A-Einträge für dc1 vor dem Anlegen: /'"
run "ip netns exec mbt bash -c \"SAMBA_TOOL dns add 10.200.1.1 lab.example dc1 A 10.200.1.1 -U 'Administrator%\$PW'\" 2>&1 | tail -1"
run "ip netns exec mbt dig +short @10.200.1.1 dc1.lab.example A"
run "ip netns exec mbt dig +short @10.200.1.1 -t SRV _ldap._tcp.dc._msdcs.lab.example"
step "6. Benutzer, Gruppen und Kennwortrichtlinie"
H="-H $W/dc/private/sam.ldb"
cmd SAMBA_TOOL user create ana 'Labor-Passwort2!' $H | tail -1
cmd SAMBA_TOOL user create ben 'Labor-Passwort3!' $H | tail -1
cmd SAMBA_TOOL group add team $H | tail -1
cmd SAMBA_TOOL group addmembers team ana,ben $H | tail -1
run "SAMBA_TOOL user list $H | sort | tr '\n' ' '; echo"
run "SAMBA_TOOL group listmembers team $H | sort | tr '\n' ' '; echo"
run "SAMBA_TOOL domain passwordsettings show $H 2>&1 | grep -E 'complexity|Minimum password length|Maximum password age' | sed 's/ (days)//'"
run "SAMBA_TOOL domain level show $H 2>&1 | grep -E 'function level' | head -2"
step "7. Anmeldung prüfen: SMB mit Domänenbenutzer, Kerberos-Konfiguration, Zeit"
run "ip netns exec mbt smbclient -L 10.200.1.1 -U 'ana%Labor-Passwort2!' 2>&1 | grep -E 'sysvol|netlogon' | awk '{print \$1, \$2}'"
run "ip netns exec mbt smbclient //10.200.1.1/netlogon -U 'ana%Labor-Passwort2!' -c ls 2>&1 | grep -c 'blocks' | sed 's/^/Verzeichnisliste netlogon abgerufen: /'"
run "grep -E '^\s*(default_realm|dns_lookup_kdc)' dc/private/krb5.conf | sed 's/^\s*//'"
run "command -v kinit klist >/dev/null && echo vorhanden || echo 'kinit und klist (krb5-user) sind nicht installiert: kein Ticket von Hand abgerufen'"
step "8. Linux-Mitglied: Domänenbeitritt mit net rpc join"
mkdir -p mb/priv mb/lock mb/state mb/cache mb/run
cat > mb/smb.conf <<CONF
[global]
  workgroup = LAB
  realm = LAB.EXAMPLE
  security = ads
  password server = 10.200.1.1
  name resolve order = host
  netbios name = MEMBER
  private dir = $W/mb/priv
  lock directory = $W/mb/lock
  state directory = $W/mb/state
  cache directory = $W/mb/cache
  pid directory = $W/mb/run
  log file = $W/mb/log.%m
  idmap config * : backend = tdb
  idmap config * : range = 3000-7999
  idmap config LAB : backend = rid
  idmap config LAB : range = 10000-999999
CONF
cat > mb/krb5.conf <<CONF
[libdefaults]
  default_realm = LAB.EXAMPLE
  dns_lookup_realm = false
  dns_lookup_kdc = false
[realms]
  LAB.EXAMPLE = {
    kdc = 10.200.1.1
    admin_server = 10.200.1.1
  }
CONF
export KRB5_CONFIG=$W/mb/krb5.conf
run "testparm -s mb/smb.conf 2>&1 | grep -E 'Loaded services|Server role' | sed 's/^/Mitglied: /'"
run "ip netns exec mbt net rpc join -s mb/smb.conf -S 10.200.1.1 -U 'Administrator%$PW' 2>&1 | grep -E '^Joined|^Join'"
run "ip netns exec mbt net rpc testjoin -s mb/smb.conf 2>&1 | tail -1"
run "SAMBA_TOOL computer list $H | sort | tr '\n' ' '; echo"
step "9. Fehlersuche: falsches Kennwort, Datenbankprüfung, Namensauflösung"
run "ip netns exec mbt smbclient -L 10.200.1.1 -U 'ana%falsch' 2>&1 | head -1"
run "SAMBA_TOOL dbcheck --cross-ncs $H 2>&1 | tail -2"
run "ip netns exec mbt dig +short +time=1 +tries=1 @10.200.1.9 dc1.lab.example 2>&1 | head -1"
