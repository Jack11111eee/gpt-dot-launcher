# Contributing

Keep each commit focused on one behavior change or documentation update.
Use subjects such as `(feature) Add launcher help`, `(fix) Report a missing app`,
or `(docs) Explain how to allow local access`.

Only add project source, documentation, and synthetic fixtures. Before
committing, review the staged file list and diff. Check every commit intended
for publication for machine-specific paths, personal Git identities, secrets,
app installations, and session or runtime data.

For GUI behavior, leave existing sessions alone and test the command against
an isolated stand-in. When reporting a bug, include the macOS version, the
command with placeholders for private paths, the exit status, and the
sanitized output.
