#!/usr/bin/env bash
# Tests for save.sh. Runs in temp dirs with HOME overridden; never touches the real ~/.devloop.
set -uo pipefail

SCRIPT="$(cd "$(dirname "$0")" && pwd)/save.sh"
fails=0

check() { # description, condition-exit-code
  if [ "$2" -eq 0 ]; then echo "ok   - $1"; else echo "FAIL - $1"; fails=$((fails + 1)); fi
}

# A fake git that records any call, to prove save.sh never runs git.
new_sandbox() {
  SANDBOX="$(cd "$(mktemp -d)" && pwd -P)"
  export HOME="$SANDBOX/home"
  mkdir -p "$HOME" "$SANDBOX/fakebin"
  printf '#!/bin/sh\ntouch "%s/git-was-called"\nexit 1\n' "$SANDBOX" > "$SANDBOX/fakebin/git"
  chmod +x "$SANDBOX/fakebin/git"
}

new_repo() { # creates $SANDBOX/repo with a .git dir and some files
  REPO="$SANDBOX/repo"
  mkdir -p "$REPO/.git" "$REPO/src" "$REPO/.devloop/features/retry-backoff/tickets"
  echo x > "$REPO/src/retry.ts"
  echo x > "$REPO/README.md"
  echo x > "$REPO/.devloop/features/retry-backoff/SPEC.md"
  echo x > "$REPO/.devloop/features/retry-backoff/tickets/03-cap-max-delay.md"
}

run() { # cwd, mode, slug; document on stdin. Sets out, rc.
  local cwd="$1"; shift
  out="$(cd "$cwd" && PATH="$SANDBOX/fakebin:$PATH" bash "$SCRIPT" "$@" 2>&1)"; rc=$?
}

saved_file() { echo "$out" | sed -n 's/^saved //p'; }

# 1. Project handoff from a subdirectory: saved at the repo root's .devloop/handoffs, content unchanged.
new_sandbox; new_repo
doc='# Handoff
See `src/retry.ts` and .devloop/features/retry-backoff/SPEC.md.'
run "$REPO/src" project retry-cap <<<"$doc"
check "project: exit 0" $rc
f="$(saved_file)"
case "$f" in "$REPO/.devloop/handoffs/"*-retry-cap.md) true ;; *) false ;; esac; check "project: saved under repo .devloop/handoffs with slug" $?
[ -f "$f" ] && [ "$(cat "$f")" = "$doc" ]; check "project: content unchanged, relative paths kept" $?
[ ! -e "$SANDBOX/git-was-called" ]; check "project: git never called" $?
[ ! -e "$HOME/.devloop" ]; check "project: ~/.devloop not created" $?

# 1b. Linked worktree: a project handoff goes to the main checkout's .devloop/handoffs (the shared
#     check's answer), while a user handoff still expands paths against the worktree's own files.
new_worktree() { # $REPO is the main checkout; $WT a worktree of it with its own copy of the files.
  WT="$SANDBOX/wt"
  mkdir -p "$REPO/.git/worktrees/wt" "$WT/src" "$WT/.devloop"
  echo "../.." > "$REPO/.git/worktrees/wt/commondir"
  echo "gitdir: $REPO/.git/worktrees/wt" > "$WT/.git"
  echo x > "$WT/src/only-in-worktree.ts"
}
new_sandbox; new_repo; new_worktree
run "$WT/src" project wt-handoff <<<"# Handoff"
check "worktree project: exit 0" $rc
case "$(saved_file)" in "$REPO/.devloop/handoffs/"*-wt-handoff.md) true ;; *) false ;; esac; check "worktree project: saved under the main checkout's .devloop/handoffs" $?
[ ! -e "$WT/.devloop/handoffs" ]; check "worktree project: nothing written in the worktree" $?
[ ! -e "$SANDBOX/git-was-called" ]; check "worktree project: git never called" $?
mkdir -p "$HOME/.devloop"
run "$WT" user wt-user <<<"See src/only-in-worktree.ts for it."
check "worktree user: exit 0" $rc
grep -qF "$WT/src/only-in-worktree.ts" "$(saved_file)"; check "worktree user: relative path expanded against the worktree" $?

