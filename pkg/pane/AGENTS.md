# pane

One terminal pane, built over Blood's `ui.terminal`: colors, fonts, padding, scroll bar, links, clipboard, search and image previews.

- **Layer:** `shell`. May use: `base`, `logic`, `look`.
- **State:** built. Still missing, because Blood has none on Wayland: input methods and dropped files. Middle click pastes the clipboard, not the selected text of other programs.

## Rules
- What programs do in Boxxy must work here too: `vim`, `btop`, `yazi`, `tmux`, `fzf`, `ssh`.
- Missing terminal features go in here or in a patch for Blood, not in a copy of `vt`.
- Offers pane events and requests, such as "command finished" and "type this text".
- Knows nothing about other panes or tabs.

## How it works
- `Pane.update` only changes state. What needs the shell, the window or files waits for `read`, `work` and `write`, which the app calls in this order after each turn of its loop.
- `read` only takes output in. `work` builds the picture (`state.snap`) from it, and only when the window can draw, because that takes longer than reading. Until then `state.snap` is older than `state.term`. Blood's `handle_input` brings it up to date by itself.
- The app owns the shell, because Blood's window loop can't hold a value that must be ended.
- `next_wake` says when the pane needs a turn without input. None at rest.
- What the app should know or do comes in `notices`. Links to open and the right-click menu are reported there too.

- The search goes through the history line by line, a wrapped line as one. Only what is on the screen lights up. The current match is the selected text.

- Vi mode: `vi.blood` implements `bx.vi.Grid` on the wrapper `History`, because Blood allows no foreign trait on a foreign type.

- `Wallpaper` is the background image. It belongs to the window, which draws it once behind all panes.

## Traps
- `vt` unpacks a whole page of the history for each row it reads. Call `decompress_all_scrollback` once before reading many.
- `vt`'s `grapheme_at` is empty for simple letters. Use `letter_at`.
- Erased cells keep their background in the cell, not in its style. Use `paint_at`.
- On Linux Blood calls Ctrl `cmd` and Super `ctrl`. Convert with `mods_of`.
- `invert_scroll` is off by default, unlike in Boxxy.

## Port from
In Boxxy's `crates/`. Read the tests there first.
- `boxxy_vte/src/view/`
- `terminal/src/pane/`
- `terminal/src/preview.rs`
- `terminal/src/search_bar.rs`
