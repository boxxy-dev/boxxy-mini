# cli

The command line: options, help, completions, and commands that need no window: `+version`, `+doctor`, `+env`, `+keybinds`, `+completions`.

- **Layer:** `features`. May use: `base`, `logic`, `look`, `shell`.
- **State:** built. The completions were tried in real Bash, Zsh and Fish, those for Nushell only in tests. `+version --json` tells whether this copy updates itself.

## Rules
- Never opens a window or starts the graphics part, so it answers at once.
- Output for scripts stays stable.
- The app passes in its name and version, and the options that are only for developing it.
- `options.blood` is the only list of options and actions. The parser, the help and the completions all read it.
- `+doctor` changes nothing. It ends with an error only when something important is wrong.

## Port from
In Boxxy's `crates/`. Read the tests there first.
- `cli/src/parser.rs`
- `cli/src/actions/`
