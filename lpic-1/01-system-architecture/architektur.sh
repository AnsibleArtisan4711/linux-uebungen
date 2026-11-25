#!/usr/bin/env bash
# Modul 1: Systemarchitektur, Kernel, Geräte, Bootprozess. Nur lesende Befehle; shutdown und reboot werden NICHT ausgeführt.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. Kernel und Hardware"
cmd uname -srm
run "lscpu | grep -E '^(Architecture|Byte Order|CPU\(s\):|Model name)'"
run "grep -E '^(MemTotal|SwapTotal)' /proc/meminfo"
step "2. Kernel-Module"
run "if [ -r /proc/modules ]; then wc -l < /proc/modules; else echo '/proc/modules fehlt (Container ohne eigene Modulliste)'; fi"
run "ls /sys/module | wc -l"
cmd modinfo -F description loop
step "3. Geräte und udev"
run "ls /dev | head -10"
run "udevadm --version"
run "udevadm info --query=property --name=/dev/null | head -5"
step "4. Bootprozess: Kernel-Befehlszeile, init, Firmware"
run "cat /proc/cmdline | cut -c1-70"
run "ps -p 1 -o pid=,comm="
run "if [ -d /sys/firmware/efi ]; then echo UEFI; else echo 'kein /sys/firmware/efi (BIOS oder Container)'; fi"
step "5. Runlevel und systemd-Targets"
run "systemctl --version | head -1"
run "systemctl get-default"
run "who -r"
run "ls -l /usr/lib/systemd/system/runlevel*.target | awk '{print \$9, \$10, \$11}'"
step "6. Herunterfahren und Neustart: nur Hilfe, kein Aufruf"
run "command -v shutdown reboot halt poweroff"
run "shutdown --help 2>&1 | head -4"
