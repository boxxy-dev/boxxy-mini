# updater

Finds, downloads, checks and installs new versions of the app.

- **Layer:** `base`. May use: Blood packages, `fetch`. Another `base` package only if this file names it.
- **State:** `check.blood` asks for the newest release, `install.blood` downloads it and switches to it, `job.blood` does both in a second process of the program.

## Rules
- Follows one tag, `nightly`, as Boxxy does. A release is another one if both its commit and its date differ from the installed one. There are no version numbers yet.
- The app passes in the release address and the install folder.
- Nothing is downloaded or installed without a click.
- Refuse a release without a SHA-256, or with a wrong one.
- Install everything or nothing, and keep the previous version.
- Reaches the network only through `fetch`, which also checks and unpacks.
- No UI. The dialog belongs to `shell`.
- The archive's name and the folders at the top of `install.blood` are fixed after the first public release. `tools/release/install.sh` makes the same folders, so change both together.
- `current` always links to a whole version. A new one gets its place in `versions` only after it has started once.
- Never sends the user's GitHub token, unlike Boxxy, because it says who asks.
- At most one check per minute, also across restarts and for failed ones (`last-check.json`).

## Port from
In Boxxy's `crates/`. Read the tests there first.
- `window/src/self_updater.rs`
- `app/src/live_self_update.rs`
