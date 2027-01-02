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

`tools/setup.sh` applies them all, then adds the headers of `wgpu-native`, which a package used by another project has to bring along.

## Upgrading Blood
1. Change the version, commit and checksum in `tools/setup.sh`, and `toolchain` in `workspace.blood`.
2. Rebase the patches on the new tag, then run Blood's `ui` tests and `blood check pkg/ui`, with and without them. Watch for tests that both sides added in the same place, and look at the demos in `tools/headless-gnome`.
3. Run `./dev blood pkg update`, then `./dev blood rewrite --to NEW --from OLD`, one version at a time. Read the silent changes in each `UPGRADE.md`.
4. Set the new hash of `bloodSource` in `nix/package.nix`.
5. Run `./dev verify` and check whether Blood now has what our patches add.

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
