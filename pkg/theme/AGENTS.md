# theme

App themes, the three styles (Tactile, Soft, Glass), text sizes and color math. It answers "which color, border and shadow", and draws nothing.

- **Layer:** `logic`. May use: `base`.
- **State:** built. Removing themes, the `README.md` for the themes folder and text zoom come with the steps that need them.

## Rules
- `caps: []`. The app reads the theme files and passes in their text.
- Give out finished values per surface, so no widget has to ask which style is on.
- Same values as the Rust version for the same theme.
- No UI types.
- Theme colors are `Rgb`. What is drawn is `Color`, in linear light, as `ui` needs it.
- Errors name `folder/FILE`, because this package doesn't know the full path.

## Port from
In Boxxy's `crates/`. Read the tests there first.
- `themes/src/app_theme/`
- `themes/src/style_tokens.rs`
- `themes/src/surface.rs`
- `themes/src/type_scale.rs`
- `themes/BOXXY_THEME_API.md`
