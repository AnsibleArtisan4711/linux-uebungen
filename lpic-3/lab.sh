#!/usr/bin/env bash
# Gemeinsame Hilfen der Übungsreihe LPIC-3. Nur im Testlabor als root ausführen (virtuelle Maschine, nicht auf einem Produktivsystem).
# Alle Dateien liegen unter /tmp/lpic3; Loop-Geräte und Einhängepunkte werden am Ende wieder entfernt.
W=/tmp/lpic3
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
# Dienst im Hintergrund starten und auf den Port warten: bgstart NAME PORT BEFEHL...
bgstart() { local n=$1 p=$2; shift 2; ("$@" >"$W/$n.log" 2>&1 &); for i in $(seq 1 30); do ss -ltn | grep -q ":$p " && return 0; sleep 0.3; done; echo "Dienst $n kam nicht hoch (siehe $W/$n.log)"; return 1; }
# Samba-Aufruf mit dem Python, zu dem die Samba-Module passen (Ubuntu 24.04: Python 3.12)
SAMBA_TOOL() { /usr/bin/python3.12 /usr/bin/samba-tool "$@"; }
export -f SAMBA_TOOL
