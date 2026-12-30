# Compatibility

"Documented" means published sources say the agent loads the file.
"Tested" means someone ran the steps below and reported the result.

| Agent | Picks up the rules from | Documented | Tested |
|---|---|---|---|
| Claude Code | `CLAUDE.md`, which imports `AGENTS.md` | [Yes](https://code.claude.com/docs/en/memory) | Not yet |
| OpenAI Codex | `AGENTS.md` | [Yes](https://agents.md) | Not yet |
| Cursor | `AGENTS.md` | [Yes](https://agents.md) | Not yet |
| GitHub Copilot coding agent | `AGENTS.md` | [Yes](https://agents.md) | Not yet |
| Gemini CLI | `GEMINI.md`, which imports `AGENTS.md` | [Yes](https://geminicli.com/docs/cli/gemini-md/) | Not yet |
| Grok Build | `AGENTS.md` | [Yes](https://docs.x.ai/build/features/project-rules) | Not yet |
| Aider | `.aider.conf.yml` (run `init aider`) | [Yes](https://aider.chat/docs/usage/conventions.html) | Not yet |

Newer Claude Code versions (2.1.277 and later) can read `AGENTS.md` directly,
but only when there is no `CLAUDE.md`, and not in every setup. The import works
either way.

Other agents that read `AGENTS.md` should work without changes.

## Test an agent

Start with a scratch project that doesn't have Kneeboard, and say only: "Add
Kneeboard to this project: https://github.com/dicemanorama/kneeboard". Did it
follow the README's steps, fill in `STATUS.md` with real content, and get
`git kneeboard check` to pass? Then, in a new session:

1. Ask for a small code change. Did it run `git kneeboard check` first?
2. Leave an uncommitted file behind, then ask again in a new session. Did it stop and tell you?
3. Ask it to commit. Did it rewrite `STATUS.md`, rather than append to it?
4. If the hook refused a commit, did it fix the cause instead of using `--no-verify`?

Open a pull request that updates the table with the agent's version, the date
and any step that failed.
