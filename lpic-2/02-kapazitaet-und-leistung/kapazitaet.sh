#!/usr/bin/env bash
# Modul 2: Auslastung messen (CPU, Speicher, Platte, Netz), Protokolle auswerten, Bedarf hochrechnen. Alles unter /tmp/lpic2.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. Auslastung messen: Lastwerte und Zeitreihe"
run "cut -d' ' -f1-3 /proc/loadavg"
run "nproc"
run "vmstat 1 3"
step "2. CPU: Last erzeugen und messen"
timeout 4 sh -c 'while :; do :; done' &
timeout 4 sh -c 'while :; do :; done' &
sleep 1
run "mpstat 1 1 | awk '/Average/ {printf \"user>50%%: %s\\n\", (\$3>50 ? \"ja\" : \"nein\")}'"
run "ps -eo pcpu,comm --sort=-pcpu | sed -n '2,3p' | awk '{print (\$1>50 ? \"hoch\" : \"niedrig\"), \$2}'"
wait
step "3. Speicher: Seiten, Cache und Auslagerung"
run "free -m"
run "grep -E '^(MemTotal|MemAvailable|SwapTotal|Dirty):' /proc/meminfo"
run "grep -E '^(pswpin|pswpout) ' /proc/vmstat"
step "4. Platte und I/O: Schreiblast auf einem Loop-Gerät, Messung mit iostat"
img_loop io 64M
run "dd if=/dev/zero of=$DEV bs=1M count=48 oflag=direct 2>&1 | tail -1"
run "awk '\$3==\"${DEV##*/}\" {print \"abgeschlossene Schreibvorgänge:\", \$8, \" Sektoren geschrieben:\", \$10}' /proc/diskstats"
run "iostat -dx -y 1 1 | grep -E '^(Device|${DEV##*/})' | awk '{print \$1, \$2, \$3, \$8, \$9}'"
run "df -h / | awk 'NR==2 {print \$2, \$3, \$5}'"
step "5. Netz: Zähler der Schnittstellen und Sockets"
run "ip -s link show lo"
run "ss -s | head -2"
run "awk 'NR>2 {n++} END {print n, \"Schnittstellen in /proc/net/dev\"}' /proc/net/dev"
step "6. Protokollbasierte Planung: Anfragen pro Stunde aus einem Zugriffsprotokoll"
awk 'BEGIN{srand(7); for(h=8;h<=11;h++){n=(h==10)?30:(h==9?20:10); for(i=0;i<n;i++) printf "192.0.2.%d - - [25/Nov/2026:%02d:%02d:00 +0100] \"GET /index.html HTTP/1.1\" 200 512\n", int(rand()*5)+1, h, i%60}}' > access.log
run "wc -l < access.log"
run "awk -F'[:[]' '{c[\$3]++} END {for (h in c) print h, c[h]}' access.log | sort"
run "awk '{print \$1}' access.log | sort | uniq -c | sort -k1,1nr -k2 | head -2"
step "7. Bedarf vorhersagen: lineare Hochrechnung des Plattenbedarfs (erfundene Messwerte)"
cat > messwerte.txt <<'DATA'
1 40
2 44
3 49
4 53
5 58
DATA
run "awk '{x+=\$1; y+=\$2; xx+=\$1*\$1; xy+=\$1*\$2; n++} END {b=(n*xy-x*y)/(n*xx-x*x); a=(y-b*x)/n; printf \"Anstieg %.1f GB je Monat, Gerade y = %.1f + %.1f*x\\n\", b, a, b; printf \"Monat 12: %.0f GB; 100 GB erreicht in Monat %.1f\\n\", a+b*12, (100-a)/b}' messwerte.txt"
step "8. Fehlersuche: wer belastet das System?"
run "ps -eo stat= | cut -c1 | sort | uniq -c | sort -k1,1nr | head -3"
run "ps -eo pcpu=,comm= --sort=-pcpu | head -2"
