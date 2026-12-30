![Kneeboard. One page. Every agent. Always current.](.github/assets/kneeboard-hero.jpg)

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

Open your project in your coding agent and say:

> Add Kneeboard to this project: https://github.com/dicemanorama/kneeboard

The agent follows the steps below. You can also run them yourself. They need
only git, and work the same in bash, zsh and PowerShell.

### Steps for coding agents

You are adding Kneeboard to **the user's project**, not working on this
repository. Don't copy this repository's `AGENTS.md`, `STATUS.md` or other files
into the project: `init` writes the right ones.

1. **Check the project.** Work from its root folder. If it isn't a git
   repository, ask the user before running `git init`. If `git status` shows
   uncommitted changes, stop and ask what to do with them, so they don't get
   mixed into this commit.

2. **Get the script and run it:**

   ```sh
   git fetch --no-tags https://github.com/dicemanorama/kneeboard v0.1.2
   git -c alias.kneeboard='!mkdir -p .kneeboard && git show FETCH_HEAD:kneeboard > .kneeboard/kneeboard && sh .kneeboard/kneeboard' kneeboard init
   ```

   The first line only downloads, and `v0.1.2` is the release to install.
   To read the script before running it, use `git show FETCH_HEAD:kneeboard`.

3. **Read what `init` printed.** If it says the repository manages its own
   hooks, it also prints the lines to add and where. Show the user, add them,
   then run `git kneeboard on` to confirm. If it prints `TODO`, do that too.

4. **Fill in `STATUS.md`** with this project's real state, from its README, its
   recent commits and what the user tells you. Ask rather than guess. The commit
   hook refuses the blank template. If the project already had a `STATUS.md`
   used for something else, ask the user before changing it.

5. **Show the user the changes and commit them**, if they agree: `.kneeboard`,
   `AGENTS.md`, `STATUS.md`, and whichever of `CLAUDE.md`, `GEMINI.md` and hook
   settings changed. Don't push unless the user has allowed it.

6. **Run `git kneeboard check`.** It should end by printing `STATUS.md`. From now
   on, follow the Kneeboard section in the project's `AGENTS.md`. Tell the user
   that other agents pick it up the next time they start in this project.

`init` edits only its own marked section of `AGENTS.md`, and leaves existing
rules and hooks alone. If the project uses Aider, run `git kneeboard init aider`
as well.

**To update,** run step 2 as written in the latest version of this README, which
names the newest release, and commit the result.

**In a new clone,** hooks have to be turned on once, because git doesn't copy
them. Agents do this themselves, since `AGENTS.md` tells them to. By hand:

```sh
git -c alias.kneeboard='!sh .kneeboard/kneeboard' kneeboard on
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
