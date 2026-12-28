#!/bin/bash
# Installs dist/ in clean systems as a user would, and draws a picture without a graphics card in each:
#   ./check.sh [IMAGE...]
# Look at build/systems/*.png. windows.sh tries real windows.
set -euo pipefail
cd "$(dirname "$0")/../.."
. tools/systems/packages.sh
out=$PWD/build/systems
mkdir -p "$out"
[ $# -gt 0 ] || set -- "${SYSTEMS[@]}"
for image in "$@"; do
    echo "== $image"
    PACKAGES="$(packages_of "$image")" BIND="$PWD/dist:/dist $out:/out" tools/systems/run.sh "$image" unshare --user --map-user=1000 --map-group=1000 bash -euc '
        export HOME=/tmp/home XDG_RUNTIME_DIR=/tmp/run BOXXY_MINI_RELEASE_URL=file:///dist
        mkdir -p $HOME $XDG_RUNTIME_DIR; chmod 700 $XDG_RUNTIME_DIR; cd
        # An index of icons from before, which desktops trust while it is newer than its folder.
        icons=$HOME/.local/share/icons/hicolor
        mkdir -p $icons/256x256/apps; touch $icons/icon-theme.cache; sleep 1.1
        sh /dist/install.sh
        [ $icons -nt $icons/icon-theme.cache ]
        # Again, over itself.
        sh /dist/install.sh >/dev/null
        export PATH=$HOME/.local/bin:$PATH
        ! ldd "$(command -v boxxy-mini)" | grep "not found"
        desktop-file-validate ~/.local/share/applications/dev.boxxy.BoxxyMini.desktop
        boxxy-mini --ephemeral --scene welcome-tactile-dark --snap "/out/$1.png"
        [ -s "/out/$1.png" ]
        boxxy-mini +doctor || true
        sh /dist/install.sh --uninstall
        [ -z "$(find $HOME -name "*boxxy*" -not -path "*/.config/*" -not -path "*/.cache/*")" ]' _ "${image//[:\/]/-}"
done
