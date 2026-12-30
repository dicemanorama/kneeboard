#!/bin/sh
# shellcheck disable=SC2164,SC2103
# Runs every test in throwaway repositories. Usage: sh tests/run.sh
set -u

KB=$(cd "$(dirname "$0")/.." && pwd)/kneeboard
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT
export GIT_CONFIG_GLOBAL="$W/gitconfig" GIT_CONFIG_NOSYSTEM=1
git config --global user.name test
git config --global user.email test@example.com
git config --global init.defaultBranch main
git config --global core.autocrlf false
git config --global core.safecrlf false
pass=0
fail=0
ok() { d=$1; shift; if "$@" >"$W/out" 2>&1; then pass=$((pass + 1)); else fail=$((fail + 1)); echo "FAIL: $d"; cat "$W/out"; fi; }
no() { d=$1; shift; if "$@" >"$W/out" 2>&1; then fail=$((fail + 1)); echo "FAIL (should have been refused): $d"; cat "$W/out"; else pass=$((pass + 1)); fi; }
said() { if grep -qF -- "$1" "$W/out"; then pass=$((pass + 1)); else fail=$((fail + 1)); echo "FAIL: output lacks: $1"; cat "$W/out"; fi; }
fill() { sed "s/^What works.*/Building it./" STATUS.md > "$W/s" && cat "$W/s" > STATUS.md; }
fresh() { mkdir "$W/$1" && cd "$W/$1" && git init -q; }

# Install
fresh a
ok "init" sh "$KB" init
ok "AGENTS.md has block" grep -q 'kneeboard:begin' AGENTS.md
ok "CLAUDE.md import" grep -qx '@AGENTS.md' CLAUDE.md
ok "GEMINI.md import" grep -qx '@./AGENTS.md' GEMINI.md
git add -A
no "blank template" git commit -qm init
said "blank template"
fill; git add -A
ok "first commit" git commit -qm init
ok "init again" sh "$KB" init
ok "init is idempotent" test -z "$(git status --porcelain)"
no "unknown agent" sh "$KB" init nope

# Commit hook
echo x > a.txt; git add a.txt
no "code without status" git commit -qm x
said "but not STATUS.md"
echo "- more" >> STATUS.md; git add STATUS.md
ok "code with status" git commit -qm x
echo hi > README.md; git add README.md
ok "docs only" git commit -qm docs
i=0; while [ $i -lt 90 ]; do echo l; i=$((i + 1)); done >> STATUS.md
echo y > a.txt; git add -A
no "status too long" git commit -qm long
said "the limit is 80"
git reset -q --hard
printf '\n\n' > STATUS.md; git add -A; no "blank status" git commit -qm blank
said "is empty"
printf '# Status\n\n## Now\n' > STATUS.md; git add -A; no "headings only" git commit -qm heads
git reset -q --hard
git rm -q STATUS.md; no "status deleted" git commit -qm del
git reset -q --hard
echo k > .env; echo "- e" >> STATUS.md; git add -f .env STATUS.md
no "secret file" git commit -qm env
said "looks like a secret"
git reset -q --hard
printf -- '-----BEGIN PRIVATE KEY-----\n' > my.pem; echo "- e" >> STATUS.md; git add -A
no "private key in .pem" git commit -qm pem
said "looks like a secret"
git reset -q --hard
echo k > .env.example; printf -- '-----BEGIN CERTIFICATE-----\n' > ca.pem; echo "- e" >> STATUS.md; git add -A
ok "example env and certificate" git commit -qm env
echo z > "sp ace.txt"; git add -A
no "name with space" git commit -qm sp
git reset -q --hard
git mv a.txt b.txt; no "rename needs status" git commit -qm mv
git reset -q --hard
mkdir -p sub; cd sub; echo z > c.txt; git add c.txt
no "from a subfolder" git commit -qm sub
ok "alias from a subfolder" git kneeboard version
cd ..; git reset -q --hard

# Amending (an old author date, because fresh ones are treated as new commits)
old='2020-01-01T00:00:00Z'
echo m > m.txt; echo "- m" >> STATUS.md; git add -A; git commit -qm m --date="$old"
echo m2 > m.txt; git add -A
ok "amend after a status update" git commit -q --amend --no-edit
echo m3 > m.txt; git add -A; no "new commit after an amend" git commit -qm m3
git checkout -q HEAD^ -- STATUS.md
no "amend that drops the status update" git commit -q --amend --no-edit
git reset -q --hard
echo doc >> README.md; git add -A; git commit -qm doc --date="$old"
echo m4 > m.txt; git add -A; no "amend code into a docs commit" git commit -q --amend --no-edit
git reset -q --hard

