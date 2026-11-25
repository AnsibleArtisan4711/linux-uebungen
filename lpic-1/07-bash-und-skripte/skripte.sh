#!/usr/bin/env bash
# Modul 7: Bash-Umgebung, Aliase, Funktionen, Skripte, Variablen, Kontrollfluss, Robustheit. Alles im Sandkasten.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. Startdateien, Aliase und Funktionen (eigene rcfile)"
cat > rc.sh <<'RC'
alias ll='ls -l'
alias meinhome='echo Heim: $HOME'
gruss() { echo "Hallo, $1!"; }
export EDITOR=vim
RC
run "bash --rcfile rc.sh -i -c 'type ll; gruss Ana; echo EDITOR=\$EDITOR; ll -d . | cut -c1-10' 2>&1 | grep -v -E 'cannot set terminal|no job control'"
step "2. Ein Skript mit Variablen, Parametern und Kontrollfluss"
cat > demo.sh <<'DEMO'
#!/usr/bin/env bash
set -u
name=${1:-Welt}
echo "Skript: $0, Parameter: $#, erster: $name"
if [[ $name == "Welt" ]]; then echo "Standardname"; else echo "Name: $name"; fi
for i in 1 2 3; do printf '%s ' "$((i*i))"; done; echo
case $name in Ana|Ben) echo bekannt;; *) echo unbekannt;; esac
n=0; while [ $n -lt 2 ]; do n=$((n+1)); done; echo "n=$n"
heute=$(date -u +%Y)
echo "Jahr hat ${#heute} Stellen"
DEMO
chmod +x demo.sh
cmd ./demo.sh
cmd ./demo.sh Ana
step "3. Robustheit: set -e, -u, pipefail, trap"
cat > robust.sh <<'ROB'
#!/usr/bin/env bash
set -euo pipefail
tmp=$(mktemp)
trap 'rm -f "$tmp"; echo "aufgeräumt"' EXIT
echo "Datei: ${tmp##*/}" | sed 's/tmp\..*/tmp.XXXX/'
false | true; echo "mit pipefail nach 'false | true': dieser Satz wird NICHT erreicht"
ROB
run "bash robust.sh; echo Rückgabewert \$?"
run "bash -c 'set -u; echo \$nichtgesetzt' 2>&1; echo Rückgabewert \$?"
step "4. Syntax und Fehlersuche"
run "bash -n demo.sh && echo 'Syntax in Ordnung'"
printf '#!/bin/bash\nif [ $1 = x ]; then echo ja; fi\nfor f in $(ls *.txt); do rm $f; done\n' > schlecht.sh
run "shellcheck -f gcc schlecht.sh | sed 's|^schlecht.sh:||' | cut -c1-110"
run "bash -x demo.sh Ben 2>&1 | head -4"
