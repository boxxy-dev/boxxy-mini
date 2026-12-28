# telemetry

Tells a server once per start, without a name, that the program was used. On by default, until the user turns it off.

- **Layer:** `logic`. May use: `base`.
- **State:** built. `clean.blood` cleans the values, `telemetry.blood` keeps and sends the messages. The app decides when, in `apps/mini/usage.blood`.

## Rules
- While it is off: no request, no id, no file. Turning it off deletes the id and everything unsent at once.
- Sends only values from fixed lists or cleaned names, never paths, user names or names of themes. The backend has the same lists. Change both together.
- The app passes in the address, the key, the name of the service and the folder.
- Reaches the network only through `fetch`, in a second process. What couldn't be sent waits in `telemetry.json` for the next start, for 7 days at most.
- A message keeps its id until it was accepted, so nothing counts twice.
- Only one process writes the file at a time: the app before it starts the second one, and `send` in there. So end the job before `forget`.
- A new value needs the user's approval, and a line on the website's telemetry page.

## Traps
- Development, tests and scenes must never reach the real address. Each run would count as a new user. The app sends nothing from builds of the channel `source`, from `--dev` and from `--ephemeral`, unless `BOXXY_MINI_TELEMETRY` names a server on this computer. `tools/headless-gnome` and `tools/systems` set it to one that doesn't exist.
- The service name decides where the backend counts. A wrong one ends up in Boxxy's numbers.
- While the welcome page is open, the app sends nothing, because the settings that it copies from Boxxy may say no. The same goes for settings that can't be read.

## Port from
In Boxxy's `crates/`. Read the tests there first.
- `telemetry/src/normalize.rs`
- `telemetry/src/exporter.rs`
- `telemetry/src/lib.rs`
- `app/src/startup.rs`
