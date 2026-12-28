#!/bin/bash
# Runs a command inside a private, invisible GNOME session: ./run.sh python3 titlebar.py PROGRAM
# Click once before the first drag: a fresh session ignores drags until then, in GTK apps too.
export XDG_RUNTIME_DIR=${T:=$(mktemp -d)}/run HOME=$T/home
mkdir -p $XDG_RUNTIME_DIR $HOME; chmod 700 $XDG_RUNTIME_DIR
# Without settings, the program shows its welcome page. FIRST=1 is for looking at that.
[ -n "${FIRST:-}" ] || for d in boxxy-mini boxxy-mini-dev; do mkdir -p $HOME/.config/$d; echo "{}" >$HOME/.config/$d/settings.json; done
unset WAYLAND_DISPLAY DISPLAY XDG_CONFIG_HOME XDG_DATA_HOME XDG_STATE_HOME
# Made-up users must not count, also those of a real build. Nobody listens there.
export BOXXY_MINI_TELEMETRY=${BOXXY_MINI_TELEMETRY:-http://127.0.0.1:9}
export XDG_CACHE_HOME=$HOME/.cache GSETTINGS_BACKEND=memory XDG_CURRENT_DESKTOP=GNOME
exec dbus-run-session -- bash -c '
gnome-shell --headless --unsafe-mode --virtual-monitor ${MON:-1280x800} --wayland-display test-0 --no-x11 >$HOME/shell.log 2>&1 &
S=$!
for i in $(seq 100); do [ -S $XDG_RUNTIME_DIR/test-0 ] && gdbus call --session -d org.gnome.Mutter.RemoteDesktop -o /org/gnome/Mutter/RemoteDesktop -m org.freedesktop.DBus.Peer.Ping >/dev/null 2>&1 && break; sleep .1; done
sleep 2; export WAYLAND_DISPLAY=test-0; "$@"; kill $S' _ "$@"
