#!/usr/bin/env bash
# Check that the current repo is set up for devloop: <git repo root>/.devloop is a directory.
#
#   bash require-devloop.sh <skill-name>
#
# Prints exactly one line. The first word is the status, then a path:
#   ok <repo root>/.devloop
#   missing <repo root>/.devloop: <message>
#   not-a-directory <repo root>/.devloop: <message>
#   no-repo <working directory>: <message>
# Each message says what to run next, naming /devloop:init and /devloop:<skill-name>. Messages
# never contain ": ", so a caller recovers the path by stripping from the last ": ".
#
# All four are normal answers and exit 0: a skill runs this in a !`...` line, and any non-zero
# exit there aborts the whole skill before Claude sees it. Exit 2 is reserved for misuse
# (a bug in the calling skill), where aborting is right.
#
# Never creates anything and never runs git. The repo root is repo-root.sh's answer.
set -uo pipefail

if [ $# -ne 1 ] || [[ ! "$1" =~ ^[a-z0-9][a-z0-9-]{0,59}$ ]]; then
  echo "usage: bash require-devloop.sh <skill-name> (lowercase letters, digits, hyphens)"
  exit 2
fi
skill="$1"

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/repo-root.sh"
if [ ! -f "$repo_root" ]; then
  echo "usage: bash require-devloop.sh needs repo-root.sh beside it, and $repo_root is missing"
  exit 2
fi
root="$(bash "$repo_root")"

if [ -z "$root" ]; then
  echo "no-repo $(pwd -P): not inside a git repository, so there is no .devloop/ to use. Run /devloop:$skill from inside a repo that /devloop:init has set up."
elif [ -d "$root/.devloop" ]; then
  echo "ok $root/.devloop"
elif [ -e "$root/.devloop" ]; then
  echo "not-a-directory $root/.devloop: something other than a directory is in the way, so devloop can't use it. Move it out of the way, run /devloop:init, then /devloop:$skill again."
else
  echo "missing $root/.devloop: this repo is not set up for devloop. Run /devloop:init first, then /devloop:$skill again."
fi
exit 0
