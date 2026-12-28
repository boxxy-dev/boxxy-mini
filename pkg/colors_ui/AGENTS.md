# colors_ui

The Colors page of the sidebar: the terminal's color palettes, with a search and live preview.

- **Layer:** `features`. May use: `base`, `logic`, `look`, `shell`.
- **State:** built.

## Rules
- Saves nothing itself. `Ask.Preview` shows a palette, `Ask.Choose` also saves it. The app does both.
- The search field keeps the keyboard. Arrow, Page, Home and End keys go through the palettes, and letting go of the key saves, so holding one writes the file only once.
- Escape clears the search and then leaves, Enter leaves.
- All rows are drawn, also those out of sight. With 889 of them, a step takes about 12 ms of CPU. Measure again before a row gets more parts.

## Port from
In Boxxy's `crates/`. Read the tests there first.
- `window/src/widgets/sidebar_colors.rs`
