#!/usr/bin/env bash
# Modul 11: Mail (Postfix-Konfiguration, Dovecot-Konfiguration), Router mit NAT, FTP (vsftpd), SSH und OpenVPN. Dienste mit eigener Konfiguration auf Ports >1024 bzw. in Namensräumen; Testkonten werden am Ende gelöscht.
. "$(dirname "$0")/../lab.sh"
lab_up; chmod 755 $W
nsclean() { for n in mr1 mr2 mr3 ovs ovc; do ip netns del $n 2>/dev/null; done; }
cleanup() { pkill vsftpd 2>/dev/null; pkill -f 'sshd -f' 2>/dev/null; pkill openvpn 2>/dev/null; pkill -f http.server 2>/dev/null; nsclean; userdel -r sshana 2>/dev/null; userdel -r ftpana 2>/dev/null; lab_down >/dev/null 2>&1; }
trap cleanup EXIT; nsclean
step "1. Mail-Konzepte: Rollen und Programme (MTA, MDA, MUA)"
run "command -v postfix dovecot sendmail mail | sed 's|.*/||' | tr '\\n' ' '; echo"
run "postconf -d mail_version | tr -s ' '; doveconf -n 2>/dev/null | sed -n '1p' | cut -c1-30"
step "2. Postfix-Grundlagen: eigenes Konfigurationsverzeichnis prüfen"
mkdir -p etc; cp /etc/postfix/master.cf etc/
cat > etc/main.cf <<CONF
myhostname = mail.lab.example
mydomain = lab.example
myorigin = \$mydomain
inet_interfaces = loopback-only
inet_protocols = ipv4
mydestination = \$myhostname, localhost.\$mydomain, \$mydomain
alias_maps = hash:$W/etc/aliases
virtual_alias_maps = hash:$W/etc/virtual
transport_maps = hash:$W/etc/transport
queue_directory = $W/queue
data_directory = $W/data
CONF
printf 'webmaster: ana\n' > etc/aliases
printf 'info@lab.example  ana@lab.example\nverkauf@lab.example ana@lab.example, ben@lab.example\n' > etc/virtual
printf 'extern.example smtp:[192.0.2.25]:25\n' > etc/transport
run "postconf -c $W/etc -n 2>/dev/null | cut -d= -f1 | tr -d ' ' | tr '\\n' ' '; echo"
run "postfix -c $W/etc check 2>&1 | head -2 | sed 's|$W/||g'"
step "3. Zustellung: Aliase, virtuelle Adressen und Zustellwege abfragen"
run "postalias $W/etc/aliases && postmap $W/etc/virtual $W/etc/transport && ls etc | tr '\\n' ' '; echo"
run "postmap -q info@lab.example hash:$W/etc/virtual"
run "postmap -q verkauf@lab.example hash:$W/etc/virtual"
run "postmap -q extern.example hash:$W/etc/transport"
run "postmap -q webmaster hash:$W/etc/aliases"
run "postmap -q unbekannt@lab.example hash:$W/etc/virtual; echo Rückgabewert \$?"
step "4. Postfachzugriff: Dovecot-Konfiguration prüfen (IMAP/POP3), ohne den Dienst zu starten"
cat > dovecot.conf <<CONF
protocols = imap pop3
mail_location = maildir:~/Maildir
ssl = required
ssl_cert = </etc/ssl/certs/ssl-cert-snakeoil.pem
ssl_key = </etc/ssl/private/ssl-cert-snakeoil.key
disable_plaintext_auth = yes
auth_mechanisms = plain login
passdb {
  driver = pam
}
userdb {
  driver = passwd
}
CONF
run "doveconf -n -c $W/dovecot.conf 2>&1 | grep -E '^(protocols|mail_location|ssl|disable_plaintext_auth|auth_mechanisms)' "
run "doveconf -c $W/dovecot.conf -h protocols"
printf 'protocols = imap\nmail_locaton = x\n' > dovecot-falsch.conf
run "doveconf -n -c $W/dovecot-falsch.conf 2>&1 | grep -iE 'unknown|error|fatal' | head -1 | sed 's|$W/||'"
step "5. Linux als Router mit NAT (nftables), drei Namensräume: Client mr1, Router mr2, Server mr3"
ip netns add mr1; ip netns add mr2; ip netns add mr3
ip link add a0 type veth peer name r0; ip link add b0 type veth peer name r1
ip link set a0 netns mr1; ip link set r0 netns mr2; ip link set r1 netns mr2; ip link set b0 netns mr3
ip -n mr1 addr add 10.90.1.2/24 dev a0; ip -n mr2 addr add 10.90.1.1/24 dev r0; ip -n mr2 addr add 10.90.2.1/24 dev r1; ip -n mr3 addr add 10.90.2.2/24 dev b0
for n in mr1 mr2 mr3; do ip -n $n link set lo up; done; for p in "mr1 a0" "mr2 r0" "mr2 r1" "mr3 b0"; do set -- $p; ip -n $1 link set $2 up; done
ip -n mr1 route add default via 10.90.1.1
ip netns exec mr2 sysctl -qw net.ipv4.ip_forward=1
(ip netns exec mr3 python3 -c "import socketserver, http.server as h; h.SimpleHTTPRequestHandler.log_message=lambda s,f,*a: open('$W/server.log','a').write(s.client_address[0]+'\\n'); socketserver.TCPServer(('10.90.2.2', 8080), h.SimpleHTTPRequestHandler).serve_forever()" >/dev/null 2>&1 &); sleep 2
run "ip netns exec mr1 python3 -c \"import urllib.request as u; print(u.urlopen('http://10.90.2.2:8080/', timeout=3).status)\" 2>&1 | tail -1"
run "ip -n mr3 route"
run "[ -s server.log ] || echo 'keine vollständige Anfrage beim Server angekommen: Antwortpakete finden keinen Rückweg'"
: > server.log
cat > nat.nft <<'NFT'
table ip nat {
  chain post {
    type nat hook postrouting priority 100; policy accept;
    oifname "r1" masquerade
  }
}
NFT
run "ip netns exec mr2 nft -c -f nat.nft && echo Syntax-OK"
ip netns exec mr2 nft -f nat.nft
run "ip netns exec mr1 python3 -c \"import urllib.request as u; print(u.urlopen('http://10.90.2.2:8080/', timeout=3).status)\" 2>&1 | tail -1"
run "sort -u server.log"
run "ip netns exec mr2 nft list ruleset | grep -c masquerade | sed 's/^/Masquerade-Regeln: /'"
pkill -f 'http.server' 2>/dev/null
step "6. FTP-Dienst: vsftpd auf Port 2121 mit lokalem Testkonto"
H=$(openssl passwd -6 -salt labsalt 'Labor1')
useradd -m -s /bin/bash -p "$H" ftpana
mkdir -p $W/empty; chmod 755 $W/empty; echo "Datei per FTP" > /home/ftpana/hallo.txt; chown ftpana /home/ftpana/hallo.txt
cat > vsftpd.conf <<CONF
listen=YES
listen_ipv6=NO
listen_port=2121
anonymous_enable=NO
local_enable=YES
write_enable=YES
chroot_local_user=YES
allow_writeable_chroot=YES
pam_service_name=vsftpd
xferlog_enable=NO
secure_chroot_dir=$W/empty
CONF
bgstart vsftpd 2121 vsftpd $W/vsftpd.conf
cat > ftptest.py <<'PY'
import ftplib
f = ftplib.FTP(); f.connect('127.0.0.1', 2121, timeout=5)
print('Begrüßung:', f.getwelcome().split()[0])
print('Anmeldung:', f.login('ftpana', 'Labor1').split()[0])
print('Verzeichnis:', f.pwd())
print('Dateien:', f.nlst())
import io
f.storbinary('STOR neu.txt', io.BytesIO(b'hoch'))
print('nach Upload:', sorted(f.nlst())[-1])
f.quit()
try:
    g = ftplib.FTP(); g.connect('127.0.0.1', 2121, timeout=5); g.login('ftpana', 'falsch')
