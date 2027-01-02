# shell

The app window: header bar, window buttons, tabs with their panes, sidebar frame, tab overview, right-click menu, toasts and dialogs such as close protection and updates.

- **Layer:** `shell`. May use: `base`, `logic`, `look`, `pane`, and `splits`.
- **State:** header bar, tabs with their menu, panes, right-click menu, close protection, sidebar with the pages of the extension, tab overview, tabs that move between windows, toasts, shortcuts, and the message and dialog about a new version (`update.blood`). Messages of others with a button tell the app what the user did with them (`Ask.Answered`).

## Rules
- Takes the extension as a type parameter.
- When the system draws the title bar (`ui.chrome_state`), hide our own window buttons.
- No way of closing something ends a running program without asking. Whatever the user can press goes through `request_close`. `close_tab` and `close_pane` don't ask, and are for shells that ended by themselves.
- Nothing redraws while the window is at rest.
- Not a command-line shell. Those come from `launch`.
- Knows no feature package. `apps/mini` connects them.
- `Frame.update` touches nothing outside. What needs the window or files goes into `asks`, for the app. Shells and the graphics card are handled in `work.blood`, after each turn of the loop.
- `layout.blood` is the only place that knows where things are. `layout` is where they end up, `layout_at` where they are while the sidebar slides. The view draws by it, and drags calculate with it.
- The corner with the window buttons and the sidebar's button lies over the header bar and the sidebar, and never moves (`corner_view`). The icons of the pages keep to the sidebar's edge, and the page's name is uncovered by it (`sidebar_header_view`). Nothing may slide below the corner, because Soft and Glass have buttons without a fill.
- After a click in the window's own parts, the terminal gets the keyboard back, but not while a menu or question is open, or a tab or pane is in the user's hand. `wants_keys` decides who has it.
- One `Frame` is one window, and knows no other. `moving.blood` has what a tab needs to change windows: `take_tab`, `Moving.unload` and `put_tab`. The app does the moving. The shell stays in `Runs`, which all windows share, so `Start.first_pane` must give each window its own range of pane ids.
- A tab dragged out of the header bar is handed to the desktop with `Ask.Drag`. From then on the pointer's events are ignored, and only `follow` moves the tab. Where the desktop can't, the window follows the pointer itself, and other windows don't take the tab.
- The overview flies on one spring. While it does, the real panes are drawn scaled above it under their usual ids, so that they can have the keyboard before they arrive.

- What other programs drop goes to the pane below the pointer, which gets the keyboard (`take_drop`). Anywhere else, and below a menu, a question or the overview, it is ignored.
- A toast with a button stays until it is answered, and lets the others go first.
- A program's own message (`OSC 9`, `99`, `777`) leaves the window as `Ask.Notify` only when the user isn't looking at that pane, at most 5 in 10 seconds (`news.blood`).
- A tab can start with a program instead of a shell (`Program`). With `hold` its pane stays after it ended.

## Traps
- The node of a tab that was torn off has to stay, almost invisible, because it holds the pointer and gets Escape.
- Blood gives the keyboard to nothing that is out of sight or below a dialog, and says nothing about it. So a page gets it only once the sidebar has slid in (`Told.Coming`).
- The id of a page is built by hand in `page_scope`.
- `M` of an extension needs `std.Storable` in views with a popup, or Blood reports "borrowed view" far away, in the loop of the app.
- The id of a pane is built by hand in `pane_id`. Change it together with the boxes around it in `view.blood` and `panes_view.blood`.
- The handle of a pane is drawn at the root of the window, not in the pane. Otherwise it would disappear, and lose the pointer, when another tab shows during a drag.
- `needs { Shells }` exists only in `work.blood`. So `request_close` leaves its wish in `closing`, and `work` looks for running programs and asks.
- In tests, `Rig.tell` can't move the keyboard. Call `Rig.settle` before checking who has it.
- Blood turns a negative inset into 0, so `over` can't place anything left of the window or above it. The sidebar gets there with `justify: .End` in a box that is too narrow for it.
- Blood's `scroll` is vertical only, so the tabs scroll by their own offset.

## Port from
In Boxxy's `crates/`. Read the tests there first.
- `window/src/shell.rs`
- `window/src/shell_view.rs`
- `window/src/tab_bar.rs`
- `window/src/close_protection.rs`
- `window/src/pane_drag_tests.rs`
- `terminal/src/app_menu.rs`
- `terminal/src/pane/drag.rs`
- `window/src/update_dialog.rs`
