#!/usr/bin/env bash
# Modul 4: Befehlszeile: Umgebung, Dateien, Filter, Pipes, Umleitung. Alles im Sandkasten /tmp/lpic1.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. Shell und Umgebung"
run "type cd ls | cut -c1-40"
run "echo \$SHELL; echo \$0"
run "FOO=lokal; export BAR=exportiert; bash -c 'echo FOO=[\$FOO] BAR=[\$BAR]'"
run "PATH=/usr/local/bin:/usr/bin:/bin; echo \$PATH | tr ':' '\n'; command -v ls"
step "2. Dateien anlegen, kopieren, verschieben, löschen"
mkdir -p projekt/{alt,neu}; printf 'b;2\na;1\nc;3\na;1\n' > projekt/daten.csv
cmd cp projekt/daten.csv projekt/neu/kopie.csv
cmd mv projekt/daten.csv projekt/alt/
cmd ls -R projekt
cmd rm -r projekt/alt
step "3. Text anzeigen und filtern"
run "cat projekt/neu/kopie.csv | head -2"
run "tail -n 2 projekt/neu/kopie.csv"
run "cut -d';' -f1 projekt/neu/kopie.csv | sort | uniq -c"
run "sort -t';' -k2 -n -r projekt/neu/kopie.csv | head -2"
run "tr 'a-c' 'A-C' < projekt/neu/kopie.csv | head -2; wc -l projekt/neu/kopie.csv"
step "4. Pipes und Umleitung"
run "ls /nicht/vorhanden > aus.txt 2> fehler.txt; echo \"aus:\$(wc -c < aus.txt) fehler:\$(wc -c < fehler.txt)\""
run "ls /nicht/vorhanden &> alles.txt; wc -l < alles.txt"
run "echo eins | tee t1.txt | tr a-z A-Z"
run "printf 'x\ny\n' >> t1.txt; cat t1.txt"
run "find projekt -name '*.csv' | xargs wc -l"
step "5. Fehlersuche an der Befehlszeile"
run "cat nichtda.txt; echo \"Rückgabewert \$?\""
run "FALSCH=1 bash -c 'echo \$FALSCH'; echo \${FALSCH:-leer}"
