# splits

The split tree: dividing, resizing, focus, swapping, maximizing and moving panes, and where each pane and line is.

- **Layer:** `shell`. Uses nothing.
- **State:** built. `shell` draws it and handles the mouse, in `panes.blood` and `panes_view.blood`.

## Rules
- Pure logic with its own tests. Draws nothing.
- No operation may lose a pane.
- Knows panes only by their number.

## Port from
In Boxxy's `crates/`. Read the tests there first.
- `terminal/src/split_tree/`