# Merges
git switch -qc one; echo 1 > one.txt; echo "- one" >> STATUS.md; git add -A; git commit -qm one
git switch -q -; git switch -qc two; echo 2 > two.txt; echo "- two" >> STATUS.md; git add -A; git commit -qm two
git merge -q one >/dev/null 2>&1
git add -A; no "conflict markers in a merge" git commit -qm merge
said "conflict markers"
grep -v -e '^<<<<<<< ' -e '^=======$' -e '^>>>>>>> ' STATUS.md > "$W/s"; cat "$W/s" > STATUS.md
echo k > .env; git add -f -A; no "secret in a merge" git commit -qm merge
said "looks like a secret"
git rm -qf --cached .env; rm .env; git add -A
ok "resolved merge" git commit -qm merge
printf '<<<<<<< HEAD\na\n=======\nb\n>>>>>>> one\n' > STATUS.md; git add -A; git commit -qnm markers
no "ci catches conflict markers" sh .kneeboard/kneeboard ci main
git switch -q main; git branch -qD one two

# Preflight with a remote and two clones
git init -q --bare "$W/r.git"; git remote add origin "$W/r.git"; git push -qu origin main
ok "clean check" git kneeboard check
said "up to date"
echo q > dirty.txt; no "dirty check" git kneeboard check
said "uncommitted changes"
rm dirty.txt
git -c core.autocrlf=true clone -q "$W/r.git" "$W/b"; cd "$W/b"; git config core.autocrlf true
no "check before on" sh .kneeboard/kneeboard check
said "commit hook is off"
ok "on, with CRLF checkout" sh .kneeboard/kneeboard on
ok "check after on" git kneeboard check
echo b > b.txt; git add b.txt; no "hook in clone" git commit -qm b
echo "- b" >> STATUS.md; git add -A; git commit -qm "from b" 2>/dev/null; git push -q
cd "$W/a"; ok "check pulls" git kneeboard check
said "pulled 1 new"
said "from b"
git switch -qc local; ok "current unpushed branch" git kneeboard check
cp "$W/out" "$W/prev"; no "no needless warning" grep WARN "$W/prev"
git switch -q main
echo 1 > c.txt; echo "- a" >> STATUS.md; git add -A; git commit -qm a1; git push -q
cd "$W/b"; git switch -qc stale; ok "stale unpushed branch" git kneeboard check
said "stale is missing 1 commit(s) from origin/main"
git switch -q main; echo 2 > d.txt; echo "- b2" >> STATUS.md; git add -A; git commit -qm b2 2>/dev/null
no "diverged" git kneeboard check
said "diverged"
cd "$W/a"
git worktree add -q -b feat "$W/wt"; cd "$W/wt"
echo w > w.txt; git add w.txt; no "hook in worktree" git commit -qm w
no "ci bad base" sh .kneeboard/kneeboard ci nope
ok "ci no change" sh .kneeboard/kneeboard ci main
git commit -qnm "bypassed"
no "ci catches --no-verify" sh .kneeboard/kneeboard ci main
echo "- w" >> STATUS.md; git add -A; git commit -qm w
ok "ci passes" sh .kneeboard/kneeboard ci main
git push -qu origin feat; cd "$W/a"
ok "check lists branches" git kneeboard check
said "origin/feat"
mv "$W/r.git" "$W/gone.git"
no "remote unreachable" git kneeboard check
said "could not reach the remote"

