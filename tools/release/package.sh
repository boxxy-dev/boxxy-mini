#!/bin/bash
# Builds for a package of a system and puts the files into PREFIX, such as "$pkgdir/usr". `./dev package` runs it:
#   ./dev package PREFIX [COMMIT]
# The program never updates itself, because that is up to the system. It needs the libraries of this system.
set -euo pipefail
cd "$(dirname "$0")/../.."
prefix=$(realpath -m "${1:?where to? For example: ./dev package \"\$pkgdir/usr\"}")
commit=${2:-$(git rev-parse --short=7 HEAD 2>/dev/null || echo unknown)}
mkdir -p build
cp -p apps/mini/build.blood build/build.blood.before
trap 'cp -p build/build.blood.before apps/mini/build.blood; rm build/build.blood.before' EXIT
tools/release/stamp.sh . "$commit" system-package
.deps/blood/blood build bx.mini.main --release -o build/boxxy-mini-package
tools/release/files.sh build/boxxy-mini-package "$prefix"
