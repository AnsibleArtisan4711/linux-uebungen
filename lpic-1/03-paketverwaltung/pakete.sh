#!/usr/bin/env bash
# Modul 3: Paketverwaltung. dpkg und apt laufen echt; RPM/YUM/DNF nur mit dem installierten rpm-Werkzeug (ohne Repository).
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. dpkg: installierte Pakete abfragen"
run "dpkg -s bash | grep -E '^(Package|Status|Priority)'"
run "dpkg -S /usr/bin/ls"
run "dpkg -S /bin/ls"
run "dpkg -L coreutils | grep -c '^/usr/bin/'"
run "dpkg -l | awk 'NR>5' | wc -l"
step "2. apt: Paketquellen und Richtlinie"
run "apt-cache policy hello | sed -n '1,4p'"
run "apt-cache show hello | grep -E '^(Package|Version|Depends)' | head -3"
step "3. Paket laden und untersuchen, ohne es zu installieren"
cmd apt-get -o APT::Sandbox::User=root download hello
run "dpkg -I hello_*.deb | grep -E '^ (Package|Version|Architecture|Depends)'"
run "dpkg -c hello_*.deb | awk '{print \$1, \$6}' | head -4"
run "mkdir x && dpkg -x hello_*.deb x && find x -type f | sort | head -3"
step "4. Abhängigkeiten und Simulation"
run "apt-cache depends hello | head -3"
run "apt-cache rdepends --installed bash | sed -n '1,3p'"
run "apt-get -s install tree 2>&1 | grep -E '^(Inst|The following NEW)' | head -3"
step "5. RPM: eigenes Demopaket bauen, abfragen, in einem Testverzeichnis installieren"
mkdir -p rpm/{SPECS,RPMS} rroot
cat > rpm/SPECS/lpic-demo.spec <<'SPEC'
Name: lpic-demo
Version: 1.0
Release: 1
Summary: Demopaket fuer die Uebung
License: MIT
BuildArch: noarch
%description
Demopaket mit einer Datei.
%install
mkdir -p %{buildroot}/usr/share/lpic-demo
echo hallo > %{buildroot}/usr/share/lpic-demo/gruss.txt
%files
/usr/share/lpic-demo/gruss.txt
SPEC
run "rpmbuild -bb --define '_topdir $W/rpm' rpm/SPECS/lpic-demo.spec 2>&1 | grep -E '^Wrote' | sed 's|$W/||'"
RPM=$(ls rpm/RPMS/noarch/*.rpm)
run "rpm -qpi $RPM | grep -E '^(Name|Version|Release|Summary)'"
run "rpm -qpl $RPM"
run "rpm --root $W/rroot --initdb; rpm --root $W/rroot -ivh --nodeps $RPM 2>&1 | tail -2"
run "rpm --root $W/rroot -qa"
run "rpm --root $W/rroot -qf /usr/share/lpic-demo/gruss.txt"
run "echo geaendert >> $W/rroot/usr/share/lpic-demo/gruss.txt; rpm --root $W/rroot -V lpic-demo"
run "rpm --root $W/rroot -e lpic-demo; rpm --root $W/rroot -qa | wc -l"
run "command -v dnf yum || echo 'dnf und yum nicht installiert (Debian-Familie), kein RPM-Repository im Labor'"
