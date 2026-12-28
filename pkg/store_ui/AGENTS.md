# store_ui

The store dialog with two tabs. Themes has the list with search and filters, and the selected theme with its preview. Asset Updates has the installed themes that can be updated.

- **Layer:** `features`. May use: `base`, `logic`, `look`, `shell`.
- **State:** built. `stock.blood` has what the store offers and what is being done, which the app owns and all windows show. `store_ui.blood` has what differs between windows: tab, search, filters, selection, check marks and questions. The other files draw.

## Rules
- Leaves requests for the app, which runs them in the background and hands back the results.
- A running job goes on when the dialog closes, and never starts twice.
- Themes that the user changed start without a check mark, and ask before their files are replaced.
- Finished and running updates stay in the list until the next check.
- Previews are drawn from the colors in the catalog. No pictures are downloaded.
- Text from the catalog is shown as plain text.
- The name of the program and its addresses come from the app.
- Escape belongs to an open menu, question or search first, and only then to the dialog.

## Port from
In Boxxy's `crates/`. Read the tests there first.
- `boxxy_store/src/ui/dialog.rs`
- `boxxy_store/src/ui/themes.rs`
- `boxxy_store/src/ui/theme_state.rs`
- `boxxy_store/src/ui/theme_detail.rs`
- `boxxy_store/src/ui/theme_preview.rs`
- `boxxy_store/src/ui/updates.rs`
- `boxxy_store/src/ui/update_state.rs`
- `app/src/live_store*.rs`
