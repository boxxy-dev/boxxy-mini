#!/bin/bash
# Installs a build of the current files for this user, as the script for releases does. `./dev install` runs it.
set -euo pipefail
cd "$(dirname "$0")/../.."
mkdir -p build/local
.deps/blood/blood build bx.mini.main --release -o build/boxxy-mini-release
tools/release/pack.sh build/boxxy-mini-release build/local/boxxy-mini-linux-x86_64.tar.gz
BOXXY_MINI_RELEASE_URL=file://$PWD/build/local tools/release/install.sh "$@"
