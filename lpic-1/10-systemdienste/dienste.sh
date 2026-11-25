#!/usr/bin/env bash
# Modul 10: Zeit, Protokollierung, Logrotation, Mail-Grundlagen, systemd-Units. rsyslog läuft mit eigener Konfiguration und eigenem Socket im Sandkasten.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. Zeit und Zeitzonen"
run "date -u -d @0 '+%Y-%m-%d %H:%M:%S %Z'"
run "TZ=Europe/Vienna date -d '2026-03-29 01:30 UTC' '+%H:%M %Z'"
run "hwclock --show 2>&1 | head -1"
run "timedatectl 2>&1 | head -2"
step "2. Zeitsynchronisation: chrony-Konfiguration lesen"
printf 'pool 2.pool.ntp.org iburst maxsources 4\nmakestep 1.0 3\nrtcsync\n' > chrony.conf
run "chronyd -p -f chrony.conf 2>&1 | head -4"
step "3. Protokollierung mit rsyslog (eigene Konfiguration)"
cat > rsyslog.conf <<RS
module(load="imuxsock" SysSock.Use="off")
input(type="imuxsock" Socket="$W/log.sock")
template(name="einfach" type="string" string="%syslogfacility-text%.%syslogseverity-text% %programname%: %msg%\n")
local0.*    action(type="omfile" file="$W/lokal0.log" template="einfach")
*.warning   action(type="omfile" file="$W/warnungen.log" template="einfach")
RS
run "rsyslogd -N1 -f $W/rsyslog.conf 2>&1 | tail -1 | sed 's|$W/||'"
rsyslogd -n -f $W/rsyslog.conf -i $W/rsyslog.pid >/dev/null 2>&1 &
RP=$!; sleep 1
run "logger -u $W/log.sock -t uebung -p local0.notice 'Hallo aus local0'"
run "logger -u $W/log.sock -t uebung -p user.err 'Fehlermeldung'"
sleep 1
run "cat $W/lokal0.log"
run "cat $W/warnungen.log"
kill $RP 2>/dev/null; wait $RP 2>/dev/null
step "4. Logrotation"
seq 1 200 | sed 's/^/Zeile /' > $W/app.log
cat > logrotate.conf <<LR
$W/app.log {
    rotate 2
    size 1k
    compress
    missingok
    notifempty
}
LR
run "logrotate -d -s $W/lr.state logrotate.conf 2>&1 | grep -E 'considering|rotating|compressing' | sed 's|$W/||' | head -3"
run "logrotate -f -s $W/lr.state logrotate.conf; ls app.log*"
step "5. Mail-Grundlagen: Postfix-Werte und Aliase (ohne Versand)"
run "postconf -d mail_version | tr -s ' '"
run "postconf -d myorigin inet_interfaces | tr -s ' '"
printf 'root: ana\nwebmaster: ana, ben\n' > aliases
run "postalias $W/aliases && postmap -q webmaster hash:$W/aliases"
step "6. Dienste und systemd-Units"
cat > uebung.service <<'UN'
[Unit]
Description=Uebungsdienst
[Service]
ExecStart=/usr/bin/sleep 1000
[Install]
WantedBy=multi-user.target
UN
run "systemd-analyze verify $W/uebung.service 2>&1 | grep -v IPv6; echo Rückgabewert \${PIPESTATUS[0]}"
run "systemctl status ssh 2>&1 | head -2"
run "command -v cupsd lpstat lp || echo 'CUPS nicht installiert: Druckdienste hier nicht ausgeführt'"
