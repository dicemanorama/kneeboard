# Contributing

The most useful contribution is a test report for an agent you use. The steps
are in [COMPATIBILITY.md](COMPATIBILITY.md).

For code changes:

1. Run `sh .kneeboard/kneeboard on` once in your clone.
2. Edit `kneeboard`, never `.kneeboard/kneeboard`. Then run `sh kneeboard init` to refresh the copy.
3. Add a test to `tests/run.sh` and run `sh tests/run.sh`.
4. Update `STATUS.md` in the same commit.

Ground rules: POSIX `sh` and git only, one script, and nothing that edits a
user's files outside Kneeboard's own section without saying so.
