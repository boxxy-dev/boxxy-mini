# Runs in a clean system, for windows.sh: other.sh kwin|sway PICTURES
set -eu
desktop=$1 out=$2 mini=$HOME/.local/bin/boxxy-mini
export XDG_SESSION_TYPE=wayland WAYLAND_DISPLAY=test-0
until_there() { for _ in $(seq 100); do [ -e "$1" ] && return; sleep .1; done; echo "$1 is missing" >&2; exit 1; }
if [ "$desktop" = kwin ]; then
    export XDG_CURRENT_DESKTOP=KDE KWIN_SCREENSHOT_NO_PERMISSION_CHECKS=1 KWIN_WAYLAND_NO_PERMISSION_CHECKS=1
    kwin_wayland --virtual --width 1300 --height 850 --no-lockscreen --socket test-0 >/tmp/desktop.log 2>&1 &
    shot() { sleep 1.5; QT_QPA_PLATFORM=wayland timeout 20 spectacle --background --nonotify --fullscreen --output "$out-$1.png" 2>/dev/null; }
    keys() { :; }
else
    export XDG_CURRENT_DESKTOP=sway
    printf 'output HEADLESS-1 resolution 1300x850\nfocus_on_window_activation focus\n' >/tmp/sway.conf
    env -u WAYLAND_DISPLAY WLR_BACKENDS=headless WLR_LIBINPUT_NO_DEVICES=1 WLR_RENDERER=pixman sway --unsupported-gpu -c /tmp/sway.conf >/tmp/desktop.log 2>&1 &
    export WAYLAND_DISPLAY=wayland-1
    shot() { sleep 1.5; grim "$out-$1.png"; }
    keys() { wtype "$@"; sleep .5; }
fi
trap 'kill $(jobs -p) 2>/dev/null || true' EXIT
until_there "$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY" || { cat /tmp/desktop.log; exit 1; }
# Sway only has a keyboard while something plays one, and the first keys of a new one get lost.
[ "$desktop" = kwin ] || { wtype -s 60000 -k Shift_L & }
sleep .5
"$mini" >/tmp/mini.log 2>&1 &
app=$!
sleep 4
shot 1-first
keys -k Escape
keys 'echo typed' -k Return
"$mini" --tab --hold --title Tab -e sh -c 'grep PRETTY /etc/os-release; echo "$XDG_CURRENT_DESKTOP"; ls -la --color /etc | head -20'
shot 2-tab
"$mini" --new-window /usr
shot 3-window
"$mini" +doctor | grep Desktop -A3
kill -0 $app
kill $app
wait $app || true
cat /tmp/mini.log
