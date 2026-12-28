# ext

The few places where the full Boxxy plugs in: the `Extension` interface and `NoExtension`, which leaves them all empty.

- **Layer:** `look`, because extensions draw. May use: `base`, `theme`, `icons`, and `kit`.
- **State:** sidebar pages, a layer over each terminal by the number of its pane, popups and dialogs over the window, and own actions. Mini's own pages and palette use it too. `demo_ext` is `demo_tests.blood`.

## Rules
- `caps: []`.
- Known at compile time, passed as a type parameter.
- `demo_ext` uses every place and is tested on every change.
- Own commands are `Spec`s with `Action.Extra` in the keymap. The palette finds them there, so the interface has no list of commands.
- `over` and `page_keys` say what wants the keyboard. The window gives it, and takes it back.
- Add a place only when someone needs it.
- No plugins loaded at run time.
- If an extension needs a change in a terminal package, the interface is wrong.
