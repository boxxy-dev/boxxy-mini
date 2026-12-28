# launch

Starts shells and programs in a terminal, sets up shell integration, and ends them again.

- **Layer:** `logic`. May use: `base`, and `procs`.
- **State:** built. `shell` starts and ends shells through it, step by step so that the window never waits.

## Rules
- A shell belongs to its pane and ends with it. Nothing keeps running in the background.
- Closing leaves no program behind, also none that the shell started and that ignores the first signal.
- Shell integration never changes the user's own files.
- Starting, looking up and ending shells goes through one small interface, the service `Shells`. A later Flatpak runs that part in a helper outside its sandbox.
- No UI.
- The scripts and their variables (`BX_SHELL_*`) don't contain the product's name. The app passes in its name, version and the folder for the scripts.

## Traps
- **Never wait for a shell's exit code outside `Shells.end`.** Until then the ended shell keeps its number, so no other process can get it and be ended by mistake. `Shells.look` tells that it ended.
- When a shell ends, its terminal stays open while a job in the background still uses it. So don't rely on `Read.End` alone: also call `look` after output and on SIGCHLD.
- `Shells.end` can take three seconds. Don't call it on the thread that draws.
- Programs of other users, such as those under `sudo`, can't be signaled. They only notice that the terminal closed.
- `ffi` in `package.blood` is for the tests, which provide the C library. There is no native code here.
- Tests skip a shell that isn't installed, and `./dev verify` names it.

## Port from
In Boxxy's `crates/`. Read the tests there first. Leave out everything about detaching.
- `boxxy_agent/src/pty/`
- `terminal/src/pane/spawn.rs`
