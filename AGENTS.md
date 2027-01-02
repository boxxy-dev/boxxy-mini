# Boxxy Mini

A fast, GPU-drawn Linux terminal written in [Blood](https://github.com/anomalyco/blood). It has the terminal features and the look of Boxxy, without the AI. The full Boxxy will later use Mini's packages and add the AI on top.

**Read the `AGENTS.md` of every folder you change.** The maintainer also keeps a plan in `DEV/MASTER_PLAN.md`, with the scope, decisions, steps and findings. It is not in the repository. If you have it, read its status (section 1) and the step you work on, and search the rest. It is too long to read whole.

**State:** everything below is built, with a few gaps that the **State** lines name.

"Boxxy" in these files means the Rust version, the repository `boxxy-terminal`. It decides how Mini looks and behaves. Read it, but never change it from here.

## Rules
1. **Never commit, push or rewrite history.** The user does all of that by hand.
2. **Terminal packages know nothing about AI.** The words Claw, character and model don't appear in their code. The AI plugs in through `pkg/ext`.
3. **No package contains the product's name, folders or addresses.** The app passes them in.
4. **Use only lower layers.** No cycles, and feature packages don't use each other.
5. **Fewest permissions.** Each `package.blood` lists only the `caps` it needs. Native code only in `desktop`, network only in `fetch`.
6. **State has one owner.** No global variables. A state struct, an event enum, and one `update` function.
7. **Nothing runs at rest.** No redraws, timers or file access while nothing changes, and no file access while drawing.
8. **All three styles.** New UI must look right in Tactile, Soft and Glass, dark and light. Widgets never ask which style is on.
9. **Port behavior, not lines.** Read Boxxy's tests first and port the useful ones.
10. **Files stay under about 800 lines** without tests.
11. **No local paths, user data or secrets** in code, tests or documents.
12. **Blood is young.** Check its docs and source for the pinned version instead of guessing. Upgrade it only as a task of its own.

## Commands
`./dev` lists them. It downloads the pinned Blood and `wgpu-native` into `.deps/` the first time.
- `./dev verify`: check, lint, tests, module rules and pictures. Run it before you finish.
- `./dev run`: builds and starts Mini with `--dev`, apart from an installed one.
- `./dev release`: builds the archive for users into `dist/`, see `tools/release/AGENTS.md`.
- `./dev package PREFIX`: builds for a package of a system, without self-update. `nix/package.nix` uses it.
- `./dev snap SCENE`: draws a screen into `build/SCENE.png` without opening a window.

## Working fast
- **Small loop:** `./dev blood check` and `./dev test pkg/NAME` take about a second. `./dev verify` takes about a minute, so run it once at the end, and not for changes of documents only.
- **Pictures:** look only at the scenes you changed, with `./dev snap`. Put several into one picture before you look at it. After a change of the header or sidebar, compare the numbers first and look at a few.
- **Little output:** search before reading, read parts of long files, and cut long output with `tail`. Send independent commands together.
- **Repeat nothing:** if something takes more than two manual steps and will come again, make it a script in `tools/`.
- **Real windows:** scenes stand still. For the pointer, the keyboard, sliding and resizing, use one script of `tools/headless-gnome`, not all.
- **Upgrading Blood** has its own steps in `patches/AGENTS.md`. Start with `./dev upgrade VERSION`, never by hand.

## Writing Blood
Blood's own guide for agents comes with the pinned version, in `.deps/blood/share/skill/`. If it is missing, run `./dev setup`. Don't use the one on GitHub, it may describe another version.
- Read `SKILL.md` before you write or change `.blood` files. When stuck, see `errors.md`, `language.md` and `traps.md` in its `references/`.
- Look up signatures in `std.sig` and `pkg.sig` instead of guessing. Search them, never read them whole.
- `pkg.sig` doesn't know our patches. For those, look in `patches/blood` or `.deps/blood-src/pkg`.
- Run Blood through `./dev`, for example `./dev blood guide ui`, and skip the skill's install steps.

## Traps
- A module gets its `package.blood` together with its first code. Blood refuses a package without any.
- Packages are named `bx.<folder>`, so they never clash with Blood's own, such as `core`.
- After changing `patches/blood`, run `./dev blood pkg update`, or the old packages are used.
- Only the body of a `main` or a test can `provide` services such as `ui.WindowHost`. Other functions ask for them with `needs`.
- `std.sys.Fs.stat` doesn't follow links, `stat_follow_os` does.

## `AGENTS.md` files
Every module has one. It says what the module does, which layer it is in, its rules, and its traps.
- A new module gets its `AGENTS.md` in the same change.
- When a change makes one wrong, fix it in the same change. When a module gets code, update its **State** line.
- Keep it short. Describe what the code can't tell, not every function.

## Before you finish
- Run `./dev verify`, and say if anything in it failed.
- Look at pictures of UI changes. Tests don't notice an ugly one.
- If you have `DEV/MASTER_PLAN.md`, update it: step status, findings, revision and log.

## Commit messages, when asked for one
`<type>(<module>): <summary>`, for example `fix(splits): keep focus after closing a pane`. Say in plain words what changed for the user. Don't wrap lines.

## Modules

Layers from top to bottom: `apps`, `features`, `shell`, `look`, `logic`, `base`.

| Module | Layer | Job |
|---|---|---|
| `apps/mini` | apps | The `boxxy-mini` program |
| `pkg/core` | base | Finds the program's folders, reads the start options (`--dev`, `--instance`, `--ephemeral`, `--config-dir`), and offers logging and environment helpers |
| `pkg/palettes` | base | The 889 terminal color palettes, as Blood source written by a generator in `tools/` |
| `pkg/desktop` | base | What the desktop offers |
| `pkg/single` | base | Lets later starts of a program talk to the one that runs |
| `pkg/fetch` | base | Downloads through `curl`, checks and safely unpacks files. The only way to the network |
| `pkg/updater` | base | Finds, downloads, checks and installs new versions of the app |
| `pkg/settings` | logic | Reads and writes `settings.json` and `state.json`, and reports what changed |
| `pkg/keys` | logic | Shortcuts |
| `pkg/theme` | logic | App themes, the three styles (Tactile, Soft, Glass), text sizes and color math |
| `pkg/bookmarks` | logic | Bookmark files and their `{{{variable}}}` templates |
| `pkg/procs` | logic | Which programs run in a shell, what kind they are, and which name a tab should show |
| `pkg/launch` | logic | Starts shells with their integration, and ends them with their pane |
| `pkg/vi` | logic | Vi mode |
| `pkg/store` | logic | The theme store without UI: catalog, installing, updating and removing |
| `pkg/telemetry` | logic | One anonymous message per start, unless the user turned it off |
| `pkg/icons` | look | SVG icons and animated `.gpa` icons |
| `pkg/kit` | look | Boxxy's widgets |
| `pkg/ext` | look | The few places where the full Boxxy plugs in |
| `pkg/pane` | shell | One terminal pane, built over Blood's `ui.terminal` |
| `pkg/splits` | shell | The split tree, without drawing |
| `pkg/shell` | shell | The app window |
| `pkg/palette_ui` | features | The command palette |
| `pkg/bookmarks_ui` | features | Bookmark sidebar, editor and variable form |
| `pkg/colors_ui` | features | The Colors page of the sidebar |
| `pkg/prefs_ui` | features | Preferences |
| `pkg/store_ui` | features | The store dialog with the tabs Themes and Asset Updates |
| `pkg/welcome_ui` | features | The page of the first start |
| `pkg/cli` | features | The command line, and commands that need no window |
| `patches` | | Our changes to Blood |
| `tools` | | Development tools |
| `tests` | | Tests of the whole program |