except ftplib.error_perm as e:
    print('falsches Kennwort:', str(e).split()[0])
try:
    g = ftplib.FTP(); g.connect('127.0.0.1', 2121, timeout=5); g.login('anonymous', 'x@y')
except ftplib.error_perm as e:
    print('anonym:', str(e).split()[0])
PY
run "python3 ftptest.py 2>&1"
run "vsftpd -v 0>&1 2>&1 | head -1"
pkill vsftpd
step "7. SSH-Server (Port 2222) mit Schlüssel und OpenVPN mit statischem Schlüssel"
useradd -m -s /bin/bash sshana; passwd -l sshana >/dev/null 2>&1
mkdir -p /home/sshana/.ssh; ssh-keygen -q -t ed25519 -N '' -f $W/id_lab
cp $W/id_lab.pub /home/sshana/.ssh/authorized_keys; chown -R sshana /home/sshana/.ssh; chmod 700 /home/sshana/.ssh; chmod 600 /home/sshana/.ssh/authorized_keys
ssh-keygen -q -t ed25519 -N '' -f $W/hostkey
cat > sshd.conf <<CONF
Port 2222
ListenAddress 127.0.0.1
HostKey $W/hostkey
PidFile $W/sshd.pid
PasswordAuthentication no
PermitRootLogin no
AllowUsers sshana
UsePAM yes
CONF
run "sshd -t -f $W/sshd.conf && echo Konfiguration-OK"
bgstart sshd 2222 /usr/sbin/sshd -f $W/sshd.conf -D
SO="-p 2222 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR -o ConnectTimeout=5"
run "ssh $SO -i $W/id_lab sshana@127.0.0.1 'echo Anmeldung mit Schlüssel erfolgreich; id -un'"
run "ssh $SO -o PreferredAuthentications=password -o PubkeyAuthentication=no sshana@127.0.0.1 true 2>&1 | tail -1"
run "ssh $SO -i $W/id_lab root@127.0.0.1 true 2>&1 | tail -1"
pkill -f 'sshd -f'
ip netns add ovs; ip netns add ovc; ip link add v0 type veth peer name v1; ip link set v0 netns ovs; ip link set v1 netns ovc
ip -n ovs addr add 10.80.0.1/24 dev v0; ip -n ovc addr add 10.80.0.2/24 dev v1; for n in ovs ovc; do ip -n $n link set lo up; done; ip -n ovs link set v0 up; ip -n ovc link set v1 up
openvpn --genkey secret s.key >/dev/null 2>&1
OV="--dev tun --proto udp --secret $W/s.key --cipher AES-256-CBC --data-ciphers AES-256-CBC --auth SHA256 --verb 3"
(ip netns exec ovs openvpn $OV --port 1194 --ifconfig 10.9.0.1 10.9.0.2 --log $W/ovs.log >/dev/null 2>&1 &)
(ip netns exec ovc openvpn $OV --remote 10.80.0.1 1194 --ifconfig 10.9.0.2 10.9.0.1 --log $W/ovc.log >/dev/null 2>&1 &)
sleep 6
run "ip netns exec ovc ping -c2 -W1 10.9.0.1 | grep -E 'transmitted' | sed 's/, time.*//'"
run "ip -n ovc -br addr | awk '/tun/ {print \$1, \$3, \$4, \$5}'"
run "grep -c 'Initialization Sequence Completed' ovc.log | sed 's/^/Verbindung aufgebaut: /'"
step "8. Fehlersuche Sicherheit: falscher Schlüssel, Konfigurationsfehler"
run "printf 'Port 2222\\nPermitRootLogn no\\n' > falsch-sshd.conf; sshd -t -f $W/falsch-sshd.conf 2>&1 | sed 's|$W/||' | head -1"
run "postfix -c $W/nichtda check 2>&1 | head -1 | sed 's|$W/||'"
run "ip netns exec ovc ping -c1 -W1 10.9.0.99 | grep transmitted | sed 's/, time.*//'"
