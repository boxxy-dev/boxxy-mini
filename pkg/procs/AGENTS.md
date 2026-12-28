# procs

Which programs run in a shell, what kind they are, and which name a tab should show.

- **Layer:** `logic`. May use: `base`.
- **State:** built. `shell` uses it for tab names and close protection.

## Rules
- Reads `/proc`. A process can disappear at any moment, and that is not an error.
- Don't assume that the shells run in the same place as the app. In a later Flatpak only a helper can see them.
- No UI.
- `family` decides what belongs to a shell, for close protection and for ending it. A program that made its own session and has no parent in the family anymore is on its own, such as a `tmux` server.
- Helpers of prompts, such as `gitstatusd`, don't count as running, or close protection would always ask.

## Traps
- `foreground` and `running` read `/proc`. Call them after output or on a click, never from a timer or while drawing.
- A program can change its own name and arguments, so don't decide anything important by them.

## Port from
In Boxxy's `crates/`. Read the tests there first.
- `boxxy_agent/src/pty/procfs.rs`
- `window/src/application_detector.rs`
- `window/src/tab_title.rs`
