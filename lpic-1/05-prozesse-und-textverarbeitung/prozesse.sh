#!/usr/bin/env bash
# Modul 5: Prozesse, Signale, Jobs, Prioritäten; grep, sed, awk, vi im Stapelbetrieb. Nur eigene Testprozesse (sleep).
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. Prozesse auflisten"
sleep 300 & P=$!; export P
run 'ps -o stat=,ni=,comm= -p $P'
run 'pgrep -c -x sleep'
step "2. Signale: anhalten, fortsetzen, beenden"
run 'kill -STOP $P'; run 'ps -o stat= -p $P'
run 'kill -CONT $P'; run 'ps -o stat= -p $P'
run 'kill -TERM $P'; sleep 0.3; wait $P 2>/dev/null; echo "Rückgabewert $? (128+15=143 bedeutet: durch SIGTERM beendet)"
run "kill -l TERM; kill -l 9; kill -l 18"
step "3. Jobsteuerung in einer Shell mit set -m"
bash -c 'set -m; sleep 100 & sleep 100 & jobs; kill %1; sleep 0.3; jobs; kill %2' 2>&1 | sed 's/sleep 100/sleep 100/'
step "4. Prioritäten"
nice -n 10 sleep 200 & Q=$!; export Q
run 'ps -o ni=,comm= -p $Q'
run 'renice -n 15 -p $Q | sed "s/^[0-9]*/PID/"'
run 'ps -o ni=,comm= -p $Q'
kill $Q 2>/dev/null; wait $Q 2>/dev/null
step "5. grep und reguläre Ausdrücke"
cat > server.log <<'LOG'
Nov 25 09:01:12 web01 sshd[811]: Failed password for root from 10.0.0.5 port 4022
Nov 25 09:01:15 web01 sshd[811]: Failed password for ana from 10.0.0.5 port 4023
Nov 25 09:02:40 web01 sshd[812]: Accepted publickey for ana from 10.0.0.9 port 5120
Nov 25 09:03:02 web01 cron[900]: (root) CMD (run-parts /etc/cron.hourly)
LOG
run "grep -c 'Failed' server.log"
run "grep -E 'Failed|Accepted' server.log | grep -oE 'for [a-z]+ from [0-9.]+'"
run "grep -E '^Nov 25 09:0[12]:[0-9]{2} web01 sshd' server.log | wc -l"
run "grep -v sshd server.log | cut -c1-40"
step "6. sed und awk"
run "sed -n '2p' server.log | cut -c1-60"
run "sed 's/10\\.0\\.0\\./NETZ./' server.log | head -1 | cut -c40-90"
run "awk '/Failed/ {n[\$11]++} END {for (k in n) print k, n[k]}' server.log"
run "awk '{print \$5}' server.log | sort | uniq -c | sort -rn"
step "7. vi im Stapelbetrieb (ex-Modus)"
printf 'alt eins\nalt zwei\n' > notiz.txt
run "ex -s notiz.txt <<'VI'
%s/alt/neu/g
2d
wq
VI
cat notiz.txt"
