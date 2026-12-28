#!/bin/bash
# Writes into the source in FOLDER which build it is: stamp.sh FOLDER COMMIT CHANNEL
# Only the channel `nightly` updates itself. Packages for a system use `system-package`.
set -euo pipefail
file=$1/apps/mini/build.blood
[[ $2 =~ ^[0-9a-z-]+$ && $3 =~ ^[a-z-]+$ ]] || { echo "stamp: '$2' is no commit, or '$3' no channel" >&2; exit 1; }
sed -i "s/^priv const COMMIT: str = .*/priv const COMMIT: str = \"$2\"/; s/^priv const CHANNEL: str = .*/priv const CHANNEL: str = \"$3\"/" "$file"
grep -q "COMMIT.*\"$2\"" "$file" && grep -q "CHANNEL.*\"$3\"" "$file" || { echo "stamp: could not fill in $file" >&2; exit 1; }
