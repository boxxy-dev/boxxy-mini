# fetch

Downloads and sends data through `curl`, checks SHA-256 sums and unpacks archives safely. `updater`, `store` and `telemetry` use it.

- **Layer:** `base`. May use: Blood packages. Another `base` package only if this file names it.
- **State:** `fetch.blood` downloads texts and files and sends data (`Wish.body`), `unpack.blood` unpacks `.tar.gz` files.

## Rules
- The only package that may reach the network, and only through `curl`. Blood's own TLS is unaudited.
- HTTPS only. Tests may use a local server.
- Every request has a size limit, a time limit and a limit for silent connections. The caller names the size.
- Data to send goes to `curl`'s input, never into its arguments, where other users could read it. It never follows the server to another address.
- Unpacking refuses links, paths that leave the folder, and files that the caller didn't expect.
- Knows no addresses and nothing about what it fetches.
- `curl` gets its options through its input too, and never reads the user's `.curlrc`, which could switch off the checks.
- Everything here waits. Call it in a second process, as `updater` does with `Job`, and never in the one with the windows.
- `local_server.blood` is a small server for the tests of all packages that fetch. The program never starts it.
- A missing `curl` is an error of its own, so that the UI can say so.

## Port from
In Boxxy's `crates/`. Read the tests there first.
- `window/src/self_updater.rs`
- `boxxy_store/src/installer/archive.rs`
