#!/usr/bin/env bash
# Modul 12: Sicherheit: sudo-Regeln prüfen, SSH-Schlüssel und Serverkonfiguration, GPG, Backups, Dateien mit Sonderrechten. Alles im Sandkasten; Schlüssel sind Testschlüssel.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. sudo: Regeln prüfen, bevor sie aktiv werden"
cat > gut.sudoers <<'S'
Defaults        env_reset
Cmnd_Alias      DIENSTE = /usr/bin/systemctl restart nginx, /usr/bin/systemctl status nginx
ana             ALL=(root) DIENSTE
%admins         ALL=(ALL) ALL
S
printf 'ana ALL=(root) /usr/bin/systemctl restart nginx,\nben  ALL = NOPASSWD ALL\n' > schlecht.sudoers
run "visudo -cf gut.sudoers"
run "visudo -cf schlecht.sudoers 2>&1 | head -3"
run "stat -c '%a' /etc/sudoers /etc/sudoers.d 2>&1"
step "2. SSH: Schlüsselpaar und Fingerabdruck"
run "ssh-keygen -q -t ed25519 -N '' -C uebung@labor -f schluessel"
run "ls -l schluessel schluessel.pub | awk '{print \$1, \$NF}'"
run "ssh-keygen -lf schluessel.pub | awk '{print \$1, \$4}'"
run "cut -d' ' -f1 schluessel.pub"
step "3. SSH-Server: Konfiguration prüfen und ausgeben (kein Dienst gestartet)"
ssh-keygen -q -t ed25519 -N '' -f hostkey
cat > sshd_config <<SC
Port 2222
HostKey $W/hostkey
PermitRootLogin no
PasswordAuthentication no
PubkeyAuthentication yes
AllowUsers ana ben
SC
mkdir -p /run/sshd
run "sshd -t -f $W/sshd_config && echo 'Konfiguration in Ordnung'"
run "sshd -T -f $W/sshd_config | grep -E '^(port|permitrootlogin|passwordauthentication|pubkeyauthentication|allowusers) '"
printf 'PermitRootLogn yes\n' > $W/falsch_config
run "sshd -t -f $W/falsch_config 2>&1 | sed 's|$W/||'"
step "4. GPG: Schlüssel, Verschlüsseln, Signieren (Testschlüssel, eigenes GNUPGHOME)"
export GNUPGHOME=$W/gnupg; mkdir -m 700 $GNUPGHOME
cat > gpgbatch <<'G'
%no-protection
Key-Type: RSA
Key-Length: 2048
Name-Real: Uebung Labor
Name-Email: uebung@labor.example
Expire-Date: 1d
%commit
G
gpg --batch --quiet --gen-key gpgbatch 2>/dev/null
run "gpg --list-keys --with-colons 2>/dev/null | awk -F: '/^uid/ {print \$10}'"
echo 'Geheimer Text' > klar.txt
cmd gpg --batch --quiet --yes -r uebung@labor.example -o klar.txt.gpg -e klar.txt
run "gpg --batch --quiet -d klar.txt.gpg 2>/dev/null"
cmd gpg --batch --quiet --yes --armor --detach-sign -o klar.txt.asc klar.txt
run "gpg --batch --verify klar.txt.asc klar.txt 2>&1 | grep -E 'Good signature' | sed 's/.*Good signature from/Gültige Signatur von/'"
run "echo 'x' >> klar.txt; gpg --batch --verify klar.txt.asc klar.txt 2>&1 | grep -E 'BAD signature' | cut -c1-30"
step "5. Backups: tar, Prüfsummen, Wiederherstellung"
mkdir -p daten/unter; echo eins > daten/a.txt; echo zwei > daten/unter/b.txt
cmd tar czf sicherung.tgz daten
run "tar tzf sicherung.tgz"
run "sha256sum sicherung.tgz > sicherung.sha256; sha256sum -c sicherung.sha256"
mkdir wieder; cmd tar xzf sicherung.tgz -C wieder
run "diff -r daten wieder/daten && echo 'Wiederherstellung identisch'"
run "rsync -a --dry-run --itemize-changes daten/ wieder/daten/ | wc -l"
step "6. Dateien mit Sonderrechten und lauschende Dienste"
run "find /usr/bin /usr/sbin -xdev -perm -4000 -type f 2>/dev/null | sort | head -5"
run "ss -tln | awk 'NR>1 {n++} END {print n+0, \"lauschende TCP-Sockets\"}'"
