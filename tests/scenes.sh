#!/bin/bash
# Draws every scene and compares it with its picture in tests/pictures/, if it has one. To accept a
# change, look at build/scenes/NAME.png and copy it there.
set -euo pipefail
cd "$(dirname "$0")/.."
rm -rf build/scenes
mkdir -p build/scenes
failed=0
[ -n "$(ls tests/pictures 2>/dev/null)" ] || echo "scenes: no pictures in tests/pictures/, so nothing was compared. Copy them from build/scenes/ of a version that looks right" >&2
for scene in $(build/boxxy-mini --list-scenes); do
    build/boxxy-mini --ephemeral --scene "$scene" --snap "build/scenes/$scene.png" || failed=1
    [ -s "build/scenes/$scene.png" ] || { echo "scenes: $scene drew nothing" >&2; failed=1; continue; }
    [ -f "tests/pictures/$scene.png" ] || continue
    # The ends of a prompt are so small that jagged ones stay below the usual limit.
    allow=0.1
    [ "$scene" != terminal-prompt ] || allow=0.003
    build/compare "tests/pictures/$scene.png" "build/scenes/$scene.png" --allow $allow >/dev/null 2>"build/scenes/$scene.txt" && continue
    build/compare "tests/pictures/$scene.png" "build/scenes/$scene.png" --sheet "build/scenes/$scene-sheet.png" 2>/dev/null || true
    echo "scenes: $scene changed: $(cat "build/scenes/$scene.txt"). See build/scenes/$scene-sheet.png" >&2
    failed=1
done
exit $failed
