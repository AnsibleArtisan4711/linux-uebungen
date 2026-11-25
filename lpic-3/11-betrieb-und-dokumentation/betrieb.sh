#!/usr/bin/env bash
# Modul 11: Betrieb im Unternehmen: Monitoring (Prüfskript, Prometheus-Werkzeuge), zentrales Logging (zwei rsyslog-Instanzen), Automatisierung (Ansible), Änderungsverwaltung (Git), Sicherung (restic), Störungsbehandlung, Dokumentation. Alles unter /tmp/lpic3.
. "$(dirname "$0")/../lab.sh"
lab_up
trap 'pkill -x rsyslogd 2>/dev/null; lab_down >/dev/null 2>&1' EXIT
export ANSIBLE_LOCALHOST_WARNING=False ANSIBLE_INVENTORY_UNPARSED_WARNING=False
step "1. Monitoring: Prüfskript mit Nagios-Rückgabewerten und Prometheus-Regeln"
cat > check_disk.sh <<'CHK'
#!/usr/bin/env bash
# Rückgabewerte: 0 OK, 1 WARNING, 2 CRITICAL, 3 UNKNOWN
p=$(df --output=pcent "${1:-/}" 2>/dev/null | tail -1 | tr -dc 0-9)
[ -z "$p" ] && { echo "UNKNOWN: kein Wert"; exit 3; }
if [ "$p" -ge "${3:-90}" ]; then echo "CRITICAL: $p% belegt"; exit 2
elif [ "$p" -ge "${2:-80}" ]; then echo "WARNING: $p% belegt"; exit 1
else echo "OK: $p% belegt"; exit 0; fi
CHK
run "bash check_disk.sh / 101 102 | sed 's/[0-9]*%/<n>%/'; echo Rückgabewert \${PIPESTATUS[0]}"
run "bash check_disk.sh / 1 102 | sed 's/[0-9]*%/<n>%/'; echo Rückgabewert \${PIPESTATUS[0]}"
run "bash check_disk.sh / 1 2 | sed 's/[0-9]*%/<n>%/'; echo Rückgabewert \${PIPESTATUS[0]}"
run "bash check_disk.sh /gibtsnicht; echo Rückgabewert \$?"
cat > prometheus.yml <<'YML'
global:
  scrape_interval: 15s
rule_files:
  - regeln.yml
scrape_configs:
  - job_name: lab
    static_configs:
      - targets: ['127.0.0.1:9100']
YML
cat > regeln.yml <<'YML'
groups:
  - name: lab
    rules:
      - alert: DienstDown
        expr: up == 0
        for: 1m
        labels:
          severity: critical
        annotations:
          summary: "{{ $labels.instance }} antwortet nicht"
YML
cat > regeltest.yml <<'YML'
rule_files:
  - regeln.yml
evaluation_interval: 1m
tests:
  - interval: 1m
    input_series:
      - series: 'up{instance="127.0.0.1:9100",job="lab"}'
        values: '1 1 0 0 0 0'
    alert_rule_test:
      - eval_time: 1m
        alertname: DienstDown
        exp_alerts: []
      - eval_time: 5m
        alertname: DienstDown
        exp_alerts:
          - exp_labels:
              severity: critical
              instance: 127.0.0.1:9100
              job: lab
            exp_annotations:
              summary: "127.0.0.1:9100 antwortet nicht"
