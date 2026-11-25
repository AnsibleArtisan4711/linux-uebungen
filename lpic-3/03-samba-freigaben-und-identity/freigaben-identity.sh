#!/usr/bin/env bash
# Modul 3: Samba-Freigaben mit ACLs und VFS-Modulen, Linux-Client, NFS-Exporte, FreeIPA-Werkzeuge (Prüfung). smbd auf 127.0.0.1:4456, Testbenutzer smbtest wird am Ende gelöscht. Alles unter /tmp/lpic3.
. "$(dirname "$0")/../lab.sh"
lab_up; chmod 755 $W
stopall() { pkill -x smbd 2>/dev/null; pkill -x samba-dcerpcd 2>/dev/null; exportfs -ua 2>/dev/null; userdel smbtest 2>/dev/null; groupdel projekt 2>/dev/null; }
trap 'stopall; lab_down >/dev/null 2>&1' EXIT
mkdir -p share priv lock state cache pid; groupadd projekt; useradd -M -s /usr/sbin/nologin -G projekt smbtest
echo hallo > share/datei.txt; echo geheim > share/.versteckt; echo x > share/muell.tmp; chgrp projekt share; chmod 2770 share; chgrp projekt share/*; chmod 660 share/*
cat > smb.conf <<CONF
[global]
  workgroup = LAB
  security = user
  map to guest = never
  smb ports = 4456
  interfaces = 127.0.0.1
  bind interfaces only = yes
  disable netbios = yes
  passdb backend = tdbsam:$W/priv/passdb.tdb
  private dir = $W/priv
  lock directory = $W/lock
  state directory = $W/state
  cache directory = $W/cache
  pid directory = $W/pid
  log file = $W/log.%m
  server min protocol = SMB2
  server signing = mandatory
[projekt]
  path = $W/share
  valid users = @projekt
  force group = projekt
  create mask = 0660
  directory mask = 2770
  hide dot files = yes
  veto files = /*.tmp/
  vfs objects = acl_xattr recycle
  recycle:repository = .papierkorb
  recycle:keeptree = yes
  map acl inherit = yes
  store dos attributes = yes
  read only = no
CONF
step "1. Freigabe mit POSIX-Rechten und ACLs"
run "testparm -s smb.conf 2>&1 | grep -E 'Loaded services|Server role'"
run "ls -ld share | awk '{print \$1, \$3, \$4}'"
run "setfacl -m u:nobody:r-x share && getfacl -p share 2>/dev/null | grep -E '^(user:nobody|group::|mask)'"
run "setfacl -x u:nobody share; getfacl -p share 2>/dev/null | grep -c 'user:nobody' | sed 's/^/ACL-Einträge für nobody nach dem Entfernen: /'"
step "2. VFS-Module und Freigabeoptionen: Papierkorb, Sperrliste, versteckte Dateien"
printf 'Labor1\nLabor1\n' | smbpasswd -c smb.conf -a -s smbtest >/dev/null; echo "\$ smbpasswd -a smbtest: Rückgabewert $?"
run "testparm -s smb.conf 2>/dev/null | grep -E '^\s*(vfs objects|veto files|hide dot files|server signing) ' | sed 's/^\s*//'"
bgstart smbd 4456 smbd -s $W/smb.conf -D; sleep 1
SM="smbclient -p 4456 //127.0.0.1/projekt -U smbtest%Labor1"
run "$SM -c ls 2>&1 | awk '/^  [a-z.]/ && \$1 !~ /^\.\.?\$/ {print \$1, \$2}' | sort | tr '\n' ';'; echo"
run "$SM -c 'put smb.conf zu-loeschen.txt; del zu-loeschen.txt' 2>&1 | grep -c NT_STATUS | sed 's/^/Fehlermeldungen: /'"
run "ls -A share | tr '\n' ' '; echo; ls share/.papierkorb 2>/dev/null | tr '\n' ' '; echo"
run "$SM -c 'put smb.conf x.tmp' 2>&1 | grep -oE 'NT_STATUS_[A-Z_]+' | head -1"
step "3. NT-ACLs (Erweiterte Attribute) und Zugriff als Linux-Client"
run "$SM -c 'put smb.conf neu.txt' 2>&1 | grep -c 'putting file' | sed 's/^/Datei übertragen: /'; getfattr -d -m '^security' share/neu.txt 2>/dev/null | grep -oE '^security\.[A-Za-z]+' | sort -u"
run "$SM -c 'allinfo neu.txt' 2>&1 | grep -E '^(attributes|create_time)' | sed 's/create_time.*/create_time vorhanden/'"
run "ls -l share/neu.txt | awk '{print \$1, \$3, \$4}'"
run "$SM -c 'get datei.txt $W/geholt.txt' 2>&1 | grep -c 'getting file' | sed 's/^/Datei geholt: /'; cat geholt.txt"
run "command -v mount.cifs smbtree cifscreds | sed 's|.*/||' | tr '\n' ' '; echo; echo 'mount.cifs fehlt: Einhängen der Freigabe nicht ausgeführt'"
step "4. Windows-Clients und Gruppenrichtlinien (nicht ausgeführt)"
echo "Im Labor gibt es keinen Windows-Client. Gruppenrichtlinien liegen in SYSVOL (\\\\lab.example\\sysvol); der DC aus Modul 2 stellt die Freigabe bereit. Prüfung der Freigabe:"
run "ls /usr/share/samba/setup 2>/dev/null | grep -c . | sed 's/^/Vorlagen für die Domänenanlage: /'"
step "5. FreeIPA: Architektur und Werkzeuge"
run "command -v ipa ipa-server-install ipa-client-install kinit krb5kdc ldapsearch dig | sed 's|.*/||' | tr '\n' ' '; echo"
cat <<'TXT'
# nicht ausgeführt: FreeIPA-Server und -Client sind im Labor nicht installiert. Bestandteile laut Fachwissen:
#   389 Directory Server (LDAP), MIT Kerberos (KDC), Dogtag (Zertifikate), BIND (DNS), Apache (Weboberfläche und API)
TXT
step "6. FreeIPA: Verwaltung und Vertrauensstellung zu Active Directory (Befehle, nicht ausgeführt)"
cat <<'TXT'
# ipa user-add ana --first=Ana --last=Muster
# ipa group-add-member team --users=ana
# ipa hbacrule-add erlaube-ssh   (Host-based Access Control)
# ipa trust-add --type=ad lab.example --admin Administrator --password
TXT
step "7. NFS mit Kerberos: Exportoptionen"
run "exportfs -o rw,sync,no_subtree_check,sec=krb5p 127.0.0.1:$W/share 2>&1; exportfs -v | grep -oE 'sec=[a-z0-9:]+|root_squash' | tr '\n' ' '; echo"
run "exportfs -u 127.0.0.1:$W/share; exportfs -v | wc -l | sed 's/^/Exporte nach dem Aufheben: /'"
run "grep -c nfs /proc/filesystems | sed 's/^0\$/kein NFS im Kernel: Einhängen nicht ausgeführt/'"
printf '/srv/projekt  *.lab.example(rw,sync,sec=krb5p)\n' > exports.beispiel
printf '/srv  /etc/auto.srv  --timeout=60\n' > auto.master.beispiel
run "cut -d' ' -f1 exports.beispiel auto.master.beispiel | tr '\n' ' '; echo; command -v automount || echo 'automount (autofs) nicht installiert'"
step "8. Fehlersuche: Anmeldung, Freigabe, Signierung, Konfiguration"
run "smbclient -p 4456 //127.0.0.1/projekt -U smbtest%falsch -c ls 2>&1 | head -1"
run "smbclient -p 4456 //127.0.0.1/gibtsnicht -U smbtest%Labor1 -c ls 2>&1 | head -1"
run "smbcontrol -s smb.conf smbd ping 2>&1 | grep -c PONG | sed 's/^/Antworten auf smbcontrol ping: /'"
printf '[global]\n  workgrop = LAB\n' > falsch.conf
run "testparm -s falsch.conf 2>&1 | grep -i 'unknown parameter' | head -1"
