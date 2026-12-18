#!/usr/bin/env bash
# Tests for repo-root.sh. Runs in temp dirs; never touches a real repo.
set -uo pipefail

SCRIPT="$(cd "$(dirname "$0")" && pwd)/repo-root.sh"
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

run() { # cwd. Sets out, rc.
  out="$(cd "$1" && PATH="$SANDBOX/fakebin:$PATH" bash "$SCRIPT" 2>&1)"; rc=$?
}

# 1. From a subdirectory: the nearest directory with a .git directory, exit 0.
new_sandbox; mkdir -p "$SANDBOX/repo/.git" "$SANDBOX/repo/src/deep"
run "$SANDBOX/repo/src/deep"
[ $rc -eq 0 ] && [ "$out" = "$SANDBOX/repo" ]; check "subdirectory: prints the root" $?
[ ! -e "$SANDBOX/git-was-called" ]; check "subdirectory: git never called" $?

# 2. Not inside a git repo: prints nothing, exit 1.
new_sandbox; mkdir -p "$SANDBOX/plain"
run "$SANDBOX/plain"
[ $rc -eq 1 ] && [ -z "$out" ]; check "no repo: exit 1, prints nothing" $?

# 3. Nearest repo wins: a nested repo is its own root.
new_sandbox; mkdir -p "$SANDBOX/outer/.git" "$SANDBOX/outer/inner/.git"
run "$SANDBOX/outer/inner"
[ "$out" = "$SANDBOX/outer/inner" ]; check "nested repo: the nearest root" $?

# 4. A .git file that names no common git dir (a submodule's, or unreadable): that directory.
new_sandbox; mkdir -p "$SANDBOX/wt"; echo "gitdir: /elsewhere" > "$SANDBOX/wt/.git"
run "$SANDBOX/wt"
[ $rc -eq 0 ] && [ "$out" = "$SANDBOX/wt" ]; check ".git file without commondir: that directory" $?

# 5. Linked worktree (.git file -> <main>/.git/worktrees/<name>, holding commondir): the main checkout.
new_worktree() { # Builds $SANDBOX/main (a .git dir) and $SANDBOX/wt linked to it; $1 = gitdir line value.
  mkdir -p "$SANDBOX/main/.git/worktrees/wt" "$SANDBOX/wt/sub"
  echo "../.." > "$SANDBOX/main/.git/worktrees/wt/commondir"
  echo "gitdir: $1" > "$SANDBOX/wt/.git"
}
new_sandbox; new_worktree "$SANDBOX/main/.git/worktrees/wt"
run "$SANDBOX/wt/sub"
[ $rc -eq 0 ] && [ "$out" = "$SANDBOX/main" ]; check "linked worktree: the main checkout" $?
[ ! -e "$SANDBOX/git-was-called" ]; check "linked worktree: git never called" $?

# 6. A relative gitdir is read relative to the worktree.
new_sandbox; new_worktree "../main/.git/worktrees/wt"
run "$SANDBOX/wt"
[ "$out" = "$SANDBOX/main" ]; check "linked worktree, relative gitdir: the main checkout" $?

# 7. An absolute commondir is followed too.
new_sandbox; new_worktree "$SANDBOX/main/.git/worktrees/wt"
echo "$SANDBOX/main/.git" > "$SANDBOX/main/.git/worktrees/wt/commondir"
run "$SANDBOX/wt"
[ "$out" = "$SANDBOX/main" ]; check "linked worktree, absolute commondir: the main checkout" $?

# 8. Submodule (.git file -> a git dir with no commondir): the submodule, not the superproject.
new_sandbox; mkdir -p "$SANDBOX/super/.git/modules/sub" "$SANDBOX/super/sub"
echo "gitdir: ../.git/modules/sub" > "$SANDBOX/super/sub/.git"
run "$SANDBOX/super/sub"
[ "$out" = "$SANDBOX/super/sub" ]; check "submodule: its own root" $?

# 9. Worktree of a bare repo (common dir not named .git, so no main checkout): the worktree.
new_sandbox; mkdir -p "$SANDBOX/bare.git/worktrees/wt" "$SANDBOX/wt"
echo "../.." > "$SANDBOX/bare.git/worktrees/wt/commondir"; echo "gitdir: $SANDBOX/bare.git/worktrees/wt" > "$SANDBOX/wt/.git"
run "$SANDBOX/wt"
[ "$out" = "$SANDBOX/wt" ]; check "bare-repo worktree: its own root" $?

# 10. Real git, when available: a worktree nested inside its main checkout resolves to the main checkout.
REAL_GIT="$(command -v git || true)"
if [ -n "$REAL_GIT" ]; then
  new_sandbox; mkdir -p "$SANDBOX/real"
  ( cd "$SANDBOX/real" && "$REAL_GIT" init -q \
    && "$REAL_GIT" -c user.name=t -c user.email=t@example.invalid commit -q --allow-empty -m x \
    && mkdir nested && "$REAL_GIT" worktree add -q nested/wt -b wt ) >/dev/null 2>&1
  run "$SANDBOX/real/nested/wt"
  [ "$out" = "$SANDBOX/real" ]; check "real git worktree nested in the main checkout: the main checkout" $?
else
  echo "skip - real git worktree (git not found)"
fi

echo
if [ $fails -eq 0 ]; then echo "all passed"; else echo "$fails failed"; exit 1; fi