# Existing files and hooks survive
fresh c
printf '# Mine\nkeep-top\n' > AGENTS.md; printf 'my rules\n' > CLAUDE.md; echo 'read: X.md' > .aider.conf.yml
printf '#!/bin/sh\nexit 0\n' > .git/hooks/pre-commit; chmod +x .git/hooks/pre-commit
ok "init on existing" sh "$KB" init claude aider
said "already manages its own hooks"
said "TODO"
ok "hook untouched" sh -c '! grep -q kneeboard .git/hooks/pre-commit'
ok "rules kept" grep -q 'my rules' CLAUDE.md
echo keep-bottom >> AGENTS.md
sed 's/Never force-push/OLD TEXT/' AGENTS.md > t && cat t > AGENTS.md && rm t
ok "update" sh "$KB" init claude
ok "block refreshed" sh -c '! grep -q "OLD TEXT" AGENTS.md'
ok "text around block kept" sh -c 'grep -q keep-top AGENTS.md && grep -q keep-bottom AGENTS.md'
ok "one block only" test "$(grep -c kneeboard:begin AGENTS.md)" = 1
printf '#!/bin/sh\n# sh .kneeboard/kneeboard hook || exit 1\n' > .git/hooks/pre-commit
no "commented-out hook line is not active" git kneeboard check
said "commit hook is off"
# The #! line matters: without it, Windows doesn't treat the hook as executable.
printf '#!/bin/sh\nsh .kneeboard/kneeboard hook || exit 1\n' > .git/hooks/pre-commit
ok "manual hook line is recognised" sh .kneeboard/kneeboard on
said "already active"
grep -v 'kneeboard:end' AGENTS.md > t && cat t > AGENTS.md && rm t
no "broken markers refused" sh "$KB" init

# Hook managers: point at the file they build hooks from, and recognise it there
fresh husky
mkdir -p .husky/_; printf '#!/bin/sh\nsh -e .husky/pre-commit\n' > .husky/_/pre-commit; chmod +x .husky/_/pre-commit
echo 'true' > .husky/pre-commit; git config core.hooksPath .husky/_
ok "init with husky" sh "$KB" init
said "Add this line to .husky/pre-commit"
no "husky without the line" git kneeboard check
said "commit hook is off"
echo '# sh .kneeboard/kneeboard hook || exit 1' >> .husky/pre-commit
no "husky with the line commented out" git kneeboard check
said "commit hook is off"
echo 'sh .kneeboard/kneeboard hook || exit 1' >> .husky/pre-commit
ok "husky with the line" git kneeboard on
said "already active"
git add -A; no "husky runs the hook" git commit -qm init
said "blank template"
fresh precommit
printf '#!/bin/sh\n# File generated by pre-commit: https://pre-commit.com\n' > .git/hooks/pre-commit; chmod +x .git/hooks/pre-commit
echo 'repos:' > .pre-commit-config.yaml
ok "init with pre-commit" sh "$KB" init
said "in .pre-commit-config.yaml"
entry='  - repo: local
    hooks:
      - id: kneeboard
        name: kneeboard
        entry: sh .kneeboard/kneeboard hook
        language: system'
printf '%s\n' "$entry" | sed 's/^/  # /' >> .pre-commit-config.yaml
no "pre-commit with the entry commented out" git kneeboard check
said "commit hook is off"
printf '%s\n' "$entry" >> .pre-commit-config.yaml
ok "pre-commit with the entry" git kneeboard on
said "already active"

# The README's install steps, exactly as written but fetching this copy
# The commit after the tag must not be installed.
tag=v$(sh "$KB" version)
fresh src; cp "$KB" kneeboard; git add -A; git commit -qm src; git tag -a "$tag" -m "$tag"
echo '# unreleased' >> kneeboard; git commit -qam unreleased
grep -e '^   git fetch ' -e '^   git -c alias' "$(dirname "$KB")/README.md" |
  sed "s|https://github.com/dicemanorama/kneeboard|\"$W/src\"|" > "$W/install.sh"
ok "README has both install commands" test "$(grep -c . "$W/install.sh")" = 2
ok "README installs this version's tag" grep -q "^   git fetch .* $tag\$" "$W/install.sh"
fresh "my project"; mkdir deep; echo x > deep/x; git add -A; git commit -qm start; cd deep
ok "README install, from a subfolder" sh -e "$W/install.sh"
cd ..
ok "installed at the root" cmp "$KB" .kneeboard/kneeboard
fill; git add -A; ok "commit the install" git commit -qm kneeboard
ok "check after install" git kneeboard check
said "Building it."
ok "README update" sh -e "$W/install.sh"
ok "update changes nothing" test -z "$(git status --porcelain)"
git clone -q . "$W/clone2"; cd "$W/clone2"
# shellcheck disable=SC2016 # the backticks are Markdown, not a command
sed -n 's/^   `\(git -c alias.*\)`$/\1/p' AGENTS.md > "$W/on.sh"
ok "AGENTS.md has the turn-on command" test -s "$W/on.sh"
ok "turn on in a new clone" sh -e "$W/on.sh"
ok "check in a new clone" git kneeboard check

# This repo uses itself
ok "vendored copy matches" cmp "$KB" "$(dirname "$KB")/.kneeboard/kneeboard"

echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
