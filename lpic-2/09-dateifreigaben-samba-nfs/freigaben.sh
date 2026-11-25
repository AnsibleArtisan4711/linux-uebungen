#!/usr/bin/env bash
# Modul 9: Dateifreigaben mit Samba (eigener smbd auf Port 4455) und NFS (nur Exportliste, kein NFS-Server im Kernel). Alles unter /tmp/lpic2; Testbenutzer smbana wird angelegt und am Ende gelöscht.
. "$(dirname "$0")/../lab.sh"
lab_up; chmod 755 $W
stopall() { pkill -x smbd 2>/dev/null; exportfs -ua 2>/dev/null; userdel smbana 2>/dev/null; }
trap 'stopall; lab_down >/dev/null 2>&1' EXIT
mkdir -p share priv lock state cache pid; echo hallo > share/datei.txt; chmod 777 share
step "1. Samba-Überblick: Programme und Konfigurationsprüfung"
run "smbd -V; command -v smbd nmbd smbclient smbpasswd testparm pdbedit | sed 's|.*/||' | tr '\n' ' '; echo"
step "2. smb.conf: Konfiguration schreiben und prüfen"
cat > smb.conf <<CONF
[global]
  workgroup = LAB
  server string = Uebung
  security = user
  map to guest = never
  smb ports = 4455
  interfaces = 127.0.0.1
  bind interfaces only = yes
  disable netbios = yes
  passdb backend = tdbsam:$W/priv/passdb.tdb
  private dir = $W/priv
  lock directory = $W/lock
  state directory = $W/state
  cache directory = $W/cache
  pid directory = $W/pid
  ncalrpc dir = $W/pid
  log file = $W/log.%m
  load printers = no
  printing = bsd
  printcap name = /dev/null
[daten]
  path = $W/share
  read only = no
  valid users = smbana
[nur-lesen]
  path = $W/share
  read only = yes
  guest ok = no
CONF
run "testparm -s smb.conf 2>&1 | grep -E 'Loaded services|Server role|^\\[' "
printf '[global]\n  workgrop = LAB\n  security = usr\n' > falsch.conf
run "testparm -s falsch.conf 2>&1 | grep -iE 'unknown parameter|invalid|ERROR' | head -2 | sed 's|/tmp/lpic2/||'"
run "testparm -sv smb.conf 2>/dev/null | grep -E '^\\s*(map to guest|server min protocol|server signing|ntlm auth) ' | sed 's/^ *//'"
step "3. Benutzer und Rechte: Linux-Konto und Samba-Kennwort getrennt"
run "useradd -M -s /usr/sbin/nologin smbana; id -un smbana"
run "printf 'Labor1\\nLabor1\\n' | smbpasswd -c smb.conf -a -s smbana"
run "pdbedit -s smb.conf -L | cut -d: -f1,2"
step "4. smbd starten (Port 4455) und mit dem Client prüfen"
bgstart smbd 4455 smbd -F -s $W/smb.conf
run "smbclient -p 4455 -L 127.0.0.1 -U smbana%Labor1 2>&1 | grep -E 'daten|nur-lesen' | awk '{print \$1, \$2}'"
run "smbclient -p 4455 //127.0.0.1/daten -U smbana%Labor1 -c 'ls' 2>&1 | grep -E 'datei.txt' | awk '{print \$1}'"
run "smbclient -p 4455 //127.0.0.1/daten -U smbana%Labor1 -c 'put smb.conf neu.txt; ls' 2>&1 | grep -cE 'neu.txt' | sed 's/^/Zeilen mit neu.txt: /'"
run "smbclient -p 4455 //127.0.0.1/daten -U smbana%Labor1 -c 'mkdir unter; ls' 2>&1 | grep -E ' unter' | awk '{print \$1, \$2}'"
step "5. Zugriff verweigern: falsches Kennwort, unbekannte Freigabe, Benutzer nicht erlaubt"
run "smbclient -p 4455 //127.0.0.1/daten -U smbana%falsch -c ls 2>&1 | head -1"
run "smbclient -p 4455 //127.0.0.1/gibtsnicht -U smbana%Labor1 -c ls 2>&1 | head -1"
run "smbclient -p 4455 //127.0.0.1/nur-lesen -U smbana%Labor1 -c 'put smb.conf x.txt' 2>&1 | grep -E 'NT_STATUS' | head -1 | sed 's/.*\\(NT_STATUS[A-Z_]*\\).*/\\1/'"
smbpasswd -c smb.conf -d smbana >/dev/null 2>&1
run "smbclient -p 4455 //127.0.0.1/daten -U smbana%Labor1 -c ls 2>&1 | head -1"
smbpasswd -c smb.conf -e smbana >/dev/null 2>&1
step "6. Samba-Wartung: Verbindungen und Sperren"
run "smbstatus -b 2>&1 | grep -E 'Samba version|Username'"
run "ls $W/lock | tr '\\n' ' ' | cut -c1-50; echo"
stopall; sleep 1
step "7. NFS: Exportliste (Server im Kernel fehlt: nur die Verwaltung der Exportliste wird geprüft)"
mkdir -p nfsroot
run "cat /proc/filesystems | grep -c nfs | sed 's/^0$/kein NFS-Treiber im Kernel (weder Server noch Client)/'"
run "exportfs -o rw,sync,no_subtree_check 127.0.0.1:$W/nfsroot 2>&1; exportfs -v | sed 's|$W|<Sandkasten>|'"
run "exportfs -u 127.0.0.1:$W/nfsroot; exportfs -v | wc -l | sed 's/^/Exporte nach dem Aufheben: /'"
printf '/srv/daten 192.0.2.0/24(rw,sync,root_squash,no_subtree_check)\n/srv/lesen *(ro,all_squash)\n' > exports
run "awk '{print \$1, \$2}' exports"
run "showmount -e 127.0.0.1 2>&1 | head -1 | cut -c1-70"
run "command -v mount.nfs mount.cifs rpcinfo | sed 's|.*/||' | tr '\\n' ' '; echo"
step "8. Fehlersuche: Konfiguration, Rechte, Protokolle"
run "grep -c . $W/log.smbd | sed 's/^[0-9]*$/Protokolldatei log.smbd ist vorhanden/'"
