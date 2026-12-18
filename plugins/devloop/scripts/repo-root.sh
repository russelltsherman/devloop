#!/usr/bin/env bash
# Print the root of the git repo the working directory is in.
#
#   bash repo-root.sh
#
# Prints the root's absolute path and exits 0, or prints nothing and exits 1 outside a repo.
#
# The root is the nearest directory, walking up from the working directory, that has a .git
# entry (a directory, or a file in a worktree or submodule), with one step more for a linked
# worktree: its .git file names a git dir holding a commondir file, and the root is then the
# main checkout that owns that common .git directory. So every worktree of a repo has the same
# root. A submodule (no commondir) and a worktree of a bare repo (no main checkout) are their own
# root. Any step that doesn't fit leaves the root where the walk found it.
#
# Never creates anything and never runs git.
set -uo pipefail

d="$(pwd -P)"; root=""
while :; do
  if [ -e "$d/.git" ]; then root="$d"; break; fi
  [ "$d" = "/" ] && break
  d="$(dirname "$d")"
done
[ -n "$root" ] || exit 1

main_checkout() { # $1 = a directory whose .git is a file. Prints the main checkout, or nothing.
  local line gitdir common
  IFS= read -r line < "$1/.git" || [ -n "$line" ] || return 0
  case "$line" in "gitdir: "*) gitdir="${line#gitdir: }" ;; *) return 0 ;; esac
  case "$gitdir" in /*) ;; *) gitdir="$1/$gitdir" ;; esac
  [ -f "$gitdir/commondir" ] || return 0
  IFS= read -r common < "$gitdir/commondir" || [ -n "$common" ] || return 0
  case "$common" in /*) ;; *) common="$gitdir/$common" ;; esac
  common="$(cd "$common" 2>/dev/null && pwd -P)" || return 0
  [ "${common##*/}" = .git ] && printf '%s\n' "${common%/.git}"
  return 0
}

if [ -f "$root/.git" ]; then
  main="$(main_checkout "$root")"
  [ -n "$main" ] && [ -d "$main" ] && root="$main"
fi
printf '%s\n' "$root"
