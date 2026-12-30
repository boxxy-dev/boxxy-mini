# mini

The `boxxy-mini` program. It puts the packages together and does little else.

- **Layer:** `apps`. May use every package.
- **State:** `main.blood` reads the command line. `launches.blood` hands a start to the copy that already runs, or carries out what others ask for. `welcome.blood` has the first start and copies from Boxxy. `window.blood` runs the windows of `shell`, carries out their `asks` and moves tabs between them. `Win` is one window, `Shared` what all of them share. `memory.blood` reads and saves the settings, shortcuts and themes, and takes over what another program changed when a window gets the focus. `terminal.blood` says how shells start and what terminals without one show. `features.blood` connects the command palette, the bookmarks and the colors with the window, and carries out what they ask for. `updates.blood` looks for new versions, starts the second process for that (`+update-task`), and restarts into the new one. `store.blood` does the same for the theme store (`+store-task`): one job at a time, the automatic check, and the message about updates. `preferences.blood` carries out what the preferences ask for, `themes.blood` has the themes folder, and `files_menu.blood` the entry in GNOME's file manager. `scenes.blood`, `feature_scenes.blood` and `store_scenes.blood` list the screens for `--scene`. `gallery.blood` shows every widget of `kit`: `./dev run --dev --scene buttons-soft-dark` opens it to try out.

## Rules
- Only read Boxxy's folder. Its `settings.json` holds passwords too, so take out what Mini knows (`bx.settings.parse`) and never copy the file.
- The first start is one without `settings.json`. The page doesn't show when a program was given with `-e`.
- `build.blood` says which build this is. `tools/release/stamp.sh` fills it in.
- Every copy in `~/.local/boxxy-mini` that runs without `--dev` updates itself to the newest `nightly`, also one of `./dev install`, as in Boxxy. Only the channel `system-package` never does. `BOXXY_MINI_UPDATE_API` puts a server on this computer in the place of GitHub, for tests.
- `BOXXY_MINI_STORE` does the same for the theme store. Only copies without `--dev` look for theme updates by themselves.
- The second process for the store is started through `/proc/self/exe`. The path of the program is wrong once a package update or a build has replaced the file.
- After an update, the old copy closes its door and saves everything, then starts the new one as its last act. So the two never run side by side.
- A changed setting goes into `Memory.settings` with `is_new`. The loop then applies all of them in one place, `Shared.share`, to every window. Shortcuts and bookmarks do the same with `has_new_lists`.
- Blood's `update` isn't told which window a message is for, so `draw` puts the id into each one (`Sent`).
- After each turn the loop holds back windows whose last frame isn't on the screen yet (`ui.frame_waits`, `Runner.hold`). Without that, Blood stops the whole loop until it is, and programs with much output run 10 to 70 times slower.
- Closing the last window ends the program. Any other one only takes its shells with it.
- `Reset Everything` deletes only the names in `OWN_FILES`. Add what the program newly writes into its settings folder.
- A scene that Boxxy has too carries the same name, so `./dev compare` can check them against each other.
- `--snap` reads and writes no settings, so a picture is the same on every machine.
- The app's icon is `logo.svg`: a terminal with the drop of Blood's logo as its cursor. After changing it, draw it with `rsvg-convert -w 256 -h 256` and put the PNG into `generated/logo.blood`.
- Name, app ID, folders, socket and update address are set here and passed to the packages.
- Passes messages between feature packages, because they don't know each other.
- Its `Features` are the extension of `shell`.
- Commands that don't work yet stand in `MISSING` in `features.blood`, which hides them in the palette. Take them out when they work.
- Useful logic belongs in `pkg/`. The full Boxxy can't reuse what is in here.
