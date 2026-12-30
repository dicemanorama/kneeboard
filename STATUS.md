# Status

<!-- Rewrite this file, don't append to it. One page. No secrets. -->

## Now

v0.1.2 is released: a user can install Kneeboard by giving any agent this
repository's link. The README's install commands were run on Linux against the real
tag and work. No real agent has been tried yet.

The README has a hero image. The same file is meant for GitHub's social preview, which
only the owner can upload, under Settings > General > Social preview.

## Next

1. Test the install prompt, then each agent in `COMPATIBILITY.md`, in real sessions.
   First up: Claude Code, Codex and Grok Build, taking turns on a small scratch app.
   Watch for placeholder lines left in `STATUS.md`: the hook only refuses a template
   that is completely untouched.
2. Build v0.2.0, per-branch status, adjusted for what the agent tests show. Design:
   - A branch keeps its handoff in `.kneeboard/branch.md`. Its last step before merging
     is to fold that into `STATUS.md` and delete the note, in one commit.
   - `hook`: a commit passes if it updates the note or `STATUS.md`. The note gets the
     same content checks, and deleting it doesn't count as an update.
   - `ci`: fails while the note exists, on draft pull requests too.
   - `check`: prints this branch's note and the "Now" section of a few other active
     branches, and warns if a note has reached main.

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
- Per-branch status folds before the merge, not after: GitHub's merge button runs no
  hooks, and folding on main would need a direct push or a second pull request.
- One fixed note file, not one per branch name: it never reaches main, so branches
  don't collide and there are no names to map. Stacked branches can still conflict.
- Markdown-only commits are exempt, so typo fixes stay cheap.
- One 1280x640 JPEG serves as both README hero and social preview: it fits GitHub's 1 MB
  limit, and every install fetches this repository, so images stay few and small.
