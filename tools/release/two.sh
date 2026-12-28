#!/bin/bash
# Makes two releases of the current files for trying out an update, in build/update/old and build/update/new.
# tools/headless-gnome/update.py updates from one to the other.
set -euo pipefail
cd "$(dirname "$0")/../.."
for build in old:aaaaaa1 new:bbbbbb2; do
    work=$PWD/build/update/source out=$PWD/build/update/${build%:*}
    mkdir -p "$work" "$out"
    # Unchanged files keep their time, so that the second build is quick.
    git ls-files -z --cached --others --exclude-standard | while IFS= read -rd '' file; do if [ -e "$file" ]; then printf '%s\0' "$file"; fi; done | rsync -a --from0 --files-from=- . "$work/"
    ln -sfn "$PWD/.deps" "$work/.deps"
    tools/release/stamp.sh "$work" "${build#*:}" nightly
    (cd "$work" && mkdir -p build && .deps/blood/blood build bx.mini.main --release -o build/boxxy-mini && tools/release/pack.sh build/boxxy-mini "$out/boxxy-mini-linux-x86_64.tar.gz")
done
