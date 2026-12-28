# palette_ui

The command palette.

- **Layer:** `features`. May use: `base`, `logic`, `look`, `shell`.
- **State:** built.

## Rules
- The app names the commands that don't work yet, and they are left out.
- Same ranking as Boxxy for the same search.
- Shows the shortcuts that are really set.
- Sends a message for the chosen command and runs nothing itself.

## Port from
In Boxxy's `crates/`. Read the tests there first.
- `command_palette/src/`