# 1c. A repo path containing ": " still saves in that repo (the shared check's ok line has no message).
new_sandbox; mkdir -p "$SANDBOX/a: b/.git" "$SANDBOX/a: b/.devloop"
run "$SANDBOX/a: b" project colon <<<"# Handoff"
case "$(saved_file)" in "$SANDBOX/a: b/.devloop/handoffs/"*-colon.md) true ;; *) false ;; esac; check "colon path: saved in that repo's .devloop/handoffs" $?

# 2. Project handoff, repo without .devloop: refused, nothing created.
new_sandbox; new_repo; rm -rf "$REPO/.devloop"
run "$REPO" project retry-cap <<<"# Handoff"
[ $rc -eq 4 ]; check "project no .devloop: exit 4" $?
[ ! -e "$REPO/.devloop" ]; check "project no .devloop: .devloop not created" $?
echo "$out" | grep -q "/devloop:init" && echo "$out" | grep -q "/devloop:handoff"; check "project no .devloop: names /devloop:init and /devloop:handoff" $?

# 3. Project handoff outside a git repo: refused.
new_sandbox; mkdir -p "$SANDBOX/plain"
run "$SANDBOX/plain" project retry-cap <<<"# Handoff"
[ $rc -eq 4 ]; check "project no repo: exit 4" $?
echo "$out" | grep -qi "not inside a git repository"; check "project no repo: says not inside a git repository" $?
[ -z "$(ls -A "$SANDBOX/plain")" ]; check "project no repo: nothing created" $?

# 4. User handoff without ~/.devloop: refused, ~/.devloop not created.
new_sandbox; new_repo
run "$REPO" user retry-cap <<<"# Handoff"
[ $rc -eq 4 ]; check "user no ~/.devloop: exit 4" $?
[ ! -e "$HOME/.devloop" ]; check "user no ~/.devloop: not created" $?
echo "$out" | grep -q "/devloop:init" && echo "$out" | grep -q "/devloop:handoff user"; check "user no ~/.devloop: names /devloop:init and /devloop:handoff user" $?
[ ! -e "$REPO/.devloop/handoffs" ]; check "user no ~/.devloop: no fallback to project" $?

# 5. ~/.devloop is a file: refused, file untouched.
new_sandbox; new_repo; echo data > "$HOME/.devloop"
run "$REPO" user retry-cap <<<"# Handoff"
[ $rc -eq 4 ]; check "user .devloop is a file: exit 4" $?
[ "$(cat "$HOME/.devloop")" = "data" ]; check "user .devloop is a file: file untouched" $?

# 6. User handoff in a repo: existing relative paths expanded everywhere; others untouched.
new_sandbox; new_repo; mkdir "$HOME/.devloop"
doc='# Handoff
Source repo: '"$REPO"'
Edit `src/retry.ts` and ./src/retry.ts, then read README.md.
Spec: `.devloop/features/retry-backoff/SPEC.md`. Tickets: .devloop/features/retry-backoff/tickets/
Already absolute: '"$REPO"'/src/retry.ts
Link: https://example.com/src/retry.ts
```
npm test src/retry.ts
```'
run "$REPO" user retry-cap <<<"$doc"
check "user expand: exit 0" $rc
f="$(saved_file)"
case "$f" in "$HOME/.devloop/handoffs/"*-retry-cap.md) true ;; *) false ;; esac; check "user expand: saved under ~/.devloop/handoffs" $?
c="$(cat "$f" 2>/dev/null)"
echo "$c" | grep -qF "Edit \`$REPO/src/retry.ts\` and $REPO/src/retry.ts, then read $REPO/README.md."; check "user expand: code span, ./ form, prose and trailing period handled" $?
echo "$c" | grep -qF "Spec: \`$REPO/.devloop/features/retry-backoff/SPEC.md\`. Tickets: $REPO/.devloop/features/retry-backoff/tickets/"; check "user expand: dotted dirs and trailing slash" $?
echo "$c" | grep -qxF "Already absolute: $REPO/src/retry.ts"; check "user expand: absolute path untouched" $?
echo "$c" | grep -qxF "Link: https://example.com/src/retry.ts"; check "user expand: URL untouched" $?
echo "$c" | grep -qxF "npm test $REPO/src/retry.ts"; check "user expand: inside fenced block" $?
echo "$out" | grep -qF "expanded: src/retry.ts -> $REPO/src/retry.ts"; check "user expand: reports expansions" $?
[ ! -e "$REPO/.devloop/handoffs" ]; check "user expand: nothing written in the repo" $?
[ ! -e "$SANDBOX/git-was-called" ]; check "user expand: git never called" $?

