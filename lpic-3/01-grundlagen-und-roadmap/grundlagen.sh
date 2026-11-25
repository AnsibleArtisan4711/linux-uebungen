#!/usr/bin/env bash
# Modul 1: Rolle, Spezialisierungen, Werkzeuge und Fehlersuche-Schema bei LPIC-3. Nur lesend; Dateien unter /tmp/lpic3.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. Spezialisierungen (Stand lpi.org 25.11.2026, Version 3.0 der Prüfungsziele) und Zuordnung zu den Modulen"
cat <<'TXT'
Prüfung  Spezialisierung                          Module dieses Kurses
300      Mixed Environments                       2, 3
303      Security                                 4, 5, 6
305      Virtualization and Containerization      7, 8
306      High Availability and Storage Clusters   9, 10
TXT
step "2. Werkzeuge je Spezialisierung: sind sie im Labor vorhanden?"
run "for g in 'Mixed:samba-tool smbd winbindd smbclient net wbinfo' 'Security:openssl gpg aide auditctl nft suricata wg nmap cryptsetup apparmor_parser' 'Virtualisierung:qemu-img virsh podman buildah skopeo runc docker cloud-init ansible' 'HA:corosync crm_verify crm_simulate drbdadm haproxy keepalived multipath'; do n=\${g%%:*}; l=\${g#*:}; fehlt=''; for c in \$l; do command -v \$c >/dev/null || fehlt=\"\$fehlt \$c\"; done; echo \"\$n: \${fehlt:- alle vorhanden}\"; done"
step "3. Versionen der Hauptwerkzeuge"
run "smbd -V; openssl version | cut -d' ' -f1,2; gpg --version | head -1; aide --version 2>&1 | head -1; suricata -V; wg --version | cut -d' ' -f1,2; qemu-img --version | head -1; virsh --version; podman --version; haproxy -v | head -1; keepalived --version 2>&1 | head -1; corosync -v | head -1; drbdadm --version 2>/dev/null | grep ^DRBDADM_VERSION= ; ansible --version | head -1"
step "4. Betriebsverantwortung: Änderungsprotokoll anlegen"
cat > aenderung.txt <<'TXT'
Datum:     2026-11-25
System:    vm01 (Labor)
Änderung:  haproxy.cfg: zweiter Backend-Server
Rollback:  Datei aus Sicherung zurückspielen, haproxy neu laden
Prüfung:   haproxy -c -f haproxy.cfg
TXT
run "cut -d: -f1 aenderung.txt | tr '\n' ' '; echo"
step "5. Fehlersuche-Schema: Konfigurationsprüfung vor dem Neuladen"
printf 'global\n  daemon\ndefaults\n  mode http\nfrontend f\n  bind 127.0.0.1:8100\n  default_backend fehlt\n' > falsch.cfg
printf 'defaults\n  mode http\n  timeout connect 1s\n  timeout client 1s\n  timeout server 1s\nfrontend f\n  bind 127.0.0.1:8100\n  default_backend b\nbackend b\n  server s1 127.0.0.1:8101\n' > gut.cfg
run "haproxy -c -f falsch.cfg 2>&1 | grep -E 'ALERT|Fatal' | head -2 | sed 's/([0-9]*) //'; echo Rückgabewert \${PIPESTATUS[0]}"
run "haproxy -c -f gut.cfg 2>&1 | tail -1; echo Rückgabewert \${PIPESTATUS[0]}"
