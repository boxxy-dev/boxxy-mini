# keys

Shortcuts: chords, defaults, scopes, conflicts and `keybindings.toml`.

- **Layer:** `logic`. May use: `base`.
- **State:** built. The shortcut recorder is in `prefs_ui`.

## Rules
- Reads existing Boxxy files unchanged.
- The palette, Preferences and menus all take shortcuts from here.
- No UI and no window events. The app translates those first.
- Changing a `Keymap` returns a new one. The app saves it with `save` and looks for changes by others with `is_outdated`.
- Lines for actions that Mini doesn't have, such as those of the full Boxxy, are reported but stay in the file.
- An extension adds its own `Spec`s with `Action.Extra`.

## Port from
In Boxxy's `crates/`. Read the tests there first.
- `keybindings/src/trigger.rs`
- `keybindings/src/defaults.rs`
- `keybindings/src/conflicts.rs`
- `keybindings/src/store.rs`
