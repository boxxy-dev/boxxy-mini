# vi

Vi mode: movement, selection and search keys, as pure logic over a grid the caller provides.

- **Layer:** `logic`. May use: `base`.
- **State:** built. `pkg/pane/vi.blood` gives it the terminal as a `Grid`, draws the cursor and shows the mode.

## Rules
- `caps: []`.
- No UI and no terminal types from `ui`.
- Boxxy's key `a` asks the AI, so it is left out here.

## Port from
In Boxxy's `crates/`. Read the tests there first.
- `boxxy_vte/src/engine/vi_mode.rs`
- `boxxy_vte/src/engine/vi_actions.rs`
- `boxxy_vte/src/terminal/vi_controller.rs`
