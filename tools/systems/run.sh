#!/bin/bash
# Runs a command as root inside a small Linux system of its own, without any rights on this one:
#   ./run.sh ubuntu:24.04 cat /etc/os-release
# The system is downloaded from Docker Hub into .deps/systems/ the first time, and stays as you leave it.
# BIND="FROM:TO ..." shows more folders in it, PACKAGES="a b" installs packages first, GPU=1 lends it the graphics card,
# and RESET=1 starts over.
set -euo pipefail
cd "$(dirname "$0")/../.."
[ $# -ge 2 ] || { sed -n '2,6s/^# \?//p' "$0" >&2; exit 2; }
image=$1; shift
repo=${image%%:*} tag=${image#*:}
[[ $repo == */* ]] || repo=library/$repo
root=$PWD/.deps/systems/${image//[:\/]/-}

# Everything below happens in a user namespace, where the user is root and has more users to hand out.
inside() { unshare --user --map-root-user --map-auto --mount --pid --fork --kill-child -- "$@"; }

[ -z "${RESET:-}" ] || [ ! -e "$root" ] || inside rm -rf "$root"
if [ ! -e "$root/.complete" ]; then
    [ ! -e "$root" ] || inside rm -rf "$root"
    echo "systems: downloading $image" >&2
    mkdir -p "$root.layers"
    token=$(curl -fsS "https://auth.docker.io/token?service=registry.docker.io&scope=repository:$repo:pull" | sed 's/.*"token": *"\([^"]*\)".*/\1/')
    get() { # KIND/NAME FILE
        curl -fsSL --retry 3 -H "Authorization: Bearer $token" -H "Accept: application/vnd.oci.image.index.v1+json, application/vnd.docker.distribution.manifest.list.v2+json, application/vnd.oci.image.manifest.v1+json, application/vnd.docker.distribution.manifest.v2+json" -o "$2" "https://registry-1.docker.io/v2/$repo/$1"
    }
    get "manifests/$tag" "$root.layers/index"
    manifest=$(python3 -c 'import json,sys; print(next((m["digest"] for m in json.load(open(sys.argv[1])).get("manifests",[]) if m["platform"]["architecture"]=="amd64"),sys.argv[2]))' "$root.layers/index" "$tag")
    get "manifests/$manifest" "$root.layers/manifest"
    mkdir -p "$root"
    for digest in $(python3 -c 'import json,sys; print(*[l["digest"] for l in json.load(open(sys.argv[1]))["layers"]])' "$root.layers/manifest"); do
        get "blobs/$digest" "$root.layers/layer"
        echo "${digest#sha256:}  $root.layers/layer" | sha256sum --check --quiet
        inside tar -xf "$root.layers/layer" -C "$root" --numeric-owner --exclude='dev/*'
    done
    rm -rf "$root.layers"
    inside touch "$root/.complete"
fi

inside bash -s -- "$root" "$@" 3<&0 <<'IN'
set -euo pipefail
root=$1; shift
mount --make-rprivate /
mount --bind "$root" "$root"
mount -t proc proc "$root/proc"
mount --rbind /sys "$root/sys"
mount -t tmpfs -o mode=755 tmpfs "$root/dev"
mkdir "$root"/dev/{pts,shm}
for device in null zero full random urandom tty; do touch "$root/dev/$device"; mount --bind "/dev/$device" "$root/dev/$device"; done
mount -t devpts -o newinstance,ptmxmode=0666,mode=620 devpts "$root/dev/pts"
ln -s pts/ptmx "$root/dev/ptmx"
ln -s /proc/self/fd "$root/dev/fd"
for n in 0:stdin 1:stdout 2:stderr; do ln -s "/proc/self/fd/${n%:*}" "$root/dev/${n#*:}"; done
mount -t tmpfs tmpfs "$root/tmp"
[ -z "${GPU:-}" ] || { mkdir "$root/dev/dri"; mount --rbind /dev/dri "$root/dev/dri"; }
show() { [ -d "$1" ] && mkdir -p "$2" || { mkdir -p "${2%/*}"; [ -e "$2" ] || touch "$2"; }; mount --rbind "$1" "$2"; }
# For commands that go on as a user, see check.sh. Programs look its name up.
grep -q ':x:1000:' "$root/etc/passwd" || { echo 'user:x:1000:1000::/home/user:/bin/bash' >>"$root/etc/passwd"; echo 'user:x:1000:' >>"$root/etc/group"; }
rm -f "$root/etc/resolv.conf"; cp -L /etc/resolv.conf "$root/etc/resolv.conf"
for pair in ${BIND:-}; do show "${pair%%:*}" "$root${pair#*:}"; done
# Not only chroot, in which nobody could have a user namespace.
mkdir -p "$root/.old"; cd "$root"; pivot_root . .old; umount -l /.old; root=
within() { env -i HOME=/root PATH=/usr/local/bin:/usr/bin:/usr/sbin:/bin:/sbin TERM="${TERM:-dumb}" LANG=C.UTF-8 ${PASS:-} "$@"; }
install() {
    if [ -e /usr/bin/apt-get ]; then
        echo 'APT::Sandbox::User "root";' >/etc/apt/apt.conf.d/99-systems
        within apt-get update -qq && within env DEBIAN_FRONTEND=noninteractive apt-get install -yqq --no-install-recommends $PACKAGES
    elif [ -e /usr/bin/dnf ]; then within dnf install -yq --setopt=install_weak_deps=False $PACKAGES
    else within pacman -Syu --noconfirm --needed --noprogressbar --disable-sandbox $PACKAGES; fi
}
if [ -n "${PACKAGES:-}" ]; then install >/tmp/packages.log 2>&1 || { tail -30 /tmp/packages.log >&2; exit 1; }; fi
within "$@" <&3
IN
