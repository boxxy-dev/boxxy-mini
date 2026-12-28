# prefs_ui

Preferences: six pages, search over all of them, font chooser, theme list and shortcut recorder.

- **Layer:** `features`. May use: `base`, `logic`, `look`, `shell`.
- **State:** built. Letters of other scripts, media keys and the number pad can't be recorded, because `keybindings.toml` or Blood has no names for them. The buttons for the store are only requests to the app.

## Rules
- Every change works at once.
- An extension can add pages, in `Prefs.extra`.
- No pages or empty hints for AI features.
- Pages are data (`pages.blood`), so the search looks at what a page really shows. A new row gets its words there, not in the view.
- Changes only its own copies of the settings and the shortcuts, and leaves an `Ask`. The app owns, applies and saves them, and hands back what others changed with `set_settings`, `set_themes` and `keymap`.
- `Ask.Apply { done: false }` means that something is still dragged or typed: use it, but save later.
- The name of the program and its addresses come in `Product`.

## Traps
- The ids of the search fields and of the recorder's area are built by hand in `view.blood` and `fonts_view.blood`. A test checks them.
- The buttons of the recorder give the keyboard back to its area. Otherwise the next keys would go nowhere.
- Font slots are never freed, so `Chooser.faces` keeps them while the program runs. `Prefs.work` loads a few per turn, and nothing once all are there.
- `align: .Center` does nothing in a `scroll`. The page is centered with its padding.

## Port from
In Boxxy's `crates/`. Read the tests there first.
- `preferences/src/ui/`
