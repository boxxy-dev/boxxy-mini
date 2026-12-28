# icons

SVG icons and animated `.gpa` icons.

- **Layer:** `look`. May use: `base`, `logic`.
- **State:** built. Nothing uses the animated icons yet.

## Rules
- Nothing runs while an icon is at rest.
- Icon data is Blood source, written by `tools/icons`. Don't edit `generated/`.

## Traps
- Blood draws no SVG on Linux, so a `Sheet` turns icons into images. It can only do that outside of drawing, and for sizes it was told: put what you draw into the list of `Want`s. A missing icon leaves an empty place.
- Load the sheet again when the scale of the window or the text color changes.
- A window holds 256 images at most.

## Port from
In Boxxy's `crates/`. Read the tests there first.
- `gpa/src/gpa.rs`
- `gpa/src/xml.rs`
- `gpa/src/path_math.rs`
