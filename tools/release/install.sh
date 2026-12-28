#!/usr/bin/env sh
# Installs Boxxy Mini for the current user, or brings it up to date:
#   curl -fsSL https://raw.githubusercontent.com/boxxy-dev/boxxy-mini/main/tools/release/install.sh | sh
# The program goes to ~/.local/boxxy-mini. With --uninstall it goes away again, and your settings stay.
# With --back, the version before the last update comes back.
set -eu

URL="${BOXXY_MINI_RELEASE_URL:-https://github.com/boxxy-dev/boxxy-mini/releases/download/nightly}"
ID=dev.boxxy.BoxxyMini
NAME=boxxy-mini-linux-x86_64
DEST="$HOME/.local/boxxy-mini"
LINK="$HOME/.local/bin/boxxy-mini"
case "${XDG_DATA_HOME:-}" in /*) DATA=$XDG_DATA_HOME ;; *) DATA="$HOME/.local/share" ;; esac

fail() {
    echo "$*" >&2
    exit 1
}

download() {
    if command -v curl >/dev/null 2>&1; then curl -fsSL "$1" -o "$2"
    elif command -v wget >/dev/null 2>&1; then wget -qO "$2" "$1"
    else fail "Please install curl or wget first."; fi
}

# Our files outside of $DEST, by their name in its share folder.
extras() {
    echo "applications/$ID.desktop"
    echo "icons/hicolor/256x256/apps/$ID.png"
    echo "bash-completion/completions/boxxy-mini"
    echo "fish/vendor_completions.d/boxxy-mini.fish"
}

refresh() {
    if command -v update-desktop-database >/dev/null 2>&1; then update-desktop-database -q "$DATA/applications" || true; fi
    # Desktops trust an old icon-theme.cache, and miss our icon, until its folder is newer.
    if [ -d "$DATA/icons/hicolor" ]; then touch "$DATA/icons/hicolor" || true; fi
}

uninstall() {
    for file in $(extras); do rm -f "$DATA/$file"; done
    if [ -L "$LINK" ]; then rm -f "$LINK"; fi
    rm -f "$DATA/nautilus-python/extensions/open_with_boxxy_mini.py"
    rm -rf "$DEST"
    refresh
    echo "Boxxy Mini is gone. Your settings are still in ${XDG_CONFIG_HOME:-$HOME/.config}/boxxy-mini."
}

# Makes a link, also in place of a file or another link. Something is there at every moment.
link() { # TARGET LINK
    mkdir -p "$(dirname "$2")"
    rm -f "$2.new"
    ln -s "$1" "$2.new"
    mv -fT "$2.new" "$2"
}

# The version that a link in $DEST names, such as versions/abc1234-1700000000.
version_of() { readlink "$DEST/$1" 2>/dev/null || true; }

# Swaps the current version with the one before.
back() {
    old=$(version_of previous) now=$(version_of current)
    if [ -z "$old" ] || [ "$old" = "$now" ] || [ ! -x "$DEST/$old/bin/boxxy-mini" ]; then fail "There is no version to go back to."; fi
    link "$old" "$DEST/current"
    link "$now" "$DEST/previous"
    echo "Back to $("$DEST/bin/boxxy-mini" +version)"
}

main() {
    if [ "${1:-}" = "--uninstall" ]; then
        uninstall
        return
    fi
    if [ "${1:-}" = "--back" ]; then
        back
        return
    fi
    [ "$(uname -s)" = Linux ] || fail "Boxxy Mini only runs on Linux."
    [ "$(uname -m)" = x86_64 ] || fail "There is no build of Boxxy Mini for $(uname -m) yet."
    if [ -e "$LINK" ] && [ ! -L "$LINK" ]; then fail "$LINK is another program. Please move it away first."; fi

    temp=$(mktemp -d "${TMPDIR:-/tmp}/boxxy-mini-XXXXXX")
    trap 'rm -rf "$temp"' EXIT
    echo "Downloading Boxxy Mini..."
    for file in "$NAME.tar.gz" "$NAME.tar.gz.sha256"; do download "$URL/$file" "$temp/$file" || fail "The download failed. Nothing was changed."; done
    (cd "$temp" && sha256sum -c "$NAME.tar.gz.sha256" >/dev/null 2>&1) || fail "The download is damaged. Nothing was changed."
    tar -xzf "$temp/$NAME.tar.gz" -C "$temp"
    new="$temp/$NAME"
    # Nothing is replaced by a version that doesn't run here.
    if ! why=$("$new/bin/boxxy-mini" +version 2>&1); then
        echo "$why" >&2
        fail "Boxxy Mini doesn't run on this system. Nothing was changed."
    fi

    # The same folders as in pkg/updater/install.blood. Each version has its own, and one link says which
    # one starts, so that an update is there as a whole or not at all.
    now=$(version_of current)
    commit=$(echo "$why" | sed -n 's/.*+\([0-9a-f]\{7,40\}\).*/\1/p')
    version="versions/${commit:-build}-$(date +%s)-$$"
    mkdir -p "$DEST/versions"
    # Desktops look for programs in the PATH of the session, which often lacks ~/.local/bin.
    sed -i -e "s|^Exec=boxxy-mini|Exec=\"$DEST/bin/boxxy-mini\"|" "$new/share/applications/$ID.desktop"
    rm -rf "$DEST/versions/new"
    cp -R "$new" "$DEST/versions/new"
    mv -T "$DEST/versions/new" "$DEST/$version"
    if [ -n "$now" ]; then link "$now" "$DEST/previous"; fi
    link "$version" "$DEST/current"
    # Builds from before the updater put files here.
    for old in share lib; do if [ ! -L "$DEST/$old" ]; then rm -rf "${DEST:?}/$old"; fi; done
    link ../current/bin/boxxy-mini "$DEST/bin/boxxy-mini"
    link current/share "$DEST/share"
    for old in "$DEST"/versions/*; do
        case "versions/${old##*/}" in "$version" | "$now") ;; *) rm -rf "$old" ;; esac
    done
    # Links, so that an update changes them too.
    for file in $(extras); do link "$DEST/share/$file" "$DATA/$file"; done
    link "$DEST/bin/boxxy-mini" "$LINK"
    refresh

    echo "Installed $why"
    echo "Open it from your apps, or run: boxxy-mini"
    echo "If it is open already, close all of its windows to get this version."
    case ":$PATH:" in
        *":$HOME/.local/bin:"*) ;;
        *) echo "Note: $HOME/.local/bin is not in your PATH, so shells don't find boxxy-mini yet." ;;
    esac
}

# In the last line, so that half a download does nothing.
main "$@"
