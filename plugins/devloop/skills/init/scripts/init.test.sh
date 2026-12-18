#!/usr/bin/env bash
# Tests for init.sh. Runs in a temp dir with HOME overridden; never touches the real ~/.devloop.
set -uo pipefail

SCRIPT="$(cd "$(dirname "$0")" && pwd)/init.sh"
fails=0

check() { # description, condition-exit-code
  if [ "$2" -eq 0 ]; then echo "ok   - $1"; else echo "FAIL - $1"; fails=$((fails + 1)); fi
}

new_sandbox() {
  SANDBOX="$(mktemp -d)"
  export HOME="$SANDBOX/home"
  mkdir -p "$HOME"
}

# 1. Fresh home + fresh repo: both created.
new_sandbox
mkdir -p "$SANDBOX/repo/sub" && git -C "$SANDBOX/repo" init -q
out="$(cd "$SANDBOX/repo/sub" && "$SCRIPT")"; rc=$?
check "fresh: exit 0" $rc
[ -d "$HOME/.devloop" ]; check "fresh: ~/.devloop created" $?
[ -d "$SANDBOX/repo/.devloop" ]; check "fresh: .devloop created at repo root, not cwd" $?
[ ! -e "$SANDBOX/repo/sub/.devloop" ]; check "fresh: nothing created in subdirectory" $?
echo "$out" | grep -q "^home: created $HOME/.devloop$"; check "fresh: reports home created" $?
echo "$out" | grep -q "^project: created $(cd "$SANDBOX/repo" && pwd -P)/.devloop$"; check "fresh: reports project created" $?
[ -f "$SANDBOX/repo/.devloop/.gitkeep" ] && [ ! -s "$SANDBOX/repo/.devloop/.gitkeep" ]; check "fresh: empty .devloop/.gitkeep created" $?
[ ! -e "$HOME/.devloop/.gitkeep" ]; check "fresh: no .gitkeep in ~/.devloop" $?

# 2. Rerun: both already exist, contents untouched.
touch "$HOME/.devloop/keep" "$SANDBOX/repo/.devloop/keep"
out="$(cd "$SANDBOX/repo" && "$SCRIPT")"; rc=$?
check "rerun: exit 0" $rc
echo "$out" | grep -q "^home: exists " ; check "rerun: reports home exists" $?
echo "$out" | grep -q "^project: exists "; check "rerun: reports project exists" $?
[ -f "$HOME/.devloop/keep" ] && [ -f "$SANDBOX/repo/.devloop/keep" ]; check "rerun: existing contents kept" $?

# 2b. Existing .devloop without .gitkeep gets one; an existing .gitkeep is left as it is.
rm "$SANDBOX/repo/.devloop/.gitkeep"
(cd "$SANDBOX/repo" && "$SCRIPT" >/dev/null)
[ -f "$SANDBOX/repo/.devloop/.gitkeep" ]; check "rerun: missing .gitkeep added to existing .devloop" $?
echo mine > "$SANDBOX/repo/.devloop/.gitkeep"
(cd "$SANDBOX/repo" && "$SCRIPT" >/dev/null)
[ "$(cat "$SANDBOX/repo/.devloop/.gitkeep")" = mine ]; check "rerun: existing .gitkeep untouched" $?

# 3. Outside a git repo: home handled, project skipped, nothing created in cwd.
new_sandbox
mkdir -p "$SANDBOX/plain"
out="$(cd "$SANDBOX/plain" && GIT_CEILING_DIRECTORIES="$SANDBOX" "$SCRIPT")"; rc=$?
check "no repo: exit 0" $rc
[ -d "$HOME/.devloop" ]; check "no repo: ~/.devloop created" $?
[ ! -e "$SANDBOX/plain/.devloop" ]; check "no repo: nothing created in cwd" $?
echo "$out" | grep -q "^project: skipped .* is not inside a git repository; run /devloop:init from inside one to create it$"; check "no repo: reports project skipped with next step" $?

# 4. A file (not a directory) in the way: error, file left alone.
new_sandbox
echo data > "$HOME/.devloop"
mkdir -p "$SANDBOX/repo" && git -C "$SANDBOX/repo" init -q
out="$(cd "$SANDBOX/repo" && "$SCRIPT" 2>&1)"; rc=$?
check "file in way: exit 0 (a reported error, so the skill's !-line doesn't abort)" $rc
[ "$(cat "$HOME/.devloop")" = "data" ]; check "file in way: file untouched" $?
echo "$out" | grep -q "^home: error "; check "file in way: reports home error" $?
[ -d "$SANDBOX/repo/.devloop" ]; check "file in way: project still handled" $?

# 5. init finds the repo root through require-devloop.sh and never runs git, even when git would fail.
new_sandbox
mkdir -p "$SANDBOX/fakebin" "$SANDBOX/repo/.git" "$SANDBOX/repo/sub"
printf '#!/bin/sh\ntouch "%s/git-was-called"\nexit 128\n' "$SANDBOX" > "$SANDBOX/fakebin/git"
chmod +x "$SANDBOX/fakebin/git"
out="$(cd "$SANDBOX/repo/sub" && PATH="$SANDBOX/fakebin:$PATH" "$SCRIPT" 2>&1)"; rc=$?
check "no git: exit 0" $rc
[ ! -e "$SANDBOX/git-was-called" ]; check "no git: git never called" $?
echo "$out" | grep -q "^project: created $(cd "$SANDBOX/repo" && pwd -P)/.devloop$"; check "no git: project created at repo root" $?

# 6. .git is a file (worktree or submodule): that directory is the root.
new_sandbox
mkdir -p "$SANDBOX/wt"; echo "gitdir: /elsewhere" > "$SANDBOX/wt/.git"
out="$(cd "$SANDBOX/wt" && "$SCRIPT" 2>&1)"; rc=$?
check "worktree: exit 0" $rc
[ -d "$SANDBOX/wt/.devloop" ]; check "worktree: .devloop created next to the .git file" $?

# 7. A file named .devloop at the repo root: project error, file left alone, home still handled.
new_sandbox
mkdir -p "$SANDBOX/repo/.git"; echo data > "$SANDBOX/repo/.devloop"
out="$(cd "$SANDBOX/repo" && "$SCRIPT" 2>&1)"; rc=$?
check "project file in way: exit 0" $rc
echo "$out" | grep -q "^project: error $(cd "$SANDBOX/repo" && pwd -P)/.devloop exists but is not a directory; left it alone$"; check "project file in way: reports error" $?
[ "$(cat "$SANDBOX/repo/.devloop")" = data ]; check "project file in way: file untouched" $?
! echo "$out" | grep -q gitkeep; check "project file in way: no .gitkeep line" $?
[ -d "$HOME/.devloop" ]; check "project file in way: home still handled" $?


echo
if [ $fails -eq 0 ]; then echo "all tests passed"; else echo "$fails test(s) failed"; exit 1; fi
