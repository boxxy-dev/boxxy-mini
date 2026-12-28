# bookmarks

Bookmark files and their `{{{variable}}}` templates.

- **Layer:** `logic`. May use: `base`.
- **State:** built.

## Rules
- Same `bookmarks.json` as Boxxy.
- Filled-in values are quoted for the shell where the template asks for it.
- A run of a script gets its own file in a folder that the app names, and is started with one typed line. `clean_runs` empties that folder at the start.
- `fresh` reads the script again before every use, because other programs may have changed it.
- No UI. That is `bookmarks_ui`.

## Port from
In Boxxy's `crates/`. Read the tests there first.
- `boxxy_bookmarks/src/manager.rs`
- `boxxy_bookmarks/src/parser.rs`
