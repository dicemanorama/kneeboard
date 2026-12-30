# Status

<!-- Rewrite this file, don't append to it. One page. No secrets. -->

## Now

v0.1.1 is written: merges are now checked, stale branches are flagged, and blank
status pages are refused. The test suite passes on Linux. macOS and Windows are covered
by CI, which has not run yet.

## Next

1. Get the first CI run green on all three systems.
2. Test each agent in `COMPATIBILITY.md` with a real session.
3. Design per-branch status, so parallel branches stop conflicting in `STATUS.md`.

## Blocked

Nothing.

## Decisions

- Enforce in git and CI, not in each agent's hooks: one mechanism covers every tool.
- POSIX `sh` only: git already ships it on Windows, so there is nothing to install.
- The hook goes in the clone's own hooks folder, never over an existing one.
- `STATUS.md` is capped at 80 lines, because every agent pays to read it.
- Merges skip only the "must update" rule. Secrets, conflict markers and length still count.
- A branch missing commits from main gets a warning, not a failure: it may be deliberate.
- Amends are detected by author date, because git doesn't tell `pre-commit` about them.
- Markdown-only commits are exempt, so typo fixes stay cheap.
