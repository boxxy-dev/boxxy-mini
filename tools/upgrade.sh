#!/bin/bash
# Moves our patches and pins to another version of Blood: tools/upgrade.sh VERSION. When a patch
# conflicts, resolve it in the folder that it names, and run the same command again.
set -euo pipefail
cd "$(dirname "$0")/.."
new=${1:?which version? For example 0.0.31}
new=${new#v}
home=${XDG_CACHE_HOME:-$HOME/.cache}/boxxy-mini-dev/upgrade
repo=$home/blood
state=$home/state
mkdir -p "$home"
in_blood() { git -C "$repo" -c user.name="Boxxy Mini" -c user.email=boxxy@localhost -c core.editor=true "$@"; }
pin() { sed -n "s/^$1=//p" tools/setup.sh; }

if [ "$(cat "$state" 2>/dev/null)" != "$new" ]; then
    old=$(pin BLOOD)
    [ -z "$(git status --porcelain -- patches/blood tools/setup.sh workspace.blood)" ] || { echo "upgrade: commit your changes to patches and pins first" >&2; exit 1; }
    echo "upgrade: $old to $new"
    [ -d "$repo/.git" ] || git clone -q https://github.com/anomalyco/blood.git "$repo"
    in_blood rebase --abort 2>/dev/null || true
    in_blood am --abort 2>/dev/null || true
    in_blood fetch -q --force --tags origin
    in_blood checkout -q -f --detach "v$old"
    in_blood am -q "$PWD"/patches/blood/*.patch
    # The screens of the old version, to compare with.
    if [ -n "$(ls build/scenes/*.png 2>/dev/null)" ]; then rm -rf "$home/before"; cp -r build/scenes "$home/before"; fi
    echo "$old" >"$home/old"
    echo "$new" >"$state"
    in_blood rebase -q "v$new" || true
fi
if [ -d "$repo/.git/rebase-merge" ] || [ -d "$repo/.git/rebase-apply" ]; then
    echo "upgrade: resolve these in $repo, git add them, and run: git rebase --continue. Then run this again" >&2
    in_blood diff --name-only --diff-filter=U >&2
    exit 1
fi
[ "$(in_blood merge-base HEAD "v$new")" = "$(in_blood rev-parse "v$new^{commit}")" ] || { echo "upgrade: the patches in $repo are not on v$new" >&2; exit 1; }

# One patch per commit. They keep their names, a dropped one has to be deleted by hand.
count=$(in_blood rev-list --count "v$new..HEAD")
[ "$count" = "$(ls patches/blood/*.patch | wc -l)" ] || { echo "upgrade: $count commits in $repo, but another number of patches here. Delete or add the file of that patch, so that the numbers fit" >&2; exit 1; }
rm -rf "$home/patches"
in_blood format-patch -q --zero-commit -N --no-signature -o "$home/patches" "v$new"
paste <(ls patches/blood/*.patch) <(ls "$home"/patches/*.patch) | while read -r ours theirs; do
    # Short ids, as long in every clone.
    sed -E 's/^index ([0-9a-f]{7})[0-9a-f]*\.\.([0-9a-f]{7})[0-9a-f]*/index \1..\2/' "$theirs" >"$ours"
done

archive=blood-$new.tar.gz
curl -fsSL --retry 3 -o "$home/$archive" "https://github.com/anomalyco/blood/releases/download/v$new/blood-$new-linux-x86_64.tar.gz"
commit=$(in_blood rev-parse "v$new^{commit}")
sed -i "s/^BLOOD=.*/BLOOD=$new/; s/^BLOOD_COMMIT=.*/BLOOD_COMMIT=$commit/; s/^BLOOD_SHA=.*/BLOOD_SHA=$(sha256sum "$home/$archive" | cut -d' ' -f1)/" tools/setup.sh
sed -i "s/toolchain: \".*\"/toolchain: \"$new\"/" workspace.blood

# The same files that `bloodSource` in nix/package.nix has.
if command -v nix-hash >/dev/null; then
    rm -rf "$home/nix"
    mkdir -p "$home/nix/tree"
    in_blood archive "v$new" | tar -x -C "$home/nix/tree"
    in_blood cat-file commit "$commit" >"$home/nix/commit"
    hash=$(nix-hash --type sha256 --sri "$home/nix")
    sed -i "/bloodSource = /,/hash = /s|hash = \".*\"|hash = \"$hash\"|" nix/package.nix
else
    echo "upgrade: nix-hash isn't installed, so set the hash of bloodSource in nix/package.nix by hand"
fi

./dev setup
./dev blood pkg update >/dev/null
rm -f "$state"
echo "upgrade: patches and pins are at $new. Read the notes, then go on with the steps in patches/AGENTS.md:"
# The archive has only the notes of its own version.
old=$(cat "$home/old")
rm -f "$home"/UPGRADE-*.md
for v in $(in_blood tag -l 'v[0-9]*' | sort -V | sed "1,/^v$old\$/d; /^v$new\$/q"); do
    notes=$home/UPGRADE-${v#v}.md
    curl -fsSL --retry 3 -o "$notes" "https://github.com/anomalyco/blood/releases/download/$v/UPGRADE.md" && wc -c "$notes" || echo "upgrade: $v has no notes"
done
./dev blood check || true
./dev blood rewrite --to "$new" --from "$old" || true