# 7. User handoff: relative references that can't be resolved are refused, with line numbers; nothing written.
new_sandbox; new_repo; mkdir "$HOME/.devloop"
doc='# Handoff
Ticket: `03-cap-max-delay.md`
Planned: `src/backoff.ts`
Home: `~/src/app/x.ts`'
run "$REPO" user retry-cap <<<"$doc"
[ $rc -eq 3 ]; check "user refuse: exit 3" $?
echo "$out" | grep -qF 'line 2: `03-cap-max-delay.md`'; check "user refuse: bare file name listed" $?
echo "$out" | grep -qF 'line 3: `src/backoff.ts`'; check "user refuse: nonexistent relative path listed" $?
echo "$out" | grep -qF 'line 4: `~/src/app/x.ts`'; check "user refuse: ~ path listed" $?
[ ! -e "$HOME/.devloop/handoffs" ]; check "user refuse: nothing written, handoffs/ not created" $?

# 8. User handoff: code spans that are not file paths are not refused.
new_sandbox; new_repo; mkdir "$HOME/.devloop"
run "$REPO" user retry-cap <<<'Run `npm test`, see `retry()`, `obj.prop`, `@types/node`, `v1.2.3`, `HEAD~1`, `--max-delay`, `2 ** i`.'
check "user non-paths: exit 0" $rc

# 9. User handoff outside a git repo: absolute paths saved; relative code-span paths refused.
new_sandbox; mkdir -p "$SANDBOX/plain" "$HOME/.devloop"
run "$SANDBOX/plain" user notes <<<"See \`$SANDBOX/plain/notes.md\`."
check "user no repo, absolute: exit 0" $rc
[ -f "$(saved_file)" ]; check "user no repo, absolute: saved" $?
run "$SANDBOX/plain" user notes <<<'See `notes/ideas.md`.'
[ $rc -eq 3 ]; check "user no repo, relative: refused" $?

# 10. Same slug twice: second file does not overwrite the first.
new_sandbox; new_repo
run "$REPO" project same <<<"first"; f1="$(saved_file)"
run "$REPO" project same <<<"second"; f2="$(saved_file)"
[ -n "$f1" ] && [ -n "$f2" ] && [ "$f1" != "$f2" ] && [ "$(cat "$f1")" = "first" ] && [ "$(cat "$f2")" = "second" ]; check "collision: both files kept" $?

# 11. Usage errors: exit 2, nothing written.
new_sandbox; new_repo; mkdir "$HOME/.devloop"
run "$REPO" global x <<<"doc";    [ $rc -eq 2 ]; check "usage: bad mode refused" $?
run "$REPO" user <<<"doc";        [ $rc -eq 2 ]; check "usage: missing slug refused" $?
run "$REPO" user ../escape <<<"doc"; [ $rc -eq 2 ]; check "usage: slug with path characters refused" $?
run "$REPO" user empty </dev/null; [ $rc -eq 2 ]; check "usage: empty document refused" $?
[ ! -e "$HOME/.devloop/handoffs" ] && [ ! -e "$REPO/.devloop/handoffs" ]; check "usage: nothing written" $?

echo
if [ $fails -eq 0 ]; then echo "all tests passed"; else echo "$fails test(s) failed"; exit 1; fi
