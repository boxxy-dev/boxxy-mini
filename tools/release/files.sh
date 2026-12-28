#!/bin/bash
# Puts a built program into PREFIX, with everything that belongs to it: files.sh PROGRAM PREFIX
set -euo pipefail
cd "$(dirname "$0")/../.."
program=$(realpath "$1") top=$(realpath -m "$2")
id=dev.boxxy.BoxxyMini share=$top/share
install -Dm755 "$program" "$top/bin/boxxy-mini"
strip "$top/bin/boxxy-mini"
install -Dm644 tools/release/boxxy-mini.desktop "$share/applications/$id.desktop"
install -d "$share/icons/hicolor/256x256/apps" "$share"/{bash-completion/completions,zsh/site-functions,fish/vendor_completions.d,licenses/boxxy-mini}
sed -n 's/^priv const LOGO: str = "\(.*\)"$/\1/p' apps/mini/generated/logo.blood | base64 -d >"$share/icons/hicolor/256x256/apps/$id.png"
"$program" +completions bash >"$share/bash-completion/completions/boxxy-mini"
"$program" +completions zsh >"$share/zsh/site-functions/_boxxy-mini"
"$program" +completions fish >"$share/fish/vendor_completions.d/boxxy-mini.fish"
for license in LICENSE:boxxy-mini .deps/blood-src/LICENSE:blood .deps/blood-src/THIRD-PARTY-NOTICES.md:blood-third-party .deps/wgpu/LICENSE:wgpu-native; do
    [ ! -e "${license%:*}" ] || install -m644 "${license%:*}" "$share/licenses/boxxy-mini/${license#*:}.txt"
done
