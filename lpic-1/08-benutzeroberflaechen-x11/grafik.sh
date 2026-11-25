#!/usr/bin/env bash
# Modul 8: X11 mit einem virtuellen Bildschirm (Xvfb). Es gibt keinen Desktop und keinen Display-Manager im Container.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. X-Server starten (virtuell, ohne Bildschirm)"
Xvfb :77 -screen 0 800x600x24 -nolisten tcp >xvfb.log 2>&1 &
XP=$!; export XP; sleep 1.5
run 'ps -p $XP -o comm='
step "2. Verbindung und Anzeige abfragen"
export DISPLAY=:77
run "echo DISPLAY=\$DISPLAY"
run "xdpyinfo | grep -E '^(name of display|number of screens)|dimensions:|depth of root'"
run "xdpyinfo | grep -E '^vendor string|^version number'"
step "3. Zugriffsrechte: xauth und Zugriffsliste"
export XAUTHORITY=$W/Xauthority
run "touch \$XAUTHORITY; xauth add :77 . \$(head -c16 /dev/urandom | od -An -tx1 | tr -d ' \n'); xauth list | awk '{print \$2}'"
run "ls -l \$XAUTHORITY | awk '{print \$1}'"
step "4. Desktop-Umgebung, Display-Manager und Sitzungstypen im System"
run "ls /usr/share/xsessions /usr/share/wayland-sessions 2>&1 | head -3"
run "command -v gdm3 lightdm sddm startx xinit 2>&1 || echo 'kein Display-Manager und kein startx installiert (Container ohne Desktop)'"
run "echo XDG_SESSION_TYPE=[\${XDG_SESSION_TYPE:-}]"
step "5. Aufräumen"
kill $XP; wait $XP 2>/dev/null; run "pgrep -c Xvfb || true"
