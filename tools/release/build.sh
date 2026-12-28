#!/bin/bash
# Builds the archive for a release into dist/, in an Ubuntu 24.04 of its own, so that it also runs on systems with an
# older C library than this one: build.sh [CHANNEL]
set -euo pipefail
cd "$(dirname "$0")/../.."
channel=${1:-nightly}
name=boxxy-mini-linux-x86_64
# The C library of Ubuntu 24.04.
MAX_GLIBC=2.39
# What every desktop has. `wgpu-native` is inside the program, and loads the graphics driver itself.
ALLOWED="libc.so.6 libm.so.6 libgcc_s.so.1 ld-linux-x86-64.so.2 libwayland-client.so.0 libxkbcommon.so.0 libxcb.so.1 libxcb-randr.so.0 libharfbuzz.so.0 libfontconfig.so.1 libfreetype.so.6 libdbus-1.so.3"
fail() { echo "release: $*" >&2; exit 1; }

commit=$(git rev-parse --short=7 HEAD)
[ -z "$(git status --porcelain)" ] || { commit+=-dirty; echo "release: there are changes that are not committed. Don't publish this build" >&2; }

# A copy, because the commit goes into the source.
work=$PWD/build/release
rm -rf "$work"
mkdir -p "$work/.deps" dist
git ls-files -z --cached --others --exclude-standard | while IFS= read -rd '' file; do if [ -e "$file" ]; then printf '%s\0' "$file"; fi; done | tar --null -T - -cf - | tar -xf - -C "$work"
tools/release/stamp.sh "$work" "$commit" "$channel"

export BIND="$work:/work $PWD/.deps/blood:/work/.deps/blood $PWD/.deps/blood-src:/work/.deps/blood-src $PWD/.deps/wgpu:/work/.deps/wgpu"
PACKAGES="binutils ca-certificates clang-19 git libdbus-1-dev libfontconfig-dev libfreetype-dev libharfbuzz-dev libwayland-dev libxcb-randr0-dev libxcb1-dev libxkbcommon-dev"
export PACKAGES
cp .deps/cc "$work/.deps/cc"
tools/systems/run.sh ubuntu:24.04 bash -euc '
    cd /work
    export BLOOD_CC=/work/.deps/cc BLOOD_TOOLCHAIN=local BLOOD_PKG_OFFICIAL_REPO=/work/.deps/blood-src BLOOD_PKG_CACHE=/tmp/packages
    # The clone belongs to another user in here.
    export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=safe.directory GIT_CONFIG_VALUE_0="*"
    # Blood needs a newer one than the usual clang of this system.
    ln -sf /usr/bin/clang-19 /usr/local/bin/clang
    mkdir -p build
    .deps/blood/blood pkg fetch
    .deps/blood/blood build bx.mini.main --release -o build/boxxy-mini
    tools/release/pack.sh build/boxxy-mini build/'$name'.tar.gz'

# Checks what users get, not what went in.
tar -xzf "$work/build/$name.tar.gz" -C "$work/build"
program=$work/build/$name/bin/boxxy-mini
for lib in $(readelf -d "$program" | sed -n 's/.*(NEEDED).*\[\(.*\)\]/\1/p'); do [[ " $ALLOWED " == *" $lib "* ]] || fail "the program needs $lib, which users may not have"; done
# Blood adds this one, which belongs to the system.
! readelf -d "$program" | grep -E 'RPATH|RUNPATH' | grep -vF '[/usr/local/lib]' || fail "the program looks for libraries in a fixed folder"
glibc=$(readelf -V "$program" | grep -oE 'GLIBC_[0-9.]+' | sed 's/GLIBC_//' | sort -Vu | tail -1)
[ "$(printf '%s\n' "$glibc" $MAX_GLIBC | sort -V | tail -1)" = $MAX_GLIBC ] || fail "the program needs glibc $glibc, newer than $MAX_GLIBC"
! strings "$program" | grep -F "$HOME" || fail "the program has paths of this computer in it"
"$program" +version | tee /dev/stderr | grep -qF "$commit" || fail "the program doesn't know its commit"
(cd "$work/build" && sha256sum --check --quiet "$name.tar.gz.sha256")
cp "$work/build/$name.tar.gz" "$work/build/$name.tar.gz.sha256" tools/release/install.sh dist/
echo "release: dist/$name.tar.gz, $(($(stat -c %s "dist/$name.tar.gz") / 1000000)) MB, needs glibc $glibc"
