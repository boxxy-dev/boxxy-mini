# store

The theme store without UI: reads the catalog, and installs and updates themes. The app removes them itself, as it does for those without the store.

- **Layer:** `logic`. May use: `base`, `theme`.
- **State:** built. `catalog.blood` loads and keeps the catalog, `local.blood` compares it with the installed themes, `install.blood` installs and updates, `checks.blood` has the pause between checks and the dismissed updates, and `job.blood` lets a second process do the work.

## Rules
- The app passes in the address of the store, the themes folder and the cache folder.
- Themes only. Other parts of the catalog are ignored.
- Reaches the network only through `fetch`, and only when the app asks. It says when the next automatic check is due, but the app owns the timer.
- Remembers the last check and dismissed updates across restarts. Without a theme from the store, a check makes no request.
- The archive and each of its files must match their SHA-256, and `theme` must accept the theme.
- Install everything or nothing.
- Keep `custom.toml`. Say when the user changed a theme, so that the UI can ask first.
- Same `.store-receipt.json` as Boxxy, because themes can be copied from there.

## Traps
- What the second process says goes through a pipe that nobody reads until it ends, so it has to stay short. The catalog itself goes through the cache.
- A theme without a receipt that differs from the store counts as changed by the user, because nobody knows. Boxxy replaces it without asking.
- `min_boxxy_version` counts Boxxy's versions, not ours. Ignore it.

## Port from
In Boxxy's `crates/`. Read the tests there first.
- `boxxy_store/src/client.rs`
- `boxxy_store/src/schema.rs`
- `boxxy_store/src/receipt.rs`
- `boxxy_store/src/installer/themes.rs`
- `boxxy_store/src/updater.rs`
- `asset_updater/src/service.rs`
- `asset_updater/src/store.rs`

The catalog is made by `scripts/lib/themes.py` in the `boxxy-store` repository.
