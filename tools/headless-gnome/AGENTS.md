# headless-gnome

Starts GNOME Shell without a screen, with its own settings folder and D-Bus, and drives it with a simulated mouse. The real desktop is not touched.

```sh
./run.sh python3 titlebar.py PROGRAM
```

- `run.sh`: starts the session and runs a command in it. `MON=1920x1080` changes the screen size.
- `drive.py`: helpers for the mouse, screenshots, window positions and GNOME's JavaScript.
- `titlebar.py`: resizes a window on all edges and corners. `want` and `got` must be equal. It only prints them, so read the output.
- `pointer.py`: counts how often the pointer over the terminal changes its shape, and whether typing hides it. It prints `TOO MANY` when it flashes. Run it after upgrading Blood.
- `tabs.py`: opens, uses, drags, renames and closes tabs, resizes and restarts the program, and takes a picture after each step. Look at the pictures.
- `splits.py`: splits, resizes, moves, searches and closes panes, answers the question before closing, and takes a picture after each step. Look at the pictures.
- `features.py`: uses the command palette, the Colors page, the bookmark editor and the form, runs a bookmark, and takes a picture after each step. Look at the pictures.
- `launches.py`: starts the program again while it runs, with folders, commands and names, and clicks a notification.
- `update.py`: installs a release, updates it in the window, restarts, goes back and uninstalls. Run `tools/release/two.sh` first. Needs `MON=1400x1000`. Look at the pictures.
- `store.py`: serves the real store with made-up older themes, waits for the automatic check, and updates, applies and removes every theme. Checks the pause between checks, a dismissed update, the switch and offline use. Takes about 6 minutes. Needs `MON=1400x1000` and `dist` of the `boxxy-store` repository. Give it a copy of the program, because a build meanwhile replaces it. Look at the pictures.
- `welcome.py`: goes through the first start with a made-up Boxxy folder. Needs `FIRST=1`.
- `usage.py`: checks when the program sends its anonymous message, and that switching it off deletes everything. It prints `BAD` for what is wrong. Needs `FIRST=1`.
- `clean.py`: used by `tools/systems/windows.sh`.
- `prefs.py`: uses the font chooser, themes, styles, accent colors and the shortcut recorder, sets a background image, starts the program again, and takes a picture after each step. Needs `MON=1500x1000`. Look at the pictures.
- `overview.py`: opens the tab overview, searches and picks tabs in it, films the flight, uses Vi mode, and takes pictures. Needs `MON=1300x850`. Look at the pictures.
- `windows.py`: opens windows, drags tabs out of them and between them, and takes a picture after each step. `shells` must stay 3 until the last step. Needs `MON=1600x1000`. Look at the pictures.
- `drops.py`: drags files and text from a small GTK 4 program into panes, and prints `BAD` when something else arrives. Needs `MON=1600x1000` and Python with GTK 4. Look at the pictures.
- `sidebar.py`: opens and closes the sidebar and takes pictures as fast as it can meanwhile, about 80 per second. Good for judging any motion.
- `scale.py`: takes pictures of a program at 100%, 125%, 150% and 200%.

Needs GNOME Shell and Python with `dbus-python`.

## Traps
- Click once before the first drag. A fresh session ignores drags until then, in GTK apps too.
- A fresh session keeps the keyboard in its overview, so typed text ends up in the search there. Before starting the program, run `js("Main.overview.hide();1")`, wait and click once. If text still goes to the search, call `global.stage.set_key_focus(null)` too.
- The very first simulated key is lost. Press Shift first.
- Screenshots don't replace a file that exists. Delete it first.
- Read the window's position again after every move or resize.
- GNOME's own warnings in the output are normal.
