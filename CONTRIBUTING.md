# Contributing

The most useful contribution is a test report for an agent you use. The steps
are in [COMPATIBILITY.md](COMPATIBILITY.md).

For code changes:

1. Run `sh .kneeboard/kneeboard on` once in your clone.
2. Edit `kneeboard`, never `.kneeboard/kneeboard`. Then run `sh kneeboard init` to refresh the copy.
3. Add a test to `tests/run.sh` and run `sh tests/run.sh`.
4. Update `STATUS.md` in the same commit.

To release:

1. Change `VERSION` in `kneeboard` and the version in the README's install
   command together. The tests check that they match.
2. Merge, then tag that commit right away and push the tag:
   `git tag -a v1.2.3 -m v1.2.3 && git push origin v1.2.3`. The README's install
   command fails until the tag exists. Never move a published tag.

Ground rules: POSIX `sh` and git only, one script, and nothing that edits a
user's files outside Kneeboard's own section without saying so.
