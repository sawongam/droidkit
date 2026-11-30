# Security policy

## Supported versions

Only the latest release of droidkit gets security fixes. Update with
`dart pub global activate droidkit` or by re-running the install script.

## Reporting a vulnerability

Please **don't open a public issue**. Report it privately through
[GitHub security advisories](https://github.com/sawongam/droidkit/security/advisories/new).

Include what you found, how to reproduce it and the impact you expect. You'll
get a reply within a few days, and credit in the release notes if you'd like.

Things that are in scope include download verification (SHA checks, archive
extraction, path traversal), how droidkit runs external tools, and what it
writes to your shell profile or Flutter config.
