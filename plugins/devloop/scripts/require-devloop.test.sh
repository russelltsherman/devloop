#!/usr/bin/env bash
# Tests for require-devloop.sh. Runs in temp dirs; never touches a real repo or ~/.devloop.
set -uo pipefail

SCRIPT="$(cd "$(dirname "$0")" && pwd)/require-devloop.sh"
fails=0

check() { # description, condition-exit-code
  if [ "$2" -eq 0 ]; then echo "ok   - $1"; else echo "FAIL - $1"; fails=$((fails + 1)); fi
}

# A fake git that records any call, to prove the script never runs git.
new_sandbox() {
  SANDBOX="$(cd "$(mktemp -d)" && pwd -P)"
  mkdir -p "$SANDBOX/fakebin"
  printf '#!/bin/sh\ntouch "%s/git-was-called"\nexit 1\n' "$SANDBOX" > "$SANDBOX/fakebin/git"
  chmod +x "$SANDBOX/fakebin/git"
}

run() { # cwd, args... Sets out, rc.
  local cwd="$1"; shift
  out="$(cd "$cwd" && PATH="$SANDBOX/fakebin:$PATH" bash "$SCRIPT" "$@" 2>&1)"; rc=$?
}

lines() { printf '%s\n' "$out" | wc -l | tr -d ' '; }

# 1. Set-up repo, run from a subdirectory: ok with the root's .devloop, exit 0, one line.
new_sandbox; mkdir -p "$SANDBOX/repo/.git" "$SANDBOX/repo/.devloop" "$SANDBOX/repo/src/deep"
run "$SANDBOX/repo/src/deep" research
check "set up: exit 0" $rc
[ "$out" = "ok $SANDBOX/repo/.devloop" ]; check "set up: prints ok <root>/.devloop" $?
[ ! -e "$SANDBOX/git-was-called" ]; check "set up: git never called" $?

# 2. Repo without .devloop: "missing <path>: ..." naming /devloop:init and the skill, exit 0, nothing created.
new_sandbox; mkdir -p "$SANDBOX/repo/.git"
run "$SANDBOX/repo" research
check "no .devloop: exit 0 (a normal answer, so a skill's !-line doesn't abort)" $rc
case "$out" in "missing $SANDBOX/repo/.devloop: "*) true ;; *) false ;; esac; check "no .devloop: starts with 'missing <path>: '" $?
echo "$out" | grep -qF "/devloop:init" && echo "$out" | grep -qF "/devloop:research"; check "no .devloop: names /devloop:init and /devloop:research" $?
echo "$out" | grep -qF "$SANDBOX/repo/.devloop"; check "no .devloop: names the missing path" $?
[ "$(lines)" = 1 ]; check "no .devloop: one line" $?
[ ! -e "$SANDBOX/repo/.devloop" ]; check "no .devloop: .devloop not created" $?

# 3. .devloop is a file: error, file left alone.
new_sandbox; mkdir -p "$SANDBOX/repo/.git"; echo keep > "$SANDBOX/repo/.devloop"
run "$SANDBOX/repo" research
check "file .devloop: exit 0" $rc
case "$out" in "not-a-directory $SANDBOX/repo/.devloop: "*) true ;; *) false ;; esac; check "file .devloop: starts with 'not-a-directory <path>: '" $?
[ "$(cat "$SANDBOX/repo/.devloop")" = keep ]; check "file .devloop: file untouched" $?

# 4. Not inside a git repo: error, exit 0, nothing created.
new_sandbox; mkdir -p "$SANDBOX/plain"
run "$SANDBOX/plain" research
check "no repo: exit 0" $rc
case "$out" in "no-repo $SANDBOX/plain: "*"not inside a git repository"*) true ;; *) false ;; esac; check "no repo: starts with 'no-repo <cwd>: ', says not inside a git repository" $?
[ ! -e "$SANDBOX/plain/.devloop" ]; check "no repo: .devloop not created" $?

# 6b. A path containing ": " still splits cleanly at the last ": " (the message has none).
new_sandbox; mkdir -p "$SANDBOX/a: b/.git"
run "$SANDBOX/a: b" research
[ "${out%: *}" = "missing $SANDBOX/a: b/.devloop" ]; check "colon path: path recovered by stripping from the last ': '" $?

# 7. Usage errors exit 2 (a bug in the calling skill, so aborting it is right).
new_sandbox; mkdir -p "$SANDBOX/repo/.git" "$SANDBOX/repo/.devloop"
run "$SANDBOX/repo"
[ $rc -eq 2 ]; check "no skill name: exit 2" $?
run "$SANDBOX/repo" "Bad Name"
[ $rc -eq 2 ]; check "non-kebab skill name: exit 2" $?
run "$SANDBOX/repo" research extra
[ $rc -eq 2 ]; check "extra argument: exit 2" $?

# 8. Without repo-root.sh beside it: exit 2 naming it (a packaging bug, so aborting is right).
new_sandbox; mkdir -p "$SANDBOX/lone" "$SANDBOX/repo/.git"; cp "$SCRIPT" "$SANDBOX/lone/"
out="$(cd "$SANDBOX/repo" && bash "$SANDBOX/lone/require-devloop.sh" research 2>&1)"; rc=$?
[ $rc -eq 2 ] && echo "$out" | grep -qF "repo-root.sh"; check "no repo-root.sh: exit 2, names it" $?

echo
if [ $fails -eq 0 ]; then echo "all passed"; else echo "$fails failed"; exit 1; fi
