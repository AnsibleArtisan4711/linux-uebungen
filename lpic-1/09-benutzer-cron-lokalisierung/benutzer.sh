#!/usr/bin/env bash
# Modul 9: Benutzer, Gruppen, Kontodateien, Skeleton, Cron, Lokalisierung. Alle Änderungen in einem Sandkasten-Wurzelverzeichnis (--root), nicht im echten System.
. "$(dirname "$0")/../lab.sh"
lab_up
R=$W/root; mkdir -p $R/etc $R/home $R/dev $R/bin $R/usr/sbin; mknod -m 666 $R/dev/null c 1 3; cp /bin/bash $R/bin/bash; cp /usr/sbin/nologin $R/usr/sbin/nologin
cp /etc/login.defs $R/etc/; cp -r /etc/skel $R/etc/skel
head -3 /etc/passwd > $R/etc/passwd; head -3 /etc/group > $R/etc/group; : > $R/etc/shadow; : > $R/etc/gshadow; chmod 640 $R/etc/shadow $R/etc/gshadow
echo 'Datei im Skeleton' > $R/etc/skel/willkommen.txt
step "1. Gruppen und Benutzer anlegen (Sandkasten)"
cmd groupadd -R $R -g 2001 team
run "useradd -R $R -m -u 2001 -g team -s /bin/bash -c 'Ana Beispiel' ana"
cmd useradd -R $R -m -u 2002 -G team -s /usr/sbin/nologin ben
cmd usermod -R $R -aG team ana
run "usermod -R $R -p \"\$(openssl passwd -6 -salt labsalt 'Labor-Passwort-1')\" ana; echo Rückgabewert \$?"
step "2. Kontodateien lesen"
run "grep -E '^(ana|ben):' $R/etc/passwd"
run "grep -E '^team:' $R/etc/group"
run "cut -d: -f1,2 $R/etc/shadow | sed -E 's/^(ana:\\\$6\\\$labsalt\\\$).*/\\1.../'"
run "stat -c '%a %n' $R/etc/passwd $R/etc/shadow | sed 's|$R||'"
step "3. Skeleton und Standardwerte"
run "ls -A $R/etc/skel | tr '\n' ' '; echo"
run "ls -A $R/home/ana | tr '\n' ' '; echo"
run "grep -E '^(UID_MIN|UID_MAX|PASS_MAX_DAYS|UMASK)' $R/etc/login.defs | tr -s ' '"
step "4. Kennwortalterung"
cmd chage -R $R -M 90 -W 7 ana
run "chage -R $R -l ana | sed -n '5,7p'"
step "5. Löschen"
cmd userdel -R $R -r ben
run "grep -c '^ben:' $R/etc/passwd; ls $R/home"
step "6. Cron: Zeitangaben prüfen"
cat > $W/crontab.txt <<'CT'
# m h dom mon dow Befehl
30 2 * * 1-5 /usr/local/bin/sicherung.sh
*/15 * * * * /usr/bin/true
0 6 1 * * /usr/bin/true
CT
run "crontab -n $W/crontab.txt && echo 'Syntax in Ordnung'"
printf '99 2 * * * /bin/true\n' > $W/falsch.txt
run "crontab -n $W/falsch.txt 2>&1 | head -2"
run "command -v at atd cron anacron"
step "7. Lokalisierung und Zeitzone"
run "locale -a | head -4"
run "LC_ALL=C.UTF-8 date -u -d '2026-11-25 12:00' '+%A, %d. %B %Y'"
run "TZ=Europe/Vienna date -d '2026-07-01 12:00 UTC' '+%H:%M %Z'; TZ=Europe/Vienna date -d '2026-12-01 12:00 UTC' '+%H:%M %Z'"
run "printf 'Grüße\n' | iconv -f UTF-8 -t ISO-8859-1 | od -An -c | head -1"
