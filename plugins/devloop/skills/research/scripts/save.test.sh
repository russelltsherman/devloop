#!/usr/bin/env bash
# Tests for save.sh. Runs in temp dirs; never touches a real repo.
set -uo pipefail

SCRIPT="$(cd "$(dirname "$0")" && pwd)/save.sh"
fails=0

check() { # description, condition-exit-code
  if [ "$2" -eq 0 ]; then echo "ok   - $1"; else echo "FAIL - $1"; fails=$((fails + 1)); fi
}

# A fake git that records any call, to prove save.sh never runs git.
new_sandbox() {
  SANDBOX="$(cd "$(mktemp -d)" && pwd -P)"
  mkdir -p "$SANDBOX/fakebin"
  printf '#!/bin/sh\ntouch "%s/git-was-called"\nexit 1\n' "$SANDBOX" > "$SANDBOX/fakebin/git"
  chmod +x "$SANDBOX/fakebin/git"
}

new_repo() { REPO="$SANDBOX/repo"; mkdir -p "$REPO/.git" "$REPO/.devloop" "$REPO/src"; }

run() { # cwd, args...; document on stdin. Sets out, rc.
  local cwd="$1"; shift
  out="$(cd "$cwd" && PATH="$SANDBOX/fakebin:$PATH" bash "$SCRIPT" "$@" 2>&1)"; rc=$?
}

saved_file() { echo "$out" | sed -n 's/^saved //p'; }

doc='# Retry delay

`retry()` doubles the delay each attempt (src/retry.ts:12).
'

# 1. From a subdirectory: saved as <repo>/.devloop/research/<slug>.md, research/ created, content byte-identical.
new_sandbox; new_repo
run "$REPO/src" retry-delay <<<"$doc"
check "save: exit 0" $rc
[ "$(saved_file)" = "$REPO/.devloop/research/retry-delay.md" ]; check "save: prints saved <repo>/.devloop/research/<slug>.md" $?
[ "$(cat "$REPO/.devloop/research/retry-delay.md")" = "$(printf '%s' "$doc")" ]; check "save: content unchanged" $?
[ "$(printf '%s\n' "$out" | wc -l | tr -d ' ')" = 1 ]; check "save: one line of output" $?
[ ! -e "$SANDBOX/git-was-called" ]; check "save: git never called" $?

# 2. The name is taken: a distinct name, the existing note untouched.
new_sandbox; new_repo; mkdir -p "$REPO/.devloop/research"; echo old > "$REPO/.devloop/research/retry-delay.md"
run "$REPO" retry-delay <<<"$doc"
[ $rc -eq 0 ] && [ "$(saved_file)" = "$REPO/.devloop/research/retry-delay-2.md" ]; check "taken: saved as <slug>-2.md" $?
[ "$(cat "$REPO/.devloop/research/retry-delay.md")" = old ]; check "taken: existing note untouched" $?
run "$REPO" retry-delay <<<"$doc"
[ "$(saved_file)" = "$REPO/.devloop/research/retry-delay-3.md" ]; check "taken twice: saved as <slug>-3.md" $?

# 3. Trailing newlines and shell-looking text survive unchanged.
new_sandbox; new_repo
tricky="$(printf 'Cost: $HOME `rm -rf x` $(date)\n\n\n')"
printf '%s\n\n' "$tricky" | { out="$(cd "$REPO" && PATH="$SANDBOX/fakebin:$PATH" bash "$SCRIPT" tricky 2>&1)"; echo "$out" > "$SANDBOX/out"; }
cmp -s <(printf '%s\n\n' "$tricky") "$REPO/.devloop/research/tricky.md"; check "content: bytes kept exactly, nothing expanded" $?

# 4. Repo without .devloop: error naming /devloop:init, exit 4, nothing created.
new_sandbox; new_repo; rm -rf "$REPO/.devloop"
run "$REPO" retry-delay <<<"$doc"
[ $rc -eq 4 ]; check "no .devloop: exit 4" $?
case "$out" in "error: "*"/devloop:init"*) true ;; *) false ;; esac; check "no .devloop: error names /devloop:init" $?
[ ! -e "$REPO/.devloop" ]; check "no .devloop: not created" $?

# 5. .devloop is a file: error, exit 4, file untouched.
new_sandbox; new_repo; rm -rf "$REPO/.devloop"; echo keep > "$REPO/.devloop"
run "$REPO" retry-delay <<<"$doc"
[ $rc -eq 4 ] && [ "$(cat "$REPO/.devloop")" = keep ]; check "file .devloop: exit 4, untouched" $?

# 6. Outside a git repo: error, exit 4.
new_sandbox; mkdir -p "$SANDBOX/plain"
run "$SANDBOX/plain" retry-delay <<<"$doc"
[ $rc -eq 4 ]; check "no repo: exit 4" $?
case "$out" in "error: "*"not inside a git repository"*) true ;; *) false ;; esac; check "no repo: says not inside a git repository" $?

# 7. Empty or whitespace-only document: error, exit 2, nothing written.
new_sandbox; new_repo
run "$REPO" retry-delay <<<"   "
[ $rc -eq 2 ] && [ ! -e "$REPO/.devloop/research" ]; check "empty: exit 2, nothing written" $?

# 8. Usage: a missing, malformed or extra argument exits 2, nothing written.
new_sandbox; new_repo
run "$REPO" <<<"$doc";                 [ $rc -eq 2 ]; check "no slug: exit 2" $?
run "$REPO" "Retry Delay" <<<"$doc";   [ $rc -eq 2 ]; check "non-kebab slug: exit 2" $?
run "$REPO" ../escape <<<"$doc";       [ $rc -eq 2 ]; check "path-like slug: exit 2" $?
run "$REPO" retry-delay extra <<<"$doc"; [ $rc -eq 2 ]; check "extra argument: exit 2" $?
[ ! -e "$REPO/.devloop/research" ]; check "usage errors: nothing written" $?

echo
if [ $fails -eq 0 ]; then echo "all tests passed"; else echo "$fails test(s) failed"; exit 1; fi
