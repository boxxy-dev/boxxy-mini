# release

Builds what users download, and installs it.

- `build.sh`: `./dev release` runs it. Builds in an Ubuntu 24.04 of its own (`tools/systems`), because a program needs the C library of the system that built it, or a newer one. Checks the archive and puts it into `dist/`, with its checksum and `install.sh`.
- `stamp.sh`: writes the commit and the channel into `apps/mini/build.blood`.
- `files.sh`: puts a built program into a folder, with everything that belongs to it.
- `pack.sh`: makes the archive out of that.
- `package.sh`: `./dev package` runs it. For packages of a system: built with the libraries of that system, and without self-update.
- `install.sh`: the script for users. `--uninstall` removes what it installed and leaves the settings. `--back` returns to the version before the last update.
- `two.sh`: builds two releases with different commits, for `tools/headless-gnome/update.py`.
- `local.sh`: `./dev install` runs it. Builds a stamped copy of the current files on this system and installs them with `install.sh`.
- `boxxy-mini.desktop`: the entry among the apps.

## Rules
- The names of the archive and its folders are fixed once the first version is out, because installed copies will update themselves with them.
- **Packages of a system never update themselves.** They have the channel `system-package`, as in Boxxy. Installed builds with `nightly` or `source` do.
- `nix/package.nix` builds with `./dev package`. It takes versions and checksums out of `tools/setup.sh`, and brings the downloads because Nix builds have no network. After a new Blood, set the one hash in it again, as its comment tells. It replaces a few lines of `dev` and `tools/setup.sh`, and stops if they have changed.
- `.github/workflows/nightly.yml` publishes. It is started by hand, as in Boxxy. It builds, installs in clean systems, uploads to a draft, and only then replaces the old release.
- Published as the release with the tag `nightly`, as Boxxy does. Its target has to be the commit, or a date and the tag are all that the updater knows. Put the archive and its `.sha256` in it.
- `install.sh` and `pkg/updater/install.blood` make the same folders. Change them together, and never in a way that installed copies don't understand.
- Files outside of `~/.local/boxxy-mini` are links into it, so an update changes them too.
- `wgpu-native` is linked into the program. All other libraries have to be in the list in `build.sh`: only those that every desktop has.
- Don't publish a build that calls itself `dirty`.
- `install.sh` runs in any `sh`, also in that of Debian and BusyBox, and changes nothing before the new program has started once.
- A new file outside of `~/.local/boxxy-mini` goes into `extras`, or it stays behind after `--uninstall`.
- After a change, run `tools/systems/check.sh`.
