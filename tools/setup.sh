#!/bin/bash
# Downloads the pinned Blood and wgpu-native into .deps/ and applies patches/blood. Safe to repeat:
# it does nothing when .deps/ already matches this file and the patches.
set -euo pipefail
cd "$(dirname "$0")/.."

BLOOD=0.0.30
BLOOD_COMMIT=c28f09053cb2fdabfd3bd6ee6aa8222ad3614309
BLOOD_SHA=634709a5df3dcea0b6922ad6d48c426cfe92987f1457c4a13e678ab4915cf1ab
WGPU=29.0.1.1
WGPU_SHA=95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a
WGPU_LICENSE_SHA=c7fea58d1cfe49634cd92e54fc10a9d871f4b275321a4cd8c09e449122caaeb4

stamp=$(cat tools/setup.sh patches/blood/*.patch | sha256sum)
[ "$(cat .deps/stamp 2>/dev/null)" = "$stamp" ] && exit 0
[ "$(uname -sm)" = "Linux x86_64" ] || { echo "setup: only Linux on x86_64 is supported" >&2; exit 1; }
for tool in clang curl git tar unzip; do
    command -v $tool >/dev/null || { echo "setup: please install $tool" >&2; exit 1; }
done

mkdir -p .deps/download
rm -f .deps/stamp

fetch() { # URL FILE SHA256
    local file=.deps/download/$2
    if ! echo "$3  $file" | sha256sum --check --status 2>/dev/null; then
        echo "setup: downloading $2"
        curl -fL --retry 3 --progress-bar -o "$file" "$1"
        echo "$3  $file" | sha256sum --check --quiet
    fi
}

fetch https://github.com/anomalyco/blood/releases/download/v$BLOOD/blood-$BLOOD-linux-x86_64.tar.gz blood-$BLOOD.tar.gz $BLOOD_SHA
fetch https://github.com/gfx-rs/wgpu-native/releases/download/v$WGPU/wgpu-linux-x86_64-release.zip wgpu-$WGPU.zip $WGPU_SHA
fetch https://raw.githubusercontent.com/gfx-rs/wgpu-native/v$WGPU/LICENSE.MIT wgpu-$WGPU.license $WGPU_LICENSE_SHA
rm -rf .deps/blood .deps/wgpu
mkdir .deps/blood
tar -xzf .deps/download/blood-$BLOOD.tar.gz -C .deps/blood
unzip -q .deps/download/wgpu-$WGPU.zip -d .deps/wgpu

# Blood takes its packages from this clone instead of GitHub (BLOOD_PKG_OFFICIAL_REPO in ./dev).
# Fixed names and dates give everyone the same commit, which package.lock pins.
if ! git -C .deps/blood-src cat-file -e $BLOOD_COMMIT 2>/dev/null; then
    echo "setup: cloning Blood's packages"
    rm -rf .deps/blood-src
    git -c advice.detachedHead=false clone -q --depth 1 --branch v$BLOOD https://github.com/anomalyco/blood.git .deps/blood-src
fi
(
    patches=$PWD/patches/blood wgpu=$PWD/.deps/wgpu
    cd .deps/blood-src
    export GIT_COMMITTER_NAME="Boxxy Mini" GIT_COMMITTER_EMAIL=boxxy@localhost GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
    git am --abort 2>/dev/null || true
    git checkout -qf --detach $BLOOD_COMMIT
    git clean -qfdx
    git am -q --whitespace=nowarn --committer-date-is-author-date "$patches"/*.patch
    # A fetched package may only include headers of its own or of the system.
    mkdir -p pkg/ui/linux/third_party/webgpu
    cp "$wgpu"/include/webgpu/*.h pkg/ui/linux/third_party/webgpu/
    git add -f pkg/ui/linux/third_party/webgpu
    GIT_AUTHOR_DATE="2026-01-01T00:00:00Z" GIT_COMMITTER_DATE="2026-01-01T00:00:00Z" \
        git commit -q --author="Boxxy Mini <boxxy@localhost>" -m "ui.linux: headers of wgpu-native $WGPU"
    git tag -f v$BLOOD >/dev/null
)

# Blood's own copy of the clone. It can't fetch into it from a clone of another version.
rm -rf "${XDG_CACHE_HOME:-$HOME/.cache}/boxxy-mini-dev/packages/git"

# Alone in its folder, or the linker takes the shared one, which users don't have.
mkdir .deps/wgpu/static
ln .deps/wgpu/lib/libwgpu_native.a .deps/wgpu/static/
cp .deps/download/wgpu-$WGPU.license .deps/wgpu/LICENSE
cat > .deps/cc <<'END'
#!/bin/sh
# Blood asks for the version this way, and switches its caches off when that fails.
[ "$1" = -v ] && exec clang "$@"
exec clang -Wno-unused-command-line-argument -L"${0%/*}/wgpu/static" -Wl,--gc-sections "$@"
END
chmod +x .deps/cc
# A new computer has none of the packages in package.lock. After a changed patch, the lock is behind.
BLOOD_PKG_OFFICIAL_REPO=$PWD/.deps/blood-src BLOOD_PKG_CACHE=${XDG_CACHE_HOME:-$HOME/.cache}/boxxy-mini-dev/packages .deps/blood/blood pkg fetch >/dev/null ||
    echo "setup: if you changed patches/blood, run: ./dev blood pkg update" >&2
echo "$stamp" > .deps/stamp
echo "setup: ready"
