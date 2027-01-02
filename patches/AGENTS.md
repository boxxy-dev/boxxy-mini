# patches

Changes we need in Blood until upstream has them. Blood takes issues, but no outside pull requests.

| Patch | Adds | Upstream |
|---|---|---|
| `blood/0001-window-chrome.patch` | Own title bar, transparent windows and desktop blur on Wayland (`ui.window_chrome`, `ui.begin_window_move`, `ui.minimize_window`, `ui.toggle_maximized`, `ui.chrome_state`), and the demo `ui.titlebar.main` | [#1901](https://github.com/anomalyco/blood/issues/1901) for the title bar. None found for blur |
| `blood/0002-frost.patch` | The `frost` style on Linux: popups and dialogs blur what is behind them inside the window, and the demo `ui.frost_demo.main` | [#3938](https://github.com/anomalyco/blood/issues/3938), no code posted |
| `blood/0003-css-look.patch` | Colors mix as in CSS (`ui.blend_in_srgb`), outlines that fade from top to bottom (`Style.border_end`), and livelier blur (`Style.frost_saturation`) | Not checked |
| `blood/0004-app-id-and-snapshots.patch` | The app id of windows (`ui.set_app_id`), and pictures without a screen or fake input (`ui.snapshot`), which turns on Blood's script for headless windows | Not checked |
| `blood/0005-widgets.patch` | Hard shadows (`Style.offset_shadow`), boxes that float at a control or a point (`Style.float`), scroll bars (`Style.scroll_bar`), images in the text color (`View.image_inked`), rows that scroll into view (`Style.reveal`), focus that shows only its ring, `line_height` for wrapped text on Linux, and Tab passes by decorative parts | Not checked |
| `blood/0006-terminal.patch` | What a terminal app needs from `vt`, `ui.terminal` and `ui`: the live prompt on resize, the look of cursors and faint text (`PaneLook`), key releases, Ctrl with other alphabets, all chords for the app (`ui.own_all_chords`), hiding the pointer, and command marks. `ui.terminal` needs no permissions anymore, its transports are the package `ui.terminal.transport` | Not checked |
| `blood/0007-fallback-fonts.patch` | Characters that the font lacks come from any installed font that has them, also the emoji font (`linux/fallback_linux.h`). Blood itself draws emoji in color since `0.0.30`, but only from a fixed font | [#2861](https://github.com/anomalyco/blood/issues/2861) for Asian text |
| `blood/0008-live-blur.patch` | Turns the desktop blur of an open window on and off (`ui.set_window_blur`) | Not checked |
| `blood/0009-window-drag.patch` | Drags something from one window of the program to another (`ui.begin_window_drag`, `ui.window_drag`). Wayland tells no window where the others are, so the desktop carries an offer that only this process knows | Not checked |
| `blood/0010-activate-window.patch` | Brings a window to the front with the permission of whoever asked for it (`ui.activate_window`, `xdg_activation_v1`). Wayland only | Not checked |
| `blood/0011-smooth-triangles.patch` | Smooth edges of triangles on Linux, which the round and pointed ends of Powerline prompts are made of | [#9671](https://github.com/anomalyco/blood/issues/9671), still needed in `0.0.30` |
| `blood/0012-hold-frames.patch` | Lets the loop go on while the desktop shows the last frame, instead of stopping it (`ui.frame_waits`, `Runner.hold`). Wayland only | None found |
| `blood/0013-fast-unicode.patch` | Faster ways in `vt` for arrows over letters, flags, hearts, Hebrew and Arabic, with the same result as the slow ones | None found |
| `blood/0014-own-pointer.patch` | The app chooses the shape of the pointer over a window (`Runner.set_cursor`). Since `0.0.29` or `0.0.30`, Blood sets it before each turn of the loop, from what buttons and fields ask for | Not checked |
| `blood/0015-drops.patch` | Files, links and text that other programs drop on a window (`ui.accept_drops`, `ui.take_drop`), always as a copy. Wayland only | [#166](https://github.com/anomalyco/blood/issues/166), with patches of others in the comments |

`tools/setup.sh` applies them all, then adds the headers of `wgpu-native`, which a package used by another project has to bring along.

## Upgrading Blood
Do it in a session of its own, with nothing else to commit. Stop after each step that fails.

1. **Before:** run `./dev verify`, so that `build/scenes` has the screens of the old version.
2. **Move the patches:** `./dev upgrade VERSION`. It rebases them, sets the version, checksums, the hash for Nix and `package.lock`, and shows what `check` and `rewrite` find. At a conflict it names the folder and files. Resolve them, continue the rebase, and run it again.
   - Read only the parts in conflict. Keep Blood's new code and add ours to it. If Blood now does what a patch adds, drop the patch.
   - Change a patch in that folder too: commit there as `fixup!`, and squash it with `git rebase --autosquash`.
3. **Notes:** the script downloads those of every version on the way, also skipped ones, and names them. Search them for what we use, never read a long one whole: `ui`, `ui.app`, `ui.terminal`, `vt`, `pty`, `std.sys`. Look for **silent** changes of defaults, sizes and limits. They compile, and were the worst in every upgrade so far: wheel steps, pictures from files, the shape of the pointer.
4. **Mini:** fix what `check` names, then `./dev verify`. Its screens have to be the same as in `~/.cache/boxxy-mini-dev/upgrade/before`. Compare the files with `cmp`, and look only at those that differ.
5. **Real window:** run `pointer.py`, `titlebar.py` with `MON=1920x1080`, `scale.py` and `splits.py` of `tools/headless-gnome`. Ask the user to try blur and the mouse wheel.
6. **Blood's own tests:** only for patches that had conflicts, and once. Run `blood test pkg/ui` with the patches, and compare the names of the failing tests with those under Rules. Run it without the patches only for names that are new.
7. Update this file and the plan.

## Rules
- Each patch applies with `git am` to the pinned Blood version (`v0.0.30`), in order of its number.
- Only what any app would want. Nothing about Boxxy.
- Each patch has tests. Run Blood's `ui` tests with and without it: on the first machine nine fail without any patch in `0.0.30`, and 14 with them. Four of the five more replace parts of Blood with stand-ins that don't know our patches: `field_offsets` with Arabic, `Linux clipboard copies directly`, `Wayland clipboard send snapshots under lock` and `emit_wrapped wraps past 64 lines`. The fifth, `hb_linux.h bounds emoji candidate spans`, looks for a line of Blood's source that patch 0007 replaces. Many `refused` tests with `link exit 135` mean that `/tmp` is full.
- Blood's GPU tests skip themselves silently unless `wgpu-native` is in `/usr/local`. Put it there for one command, with `WGPU` as the folder that holds its `lib` and `include`:
  ```sh
  bwrap --dev-bind / / --ro-bind $WGPU/lib /usr/local/lib --ro-bind $WGPU/include /usr/local/include blood test pkg/ui
  ```
- Files in `third_party/` come from `wayland-scanner`. Generate them again, never edit them.
- Demos go into `ui.examples` and don't use `ui.app`: as soon as another package in Blood depends on it, Blood refuses `ui.app`'s own guide.
- Before writing or updating a patch, check Blood's `dev` and the issue. Drop a patch once upstream has the feature, and only after its own test passes without it.
- Keep this table up to date.