YML
run "promtool check config prometheus.yml 2>&1 | grep -E 'SUCCESS|FAILED'"
run "promtool check rules regeln.yml 2>&1 | grep -E 'SUCCESS|FAILED' | sed 's/^ *//'"
run "promtool test rules regeltest.yml 2>&1 | grep -E 'SUCCESS|FAILED' | sed 's/^ *//'"
step "2. Zentrales Logging: Client-rsyslog leitet an Server-rsyslog weiter (UDP 5514 auf 127.0.0.1)"
mkdir srv cli
cat > srv.conf <<CONF
module(load="imudp")
input(type="imudp" address="127.0.0.1" port="5514")
template(name="ProHost" type="string" string="$W/srv/%HOSTNAME%.log")
*.* action(type="omfile" dynaFile="ProHost")
CONF
cat > cli.conf <<CONF
module(load="imuxsock" SysSock.Name="$W/cli/log.sock")
*.* action(type="omfile" file="$W/cli/lokal.log")
*.* action(type="omfwd" target="127.0.0.1" port="5514" protocol="udp")
CONF
run "rsyslogd -N1 -f srv.conf 2>&1 | tail -1; rsyslogd -N1 -f cli.conf 2>&1 | tail -1"
rsyslogd -f srv.conf -i $W/s.pid; rsyslogd -f cli.conf -i $W/c.pid; sleep 1
run "logger -u $W/cli/log.sock -t sicherung -p user.err 'Sicherung fehlgeschlagen'; sleep 2; grep -c 'Sicherung fehlgeschlagen' cli/lokal.log | sed 's/^/Zeilen im lokalen Protokoll: /'; ls srv | sed 's/.*/Server hat Datei je Absender: ja/'; grep -c 'Sicherung fehlgeschlagen' srv/*.log | cut -d: -f2 | sed 's/^/Zeilen im zentralen Protokoll: /'"
pkill -x rsyslogd
printf '%s/srv/*.log {\n  weekly\n  rotate 4\n  compress\n  missingok\n}\n' "$W" > logrotate.conf
run "logrotate -d logrotate.conf 2>&1 | grep -E 'rotating pattern|considering log' | head -2 | sed 's|$W/||' | cut -c1-80"
step "3. Automatisierung: Inventar, Trockenlauf mit Unterschiedsanzeige, Ausführung, Wiederholung"
cat > inventar.ini <<'INI'
[web]
w1 ansible_connection=local
w2 ansible_connection=local
[db]
d1 ansible_connection=local
INI
run "ansible-inventory -i inventar.ini --graph 2>&1 | tr -s ' \n' ' '; echo"
cat > pb.yml <<'PB'
- hosts: web
  gather_facts: false
  tasks:
    - name: Konfiguration
      ansible.builtin.copy:
        dest: /tmp/lpic3/{{ inventory_hostname }}.conf
        content: "port=8080\nhost={{ inventory_hostname }}\n"
        mode: "0644"
