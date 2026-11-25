#!/usr/bin/env bash
# Modul 5: Host-Sicherheit: Härtung, Integrität (AIDE), Audit-Werkzeuge, Ressourcenkontrolle, DAC, MAC. Alles unter /tmp/lpic3.
. "$(dirname "$0")/../lab.sh"
lab_up
trap 'chattr -i $W/dac/fest.txt 2>/dev/null; lab_down >/dev/null 2>&1' EXIT
step "1. Host-Härtung: Kernel-Parameter und Rechte lesen"
run "sysctl kernel.randomize_va_space fs.protected_symlinks fs.protected_hardlinks kernel.kptr_restrict net.ipv4.conf.all.rp_filter 2>&1 | tr -s ' '"
run "find /usr/bin /usr/sbin -xdev -perm -4000 -type f 2>/dev/null | wc -l | sed 's|^|SUID-Programme in /usr/bin und /usr/sbin: |'; find /usr/bin -xdev -perm -4000 -type f -name 'su' -o -xdev -perm -4000 -type f -name 'passwd' | sed 's|.*/||' | sort | tr '\n' ' '; echo"
run "awk -F: '\$2 == \"\" {print \$1}' /etc/shadow | wc -l | sed 's|^|Konten ohne Kennwort in /etc/shadow: |'"
run "passwd -S root 2>&1 | cut -d' ' -f1,2"
step "2. Secure Boot und Integrität: Prüfwerkzeuge"
run "[ -d /sys/firmware/efi ] && echo 'UEFI aktiv' || echo 'kein /sys/firmware/efi: kein UEFI, Secure Boot nicht prüfbar'"
run "[ -e /sys/kernel/security/ima ] && echo 'IMA vorhanden' || echo 'keine IMA-Schnittstelle im Kernel (nicht ausgeführt)'"
echo "Inhalt von Datei" > wichtig.txt; sha256sum wichtig.txt > summen.sha256
run "sha256sum -c summen.sha256"
echo "verändert" >> wichtig.txt
run "sha256sum -c summen.sha256 2>&1 | head -2"
step "3. Host-Einbruchserkennung mit AIDE (eigene Konfiguration und Datenbank)"
mkdir -p ueberwacht db; echo a > ueberwacht/a.txt; echo b > ueberwacht/b.txt
cat > aide.conf <<CONF
database_in=file:$W/db/aide.db
database_out=file:$W/db/aide.db.neu
database_new=file:$W/db/aide.db.neu
report_url=stdout
Regel = p+u+g+s+sha256
$W/ueberwacht Regel
CONF
run "aide -c aide.conf --init 2>&1 | grep -E 'AIDE successfully|Number of entries' | sed 's/^ *//'"
mv db/aide.db.neu db/aide.db
run "aide -c aide.conf --check 2>&1 | grep -E 'found NO differences|Number of entries' | sed 's/^ *//'"
echo c > ueberwacht/c.txt; echo geaendert > ueberwacht/a.txt; rm ueberwacht/b.txt
run "aide -c aide.conf --check 2>&1 | grep -E '^(Added|Removed|Changed) (entries|files)|Total number|^(f|d)[-+. ]' | sed 's/^ *//' | head -8"
step "4. Audit-Rahmenwerk: Werkzeuge und Auswertung einer Beispieldatei"
run "auditctl -s 2>&1 | head -1 | cut -c1-80"
cat > audit.log <<'LOG'
type=SYSCALL msg=audit(1764000000.100:101): arch=c000003e syscall=257 success=yes exit=3 a0=0 a1=0 a2=0 a3=0 items=1 ppid=1 pid=2 auid=1000 uid=1000 gid=1000 euid=1000 suid=1000 fsuid=1000 egid=1000 sgid=1000 fsgid=1000 tty=pts0 ses=1 comm="cat" exe="/usr/bin/cat" key="passwd-lesen"
type=PATH msg=audit(1764000000.100:101): item=0 name="/etc/shadow" nametype=NORMAL
type=SYSCALL msg=audit(1764000060.200:102): arch=c000003e syscall=257 success=no exit=-13 a0=0 a1=0 a2=0 a3=0 items=1 ppid=1 pid=3 auid=1001 uid=1001 gid=1001 euid=1001 suid=1001 fsuid=1001 egid=1001 sgid=1001 fsgid=1001 tty=pts0 ses=2 comm="vi" exe="/usr/bin/vim.basic" key="passwd-lesen"
type=PATH msg=audit(1764000060.200:102): item=0 name="/etc/shadow" nametype=NORMAL
type=USER_LOGIN msg=audit(1764000120.300:103): pid=900 uid=0 auid=4294967295 ses=4294967295 msg='op=login acct="ana" exe="/usr/sbin/sshd" hostname=? addr=192.0.2.9 terminal=ssh res=failed'
LOG
cat > audit.rules <<'RULES'
-w /etc/shadow -p wa -k shadow-aenderung
-w /etc/sudoers -p wa -k sudoers
-a always,exit -F arch=b64 -S openat -F dir=/etc -F success=0 -k zugriff-verweigert
RULES
run "ausearch -if audit.log -k passwd-lesen -i 2>&1 | grep -c '^type=SYSCALL' | sed 's/^/Systemaufrufe mit Schlüssel passwd-lesen: /'"
run "ausearch -if audit.log -m USER_LOGIN -i 2>&1 | grep -oE 'res=[a-z]+'"
run "aureport -if audit.log --summary -i 2>&1 | grep -E 'Number of (events|failed syscalls|failed logins)' | sed 's/^ *//'"
run "grep -c '^-' audit.rules | sed 's/^/Regeln in audit.rules: /'; command -v augenrules auditd | sed 's|.*/||' | tr '\n' ' '; echo"
step "5. Ressourcenkontrolle: ulimit, prlimit und cgroups"
run "(ulimit -n 64; ulimit -n)"
run "prlimit --nofile --pid \$\$ | tail -1 | awk '{print \$1, \"weich/hart gesetzt\"}'"
run "cat /proc/self/cgroup | head -1 | cut -c1-40; ls /sys/fs/cgroup | head -3 | tr '\n' ' '; echo"
echo "# Grenzen für Gruppen (memory.max, cpu.max) setzt man im Betrieb mit systemd (MemoryMax=, CPUQuota=) oder in cgroup v2; im Container nicht ausgeführt"
run "command -v systemd-run >/dev/null && echo 'systemd-run vorhanden; ohne laufendes systemd nicht ausgeführt'"
step "6. Discretionary Access Control: Rechte, ACLs, Attribute, Capabilities"
mkdir dac; echo x > dac/fest.txt; cp /usr/bin/ping dac/ping-kopie
run "chmod 640 dac/fest.txt; ls -l dac/fest.txt | cut -c1-10; umask"
run "setfacl -m u:nobody:r dac/fest.txt; getfacl -p dac/fest.txt 2>/dev/null | grep -E '^(user:nobody|mask)'"
run "chattr +i dac/fest.txt; lsattr dac/fest.txt | cut -c1-8; echo y >> dac/fest.txt"
chattr -i dac/fest.txt
run "setcap cap_net_raw+ep dac/ping-kopie; getcap dac/ping-kopie | sed 's|dac/||'"
run "setcap -r dac/ping-kopie; getcap dac/ping-kopie | wc -l | sed 's/^/Dateien mit Capabilities nach dem Entfernen: /'"
step "7. Mandatory Access Control: AppArmor und SELinux prüfen"
cat > profil <<'PROFIL'
#include <tunables/global>
/usr/bin/beispiel {
  #include <abstractions/base>
  /etc/hostname r,
  /tmp/lpic3/** rw,
}
PROFIL
run "apparmor_parser -Q -p profil >/dev/null 2>&1; echo Syntaxprüfung Rückgabewert \$?"
run "aa-status 2>&1 | head -1 | cut -c1-70"
run "getenforce 2>&1 | head -1; sestatus 2>&1 | head -1 | cut -c1-60"
run "ls /sys/kernel/security/apparmor 2>&1 | head -1 | cut -c1-60"
step "8. Fehlersuche: Konfigurationsfehler und Rechteprobleme"
printf 'Regel = p+u+g+nichtda\n/tmp/lpic3/ueberwacht Regel\n' > aide-falsch.conf
run "aide -c aide-falsch.conf --check 2>&1 | head -2 | cut -c1-110 | sed 's|/tmp/lpic3/||'"
printf '/usr/bin/x {\n  /etc/hostname r\n  /tmp/x w,\n}\n' > profil-falsch
run "apparmor_parser -Q -p profil-falsch >/dev/null 2>&1; echo Rückgabewert \$?; apparmor_parser -Q -p profil-falsch 2>&1 | grep -iE 'syntax|error|parse' | head -1 | cut -c1-90"
run "sysctl -w nicht.vorhanden=1 2>&1 | head -1"
