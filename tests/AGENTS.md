# tests

Tests of the whole program. Tests of one package stay in that package.

- `scenes.sh`: draws every scene and compares it with `pictures/`. Part of `./dev verify`. The gallery has one picture per page, with the six looks spread across them. They need the fonts "Adwaita Sans" and "Adwaita Mono".

The pictures are not in git, because every change would stay in its history. Each computer has its own: draw the scenes with a version that looks right, and copy those you want to compare from `build/scenes/` to `pictures/`.

## Rules
- Replace a picture in `pictures/` only after looking at the new one, and never to silence a difference you can't explain.
- Use `--ephemeral` or a temporary folder. Never read or write the user's real settings.
- No network, and no fixed waiting times where an event can be awaited.
- Window behavior is tested with `tools/headless-gnome`.
