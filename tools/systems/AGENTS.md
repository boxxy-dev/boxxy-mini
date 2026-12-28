# systems

Clean Linux systems without Docker, to build releases in and to try them in. They live in `.deps/systems/`.

- `run.sh IMAGE COMMAND`: runs a command as root in a system from Docker Hub, such as `ubuntu:24.04`. It has no rights on the real one.
- `check.sh`: installs `dist/` in Ubuntu 24.04 and 26.04, Fedora and Arch, draws a picture and uninstalls it.
- `windows.sh gnome|kwin|sway`: uses it there in real windows. For GNOME, the program runs in the clean system and GNOME on this one. KWin and Sway run in the clean system themselves.
- `packages.sh`: what a desktop has that an image for servers lacks. Don't add a library here only to make a test pass: first make sure that desktops really bring it along.

Look at the pictures in `build/systems/`.

## Traps
- Needs `newuidmap` and a line for the user in `/etc/subuid`.
- Files in there belong to other users. Delete a system with `RESET=1`, or with `unshare --map-root-user --map-auto rm -rf`.
- KWin needs a real graphics card, and nothing types in it here. Keys are only tried in GNOME and Sway.
- The first key in a fresh GNOME or Sway session gets lost.