PB
run "ansible-playbook -i inventar.ini pb.yml --check --diff 2>&1 | grep -E '^(\+|PLAY RECAP|w[0-9])' | grep -vE '^\+\+\+' | tr -s ' '"
run "ansible-playbook -i inventar.ini pb.yml 2>&1 | grep -E '^w[0-9]' | tr -s ' '"
run "ansible-playbook -i inventar.ini pb.yml 2>&1 | grep -E '^w[0-9]' | tr -s ' '"
step "4. Änderungsverwaltung: Konfiguration in Git, Unterschiede, Rückgängig"
mkdir cfg && cd cfg
git init -q . 2>/dev/null; git config user.name Labor; git config user.email labor@lab.example
printf 'port=8080\n' > app.conf; git add app.conf; git commit -q -m "Erste Fassung"
printf 'port=9090\n' > app.conf
run "git diff --stat | tail -1 | sed 's/^ *//'"
run "git commit -q -am 'Port auf 9090 (Änderung 1)'; git log --oneline | cut -c9- | tr '\n' ';'; echo"
run "git revert --no-edit HEAD >/dev/null 2>&1; cat app.conf; git log --oneline | wc -l | sed 's/^/Einträge im Verlauf: /'"
cd ..
step "5. Sicherung und Wiederherstellung mit restic"
mkdir -p daten repo; echo wichtig > daten/a.txt; echo mehr > daten/b.txt; export RESTIC_PASSWORD=Labor-Passwort RESTIC_REPOSITORY=$W/repo
run "restic init 2>&1 | head -1 | sed 's|$W/||'"
run "restic backup daten 2>&1 | grep -E 'snapshot .* saved|Files:' | sed 's/snapshot [0-9a-f]* saved/snapshot <Kennung> saved/' | tr -s ' '"
echo "geaendert" > daten/b.txt; rm daten/a.txt
run "restic backup daten 2>&1 | grep -E 'Files:' | tr -s ' '"
run "restic snapshots --compact 2>&1 | grep -cE '^[0-9a-f]{8} ' | sed 's/^/Schnappschüsse: /'"
run "restic check 2>&1 | tail -1"
run "restic restore latest --target wiederhergestellt 2>&1 | tail -1 | sed 's/restoring.*/Wiederherstellung beendet/' | cut -c1-40; ls wiederhergestellt/daten | tr '\n' ' '; echo"
first=$(restic snapshots --compact 2>/dev/null | grep -E '^[0-9a-f]{8} ' | head -1 | cut -c1-8)
run "restic restore $first --target alt >/dev/null 2>&1; ls alt/daten | tr '\n' ' '; echo"
step "6. Störungsbehandlung: Zeitleiste aus Protokollen, Sofortmaßnahme, Nachbereitung"
cat > vorfall.log <<'LOG'
2026-11-25 10:00:01 web1 INFO Anfrage /index ok
2026-11-25 10:03:11 web1 ERROR Datenbank nicht erreichbar
2026-11-25 10:03:12 web1 ERROR Datenbank nicht erreichbar
2026-11-25 10:03:40 db1 WARN Platte 97% belegt
2026-11-25 10:04:02 db1 ERROR Schreiben fehlgeschlagen: kein Platz
2026-11-25 10:09:30 db1 INFO Protokolle bereinigt
2026-11-25 10:10:05 web1 INFO Datenbank wieder erreichbar
LOG
run "awk '{print \$4}' vorfall.log | sort | uniq -c | sort -k1,1nr -k2 | tr -s ' '"
run "grep -E 'ERROR|WARN' vorfall.log | head -1 | cut -d' ' -f1-4"
run "awk '/ERROR/ && !s {s=\$2} /wieder erreichbar/ {e=\$2} END {print \"Erster Fehler\", s, \"Behebung\", e}' vorfall.log"
run "awk '/ERROR/ && !s {split(\$2,a,\":\"); s=a[1]*3600+a[2]*60+a[3]} /wieder erreichbar/ {split(\$2,b,\":\"); e=b[1]*3600+b[2]*60+b[3]} END {printf \"Dauer der Störung: %d Minuten %d Sekunden\\n\", (e-s)/60, (e-s)%60}' vorfall.log"
step "7. Dokumentation: Betriebshandbuch prüfen"
cat > betriebshandbuch.md <<'MD'
# Betriebshandbuch Webdienst
## Zweck
## Architektur
## Betrieb
## Sicherung und Wiederherstellung
## Störungen
MD
run "grep -c '^## ' betriebshandbuch.md | sed 's/^/Abschnitte: /'"
run "for s in Zweck Architektur Betrieb 'Sicherung und Wiederherstellung' Störungen Kontakte; do grep -q \"^## \$s\" betriebshandbuch.md && echo \"\$s: vorhanden\" || echo \"\$s: fehlt\"; done"
step "8. Fehlersuche im Betrieb: Konfigurationen und Sicherung prüfen"
printf 'module(load="imudp")\ninput(type="imudp" port=)\n' > rs-falsch.conf
run "rsyslogd -N1 -f rs-falsch.conf 2>&1 | grep -iE 'error|invalid|syntax' | head -1 | sed 's/^rsyslogd: //; s|$W/||' | cut -c1-110"
printf 'scrape_configs:\n  - job_name: x\n    static_configs: nein\n' > pm-falsch.yml
run "promtool check config pm-falsch.yml 2>&1 | grep -E 'FAILED|error' | head -1 | cut -c1-110"
run "ls repo/data | head -1 | sed 's/.*/Datenverzeichnis des Repositorys vorhanden/'; f=\$(find repo/data -type f | head -1); printf 'x' >> \$f; restic check 2>&1 | grep -E 'Fatal|error|ciphertext|invalid|Pack' | head -1 | cut -c1-110"
printf -- '- hosts: web\n  gather_facts: false\n  tasks:\n    - name: schlägt fehl\n      ansible.builtin.command: /bin/false\n' > pb-fehler.yml
run "ansible-playbook -i inventar.ini pb-fehler.yml 2>&1 | grep -E '^w[0-9]' | tr -s ' '"
