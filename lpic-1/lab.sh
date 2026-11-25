#!/usr/bin/env bash
# Gemeinsame Hilfen der Übungsreihe LPIC-1. Nur im Testlabor als root ausführen (virtuelle Maschine, nicht auf einem Produktivsystem).
# Alle Dateien liegen unter /tmp/lpic1; Loop-Geräte und Einhängepunkte werden am Ende wieder entfernt.
W=/tmp/lpic1
step() { echo; echo "## $*"; }
cmd() { echo "\$ $*"; "$@" 2>&1; return $?; }             # einzelner Befehl, Ausgabe samt Fehlermeldung
run() { echo "\$ $1"; bash -c "$1" 2>&1; return $?; }       # Zeile mit Pipe oder Umleitung als Text
lab_down() {
  for m in $(mount | awk -v w="$W" '$3 ~ w {print $3}' | sort -r); do umount "$m" 2>/dev/null; done
  for l in $(losetup -a | grep "$W" | cut -d: -f1); do losetup -d "$l" 2>/dev/null; done
  rm -rf "$W"
}
lab_up() { lab_down >/dev/null 2>&1; mkdir -p "$W/mnt"; cd "$W" || exit 1; }
img_loop() { truncate -s "$2" "$W/$1.img"; DEV=$(losetup -f --show "$W/$1.img"); }   # Gerätename danach in $DEV
trap 'lab_down >/dev/null 2>&1' EXIT
