# welcome_ui

The page of the first start: a picture of each style, and an offer to copy the settings of another program.

- **Layer:** `features`. May use: `base`, `logic`, `look`, `shell`.
- **State:** built. Boxxy's first page, a video, is missing, because Blood has no video player.

## Rules
- Changes nothing itself. It leaves an `Ask`, and the app tells how copying went with `copied`.
- The names of both programs come from the app.
- However it is closed, `Ask.Done` comes, so that the page never shows again.

## Port from
In Boxxy's `crates/`. Read the tests there first.
- `window/src/welcome_style.rs`
