# Status

<!-- Rewrite this file, don't append to it. One page. No secrets. -->

## Now

v0.1.2 lets a user install Kneeboard by giving any agent this repository's link.
The README holds the steps, and CI runs those exact commands on Linux, macOS and
Windows (Git Bash and PowerShell). Installs are pinned to the release tag, which
doesn't exist yet. Commented-out hook lines no longer count as active. No real
agent has been tried yet. Under review in pull request #1.

## Next

1. Merge #1, then tag that commit `v0.1.2` right away: the README's install command
   fails until the tag exists.
2. Test the install prompt, then each agent in `COMPATIBILITY.md`, in real sessions.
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
- Install uses `git fetch` and a git alias, because `sh` is often missing from PATH in
  PowerShell but git always finds its own.
- Installs name a release tag, not `main`, so unreleased work never reaches users.
- The hook check reads config, never runs it, so a line without `|| exit 1` can still
  look active. Running it would set off the project's linters; CI is the backstop.
- Hook managers (husky, pre-commit, lefthook) get instructions, never automatic edits.
- Markdown-only commits are exempt, so typo fixes stay cheap.
