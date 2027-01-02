#!/bin/bash
# Draws every scene and compares it with its picture in tests/pictures/, if it has one. To accept a
# change, look at build/scenes/NAME.png and copy it there.
set -euo pipefail
cd "$(dirname "$0")/.."

one() { # SCENE
    local scene=$1 out=build/scenes/$1 allow=0.1
    build/boxxy-mini --ephemeral --scene "$scene" --snap "$out.png" || { echo "scenes: $scene failed" >&2; return 1; }
    [ -s "$out.png" ] || { echo "scenes: $scene drew nothing" >&2; return 1; }
    [ -f "tests/pictures/$scene.png" ] || return 0
    # The ends of a prompt are so small that jagged ones stay below the usual limit.
    [ "$scene" != terminal-prompt ] || allow=0.003
    build/compare "tests/pictures/$scene.png" "$out.png" --allow $allow >/dev/null 2>"$out.txt" && return 0
    build/compare "tests/pictures/$scene.png" "$out.png" --sheet "$out-sheet.png" 2>/dev/null || true
    echo "scenes: $scene changed: $(cat "$out.txt"). See $out-sheet.png" >&2
    return 1
}
if [ "${1:-}" = --one ]; then one "$2"; exit; fi

rm -rf build/scenes
mkdir -p build/scenes
[ -n "$(ls tests/pictures 2>/dev/null)" ] || echo "scenes: no pictures in tests/pictures/, so nothing was compared. Copy them from build/scenes/ of a version that looks right" >&2
# The graphics card is busy with four, more only wait for it.
jobs=4
scenes=$(build/boxxy-mini --list-scenes)
xargs -P "$jobs" -n 1 tests/scenes.sh --one <<<"$scenes" || { echo "scenes: some are not as they should be, see above" >&2; exit 1; }
