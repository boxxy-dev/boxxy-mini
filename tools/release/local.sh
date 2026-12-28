#!/bin/bash
# Installs a build of the current files for this user, as the script for releases does. `./dev install` runs it.
set -euo pipefail
cd "$(dirname "$0")/../.."
case ${1:-} in --uninstall | --back) exec tools/release/install.sh "$@" ;; esac
commit=$(git rev-parse --short=7 HEAD)
[ -z "$(git status --porcelain)" ] || commit+=-dirty

# A copy, because the commit goes into the source.
out=$PWD/build/local work=$PWD/build/local/source
rm -rf "$work"
mkdir -p "$work/build"
git ls-files -z --cached --others --exclude-standard | while IFS= read -rd '' file; do if [ -e "$file" ]; then printf '%s\0' "$file"; fi; done | tar --null -T - -cf - | tar -xf - -C "$work"
ln -s "$PWD/.deps" "$work/.deps"
tools/release/stamp.sh "$work" "$commit" source
(cd "$work" && .deps/blood/blood build bx.mini.main --release -o build/boxxy-mini && tools/release/pack.sh build/boxxy-mini "$out/boxxy-mini-linux-x86_64.tar.gz")
BOXXY_MINI_RELEASE_URL=file://$out tools/release/install.sh "$@"
