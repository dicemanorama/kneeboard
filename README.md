# Kneeboard

**One page every coding agent reads before it touches your project, and can't quietly skip updating.**

A pilot's kneeboard holds the one page they need in flight. This is that page
for a repository shared by Claude Code, Codex, Cursor, Copilot and others.

- **`AGENTS.md`** holds the rules. They rarely change.
- **`STATUS.md`** holds the current state on one page: now, next, blocked, decisions.
- **Git history** is the log.

Kneeboard is one shell script. It needs git and nothing else: no server, no
account, no package manager.

## Install

You need the `kneeboard` file from this repository. From the root of your
project, in a terminal (on Windows, Git Bash):

```sh
sh /path/to/kneeboard init
```

Fill in `STATUS.md`, then commit. `init` edits only its own marked section of
`AGENTS.md`, and leaves existing rules and hooks alone. To update, run a newer
copy's `init` again.

Hooks don't travel with `git clone`, so each new clone needs this once:

```sh
sh .kneeboard/kneeboard on
```

## What it does

| When | What happens |
|---|---|
| Before work | `git kneeboard check` stops on uncommitted changes, a diverged branch or an unreachable remote. Otherwise it pulls, warns if your branch is missing commits from the main one, then prints `STATUS.md`, recent commits and other active branches. |
| On commit | A git hook refuses project changes that leave `STATUS.md` untouched, files that look like secrets, and a status that is blank, over 80 lines or full of conflict markers. Commits that only touch Markdown don't need a status update. Merges don't either, but the other checks still apply. |
| On pull request | `kneeboard ci` repeats the status check, which catches `--no-verify` and clones without the hook. |

The commit rules run in git, not in the agent, so they apply to any tool that
commits. The preflight is an instruction, so it depends on the agent following it.

### Add it to CI

```yaml
name: Kneeboard
on: pull_request
permissions:
  contents: read
jobs:
  status:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0
          ref: ${{ github.event.pull_request.head.sha }}
      - run: sh .kneeboard/kneeboard ci "origin/$BASE"
        env:
          BASE: ${{ github.base_ref }}
```

Make it a required check if you want it to block merges.

## Agents

See [COMPATIBILITY.md](COMPATIBILITY.md) for how each agent picks up the rules
and which ones have been tested. Reports are the most useful contribution right now.

## Limits

- **It can't judge quality.** It knows `STATUS.md` changed, not that it's true. Read it in review.
- **Parallel branches will conflict in `STATUS.md`.** Give each agent its own
  branch or worktree, and rewrite the page when you merge. Per-branch status is
  the first item on the roadmap.
- **It doesn't assign work.** Use issues for that.
- **Its secret check is basic.** It goes by file name, and looks inside only `.pem` and `.key` files. Use a real scanner such as gitleaks too.
- **`STATUS.md` is text that agents read.** In a public repository, review changes
  to it from strangers as carefully as code.
- **Don't keep the repository in OneDrive, Dropbox or similar.** Syncing `.git`
  can corrupt it.

## Roadmap

1. Per-branch status that folds into `STATUS.md` on merge
2. Verified results for each agent
3. Optional session-start hooks, for agents that support them

## Similar projects

Several projects tackle agent handoffs, and one may suit you better.
[teamhandoff](https://github.com/IrvinSivya/teamhandoff) keeps one file per
person and checks on push.
[agent-handoff-kit](https://github.com/jerrylroach/agent-handoff-kit) adds a CLI
with claims and overlap checks. Kneeboard stays smaller: one page, one script.

## License

[MIT](LICENSE)
