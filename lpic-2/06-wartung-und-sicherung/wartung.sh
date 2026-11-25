#!/usr/bin/env bash
# Modul 6: Quellcode übersetzen, gemeinsame Bibliotheken, Sicherungen, Benachrichtigung, Wartungsautomatisierung. Alles unter /tmp/lpic2.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. Aus dem Quellcode bauen: Quelltext, Makefile, Installation in ein eigenes Präfix"
mkdir -p hallo-1.0 && cd hallo-1.0
cat > hallo.c <<'C'
#include <stdio.h>
int main(void) { puts("Hallo aus dem Quellcode"); return 0; }
C
cat > Makefile <<'MK'
PREFIX ?= /usr/local
hallo: hallo.c
	$(CC) -O2 -o hallo hallo.c
install: hallo
	install -D -m 0755 hallo $(DESTDIR)$(PREFIX)/bin/hallo
clean:
	rm -f hallo
MK
cd ..
run "tar czf hallo-1.0.tar.gz hallo-1.0 && tar tzf hallo-1.0.tar.gz | sort | head -3"
run "mkdir src && tar xzf hallo-1.0.tar.gz -C src && make -C src/hallo-1.0 2>&1 | sed 's/^make: //'"
run "make -C src/hallo-1.0 install PREFIX=/opt/hallo DESTDIR=$W/inst 2>&1 | grep -c install | sed 's/.*/Installationsschritte: &/'"
run "$W/inst/opt/hallo/bin/hallo"
run "find inst -type f | sed 's|^|  |'"
step "2. Paket und Quellcode zusammen: Pakete als Quelle, Abhängigkeiten der Übersetzung"
run "dpkg -s build-essential 2>&1 | grep -E '^(Status)' | head -1"
run "apt-get -s build-dep hello 2>&1 | grep -E 'E:|must|Skipping' | head -1 | cut -c1-70"
run "dpkg -S /usr/bin/make | cut -d: -f1"
step "3. Gemeinsame Bibliotheken: eigene Bibliothek bauen und finden lassen"
mkdir -p lib && cat > lib/gruss.c <<'C'
const char *gruss(void) { return "Hallo aus der Bibliothek"; }
C
cat > lib/main.c <<'C'
#include <stdio.h>
const char *gruss(void);
int main(void) { puts(gruss()); return 0; }
C
run "gcc -shared -fPIC -o lib/libgruss.so.1 -Wl,-soname,libgruss.so.1 lib/gruss.c && ln -s libgruss.so.1 lib/libgruss.so && gcc -o lib/main lib/main.c -Llib -lgruss && echo gebaut"
run "lib/main 2>&1 | head -1"
run "LD_LIBRARY_PATH=$W/lib lib/main"
run "ldd lib/main | grep gruss | sed 's/ (0x.*//'"
run "LD_LIBRARY_PATH=$W/lib ldd lib/main | grep gruss | sed 's|=> .*/lib/|=> <Sandkasten>/lib/|; s/ (0x.*//'"
echo "$W/lib" > gruss.conf
run "ldconfig -C $W/ld.cache -f $W/gruss.conf && ldconfig -C $W/ld.cache -p | grep -c gruss | sed 's/.*/Einträge im eigenen Cache: &/'"
step "4. Sicherungskonzepte: vollständig, inkrementell, Schnappschuss mit Hardlinks"
mkdir -p daten/a && echo eins > daten/a/1.txt && echo zwei > daten/2.txt
run "tar --listed-incremental=$W/snap.snar -czf voll.tgz daten && tar tzf voll.tgz | wc -l | sed 's/.*/Einträge Vollsicherung: &/'"
echo drei > daten/3.txt
run "tar --listed-incremental=$W/snap.snar -czf inkr.tgz daten && tar tzf inkr.tgz | grep -v '/$' | sed 's/^/  /'"
mkdir -p bak; rsync -a daten/ bak/t1/
echo vier > daten/4.txt
run "rsync -a --link-dest=$W/bak/t1 daten/ bak/t2/ && ls -i bak/t1/2.txt bak/t2/2.txt | awk '{print \$1}' | uniq | wc -l | sed 's/.*/verschiedene Inodes für 2.txt: &/'"
run "ls bak/t2 | tr '\n' ' '; echo"
step "5. Sicherungswerkzeuge: cpio, dd, Abbild und Prüfsumme"
run "find daten -type f | cpio -o -H newc --quiet > daten.cpio && cpio -t --quiet < daten.cpio | sort | tr '\n' ' '; echo"
run "dd if=daten.cpio of=abbild.img bs=512 conv=sync 2>&1 | tail -1 | sed 's/, .*//'"
run "sha256sum daten.cpio | cut -c1-12 | sed 's/.*/Prüfsumme (Anfang): &.../'"
run "tar tzf voll.tgz | head -2"
step "6. Systembenachrichtigung: Protokoll statt Mail (Mail wird nicht versendet)"
run "logger -t sicherung -p user.notice 'Sicherung beendet' && echo gesendet"
run "command -v mail mailx sendmail msmtp | sed 's|.*/||' | tr '\n' ' '; echo"
run "printf 'MAILTO=admin@lab.example\n0 3 * * * /usr/local/bin/sicherung.sh\n' > crontab.txt; crontab -n crontab.txt"
step "7. Wartungsautomatisierung: Timer und Service prüfen"
cat > sicherung.service <<'UNIT'
[Unit]
Description=Nächtliche Sicherung (Übung)
[Service]
Type=oneshot
ExecStart=/bin/true
UNIT
cat > sicherung.timer <<'UNIT'
[Unit]
Description=Sicherung täglich um 03:00
[Timer]
OnCalendar=*-*-* 03:00:00
Persistent=true
[Install]
WantedBy=timers.target
UNIT
run "systemd-analyze verify ./sicherung.service ./sicherung.timer 2>&1 | grep -v -i ipv6; echo Rückgabewert \${PIPESTATUS[0]}"
run "systemd-analyze calendar '*-*-* 03:00:00' | grep -E 'Normalized'"
step "8. Fehlersuche: Übersetzung scheitert"
cat > fehler.c <<'C'
#include <nichtda.h>
int main(void){return 0;}
C
run "gcc -o fehler fehler.c 2>&1 | head -1 | sed 's|^[^:]*:[0-9]*:[0-9]*: ||'"
run "gcc -o fehler2 /dev/null 2>&1 | head -1 | sed 's|.*: ||'"
run "ldd /bin/ls | grep -c 'not found' | sed 's/.*/fehlende Bibliotheken bei ls: &/'"
