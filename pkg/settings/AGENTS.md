# settings

Reads and writes `settings.json` and `state.json`, and reports what changed.

- **Layer:** `logic`. May use: `base`.
- **State:** built. The app doesn't use it yet.

## Rules
- Same keys and defaults as Boxxy, for what Mini has. Only `invert_scroll` differs: it is off, as the user decided.
- Keep keys it doesn't know in the file.
- Write to a new file and rename it, so a crash never leaves half a file.
- Never write to Boxxy's folder.
- No file access while drawing.
- `Store.now` may change at any time, such as while a slider is dragged. Only `commit` writes, and returns the keys that changed.
- `commit` reads the file again and changes only what differs, so two windows don't undo each other's changes.
- A file with a mistake is never overwritten. `problem` and `commit` say why, without quoting it, because Boxxy's files can hold API keys.
- A new setting needs a field with its default and a line in `visit`.

## Traps
- `ai_chat_width` in the file is `sidebar_width` here, and `theme` is `palette`.
- `active_sidebar_page` can name a page that Mini doesn't have. The sidebar has to check it.

## Port from
In Boxxy's `crates/`. Read the tests there first.
- `settings/src/settings.rs`
- `settings/src/app_state.rs`
- `settings/src/store.rs`
