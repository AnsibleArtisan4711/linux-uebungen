#!/usr/bin/env bash
# Modul 1: Arbeitsweise eines Linux-Engineers: Werkzeug-Inventar, Befehlsdisziplin, Dokumentation, Fehlersuche nach Schema. Alles unter /tmp/lpic2.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. Werkzeug-Inventar: sind die Dienste dieses Kurses vorhanden, und in welcher Version?"
run "named -v 2>&1 | head -1"
run "apache2 -v 2>&1 | head -1"
run "nginx -v 2>&1"
run "squid -v 2>&1 | head -1"
run "smbd -V"
run "postconf -d mail_version | tr -s ' '"
run "dovecot --version"
run "dhcpd --version 2>&1"
run "slapd -VV 2>&1 | head -1 | cut -c1-60"
run "mdadm --version 2>&1"
step "2. Befehlsdisziplin: erst Hilfe lesen, dann ausführen"
run "type -a ls | head -2"
run "help cd | sed -n '1,2p'"
run "ls --help | sed -n '1,3p'"
step "3. Betriebsdokumentation: ein Änderungsprotokoll mit festem Aufbau"
cat > aenderung.txt <<'DOC'
Datum:      2026-11-25
System:     srv01 (Labor)
Änderung:   Pufferzeit der Zone lab.example von 3600 auf 7200 erhöht
Rollback:   Sicherung /var/backups/lab.example.zone.20261125
Prüfung:    named-checkzone lab.example lab.example.zone -> OK
DOC
run "cat aenderung.txt"
run "grep -c ':' aenderung.txt"
step "4. Fehlersuche nach Schema: Symptom, Eingrenzung, Prüfung, Ursache"
printf 'options { directory "/tmp"; \nzone "lab.example" { type master; file "x.zone"; };\n' > falsch.conf
run "named-checkconf falsch.conf; echo Rückgabewert \$?"
printf 'options { directory "/tmp"; };\nzone "lab.example" { type master; file "x.zone"; };\n' > gut.conf
run "named-checkconf gut.conf; echo Rückgabewert \$?"
run "ss -ltn | awk 'NR>1 {n++} END {print n+0, \"lauschende TCP-Sockets\"}'"
run "ip -br link | awk '{print \$2}' | sort | uniq -c"
