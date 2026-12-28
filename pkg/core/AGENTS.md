# core

Finds the program's folders, reads the start options (`--dev`, `--instance`, `--ephemeral`, `--sync-settings`, `--config-dir`) with their environment variables, and creates the folders.

- **Layer:** `base`. May use: Blood packages. Another `base` package only if this file names it.
- **State:** built. Logging uses Blood's `log`, which each app sets up itself.

## Rules
- The app passes in its name, app ID and folder names. This package only combines them.
- `--ephemeral` and `--dev` never touch the user's real settings.
- `prepare` returns a `Hold`. Release it last: it keeps the next `--ephemeral` start from emptying the folder.
- `prepare` takes the names of the files to copy from the app. It never reads them.
- `read`, `save` and `stamp` are for all small files with user data. `save` is atomic and private to the user.
- No settings logic. That belongs to `settings`.

## Port from
In Boxxy's `crates/`. Read the tests there first.
- `sys_utils/src/config_dir.rs`
- `sys_utils/src/env.rs`
- `sys_utils/src/dev_mode/`
