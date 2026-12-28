# bookmarks_ui

Bookmark sidebar, editor and variable form.

- **Layer:** `features`. May use: `base`, `logic`, `look`, `shell`.
- **State:** built.

## Rules
- The data logic stays in `bookmarks`.
- No "Generate with AI". The full Boxxy adds that.
- Never reads, saves or runs anything itself. It leaves an `Ask` for the app.
- A click always opens the form, also for a script without variables. Only "Run Script" runs it.
- Scripts have the colors and the font of the terminal, see `Look`.

## Traps
- The views use `ui.View<Event>`, not a generic message, because closures with a captured index don't work there. The app draws them in a `scope`.
- `menu_anchor`, `Editor.first` and `Form.first` build ids by hand. Change them together with the boxes around them. A test checks that what gets the keyboard is really there.
- Blood's lexer knows only some shell commands, so `commands` finds the others.

## Port from
In Boxxy's `crates/`. Read the tests there first.
- `boxxy_bookmarks/src/sidebar.rs`
- `boxxy_bookmarks/src/editor.rs`
- `boxxy_bookmarks/src/prompt_form.rs`
