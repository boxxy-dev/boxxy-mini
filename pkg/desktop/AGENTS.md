# desktop

What the desktop offers: dark mode, the order of window buttons, the size of text, opening links, picking a file, the installed fonts, and notifications.

- **Layer:** `base`. May use: Blood packages. Another `base` package only if this file names it.
- **State:** `watch` reads the settings portal once and then hears of changes, through `native/settings.c`. `open_address` and `open_path` start `xdg-open`. `Watch.pick_file` opens the file dialog of the portal, whose answer comes later in `take_answer`. `families` lists the fonts, through `native/fonts.c`. `Watch.notify` shows a message, one per key, and `take_click` tells which one was clicked. The dialog was only tested with made-up answers.

## Rules
- One of the two packages that may contain native code: small bindings to `libdbus` and Fontconfig.
- Everything has a fallback when the desktop lacks a service.
- Open a link only when its scheme is allowed.
- Calls must not block the window. Only `watch` waits, up to a quarter of a second per setting, so call it before the window opens.

## Traps
- The text of a notification can have markup, so `notify` escapes it. The title is plain.
- The connection can end while the program runs. Ask for `Watch.fd` again after each turn, or the loop waits on a closed file and never rests.
- Blood allows no `-I` folder below `/usr/lib64` in `c_flags`, so building on Fedora still needs a way to `dbus-arch-deps.h`.
- Desktops without the GNOME settings in their portal only tell about dark mode. The buttons then come from GTK's `settings.ini`, or from what is usual on that desktop.

## Port from
In Boxxy's `crates/`. Read the tests there first.
- `window/src/notifications.rs`
- `window/src/window_controls.rs`
- `sys_utils/src/platform.rs`
