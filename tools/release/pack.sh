#!/bin/bash
# Makes the archive that users get out of a built program: pack.sh PROGRAM ARCHIVE
# Installed copies will unpack it to update themselves, so its folders have to stay as they are.
set -euo pipefail
cd "$(dirname "$0")/../.."
program=$(realpath "$1") archive=$(realpath -m "$2")
name=boxxy-mini-linux-x86_64

stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
tools/release/files.sh "$program" "$stage/$name"

mkdir -p "$(dirname "$archive")"
# The same files give the same archive.
tar --owner=0 --group=0 --numeric-owner --sort=name --mtime="@${SOURCE_DATE_EPOCH:-0}" -C "$stage" -cf - "$name" | gzip -9n >"$archive"
(cd "$(dirname "$archive")" && sha256sum "$(basename "$archive")" >"$archive.sha256")
