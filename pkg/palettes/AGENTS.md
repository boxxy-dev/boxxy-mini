# palettes

The 889 terminal color palettes, as Blood source written by a generator in `tools/`.

- **Layer:** `base`. May use: Blood packages. Another `base` package only if this file names it.
- **State:** built. `generated/` comes from `tools/palettes`, see `tools/AGENTS.md`.

## Rules
- Change the generator, never the generated files.
- Names and colors are the same as in Boxxy.
- No user themes. They belong to `theme`.

## Port from
In Boxxy's `crates/`. Read the tests there first.
- `themes/src/palettes.rs`
- `themes/build.rs`
