#!/bin/bash
# Installs dist/ in a clean system and uses it in real windows, in an invisible GNOME session of this computer, or in KDE's
# KWin or in Sway of that system:
#   ./windows.sh gnome|kwin|sway [IMAGE...]
# Look at build/systems/DESKTOP-IMAGE-*.png.
set -euo pipefail
cd "$(dirname "$0")/../.."
. tools/systems/packages.sh
desktop=${1:?gnome, kwin or sway}; shift
out=$PWD/build/systems
mkdir -p "$out"
declare -A EXTRA=([kwin]="kwin spectacle" [sway]="sway grim wtype")
if [ $# -eq 0 ]; then if [ "$desktop" = gnome ]; then set -- "${SYSTEMS[@]}"; else set -- fedora:latest; fi; fi
# Runs in the system, as a user.
# The last one keeps these made-up users from counting. Nobody listens there.
inside='export HOME=/tmp/home BOXXY_MINI_TELEMETRY=http://127.0.0.1:9 BOXXY_MINI_RELEASE_URL=file:///dist SHELL=/bin/bash; mkdir -p $HOME; cd; sh /dist/install.sh >/dev/null; '
user='unshare --user --map-user=1000 --map-group=1000 bash -euc'
for image in "$@"; do
    export PACKAGES BIND="$PWD/dist:/dist $out:/out" PICTURES="$out/$desktop-${image//[:\/]/-}"
    PACKAGES=$(packages_of "$image")
    echo "== $desktop $image"
    if [ "$desktop" = gnome ]; then
        MON=1300x850 timeout -k 5 300 tools/headless-gnome/run.sh python3 tools/headless-gnome/clean.py tools/systems/run.sh "$image" $user "$inside exec .local/bin/boxxy-mini" 2>&1 | grep -v 'WARNING\|^$\|dbus-daemon\|Message:'
    else
        PACKAGES+=" ${EXTRA[$desktop]}"
        # A graphics card, because KWin draws nothing without one.
        BIND+=" $PWD/tools/systems/other.sh:/other.sh" GPU=1 tools/systems/run.sh "$image" $user "export XDG_RUNTIME_DIR=/tmp/run; mkdir -p \$XDG_RUNTIME_DIR; chmod 700 \$XDG_RUNTIME_DIR; $inside
            exec dbus-run-session bash /other.sh $desktop /out/$(basename "$PICTURES")"
    fi
done
