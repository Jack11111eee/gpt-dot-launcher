# Contributing

Keep each commit focused on one behavior change or documentation update.
Use subjects such as `(feature) Add launcher help`, `(fix) Report a missing app`,
or `(docs) Explain how to allow local access`.

Only add project source, documentation, and synthetic fixtures. Before
committing, review the staged file list and diff. Check every commit intended
for publication for machine-specific paths, personal Git identities, secrets,
app installations, and session or runtime data. Keep your local adapter and
state outside the checkout.

Run the isolated checks from the repository root.

```sh
/bin/sh -n bin/gpt-dot
/bin/sh -n tests/cli.sh
/bin/sh -n tests/instances.sh
./tests/cli.sh
./tests/instances.sh
```

Both tests invoke `gpt-dot` through an isolated command path. The concurrent
test keeps two fixture processes running against separate temporary
directories. Any real GUI check requires a spare environment and fresh
sign-in through the app. Follow the README acceptance steps.

For changes to CLI usage, update the help, the manual page, and both README
files together. When reporting a bug, include the macOS version, the command
with placeholders for private paths, the exit status, and the sanitized output.
