#!/usr/bin/env bash
# Ensure the devloop directories exist: ~/.devloop and <git repo root>/.devloop, and that
# <git repo root>/.devloop/.gitkeep exists so the directory survives a commit and clone.
# Prints one line per location: "<label>: created|exists|skipped|error <detail>".
# Never removes or modifies anything that is already there.
#
# Always exits 0, errors included: every outcome is reported as a line. The init skill runs
# this in a !`...` line, and a non-zero exit there aborts the skill before Claude sees it.
set -uo pipefail

ensure_dir() { # label, path
  local label="$1" path="$2"
  if [ -d "$path" ]; then
    echo "$label: exists $path"
  elif [ -e "$path" ]; then
    echo "$label: error $path exists but is not a directory; left it alone"
  elif mkdir "$path" 2>/dev/null; then
    echo "$label: created $path"
  else
    echo "$label: error could not create $path"
  fi
}

ensure_gitkeep() { # devloop dir: add an empty .gitkeep if missing, so .devloop/ survives a commit and clone
  local keep="$1/.gitkeep"
  [ -e "$keep" ] || : > "$keep" 2>/dev/null || echo "project: error could not create $keep"
}

if [ -z "${HOME:-}" ]; then
  echo "home: error HOME is not set"
else
  ensure_dir home "$HOME/.devloop"
fi

# The project check is require-devloop.sh, shared with the skills that need .devloop. It finds
# the repo root with repo-root.sh (no git needed) and never creates anything; init
# creates the directory only when that check says it is missing.
require="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../scripts" 2>/dev/null && pwd)/require-devloop.sh"
if [ ! -f "$require" ]; then
  echo "project: error the shared check $require was not found, so the project directory was not checked"
else
  result="$(bash "$require" init)"
  status="${result%% *}"; rest="${result#* }"; path="${rest%: *}"
  case "$status" in
    ok)              echo "project: exists $rest"; ensure_gitkeep "$rest" ;;
    missing)         ensure_dir project "$path"; [ -d "$path" ] && ensure_gitkeep "$path" ;;
    not-a-directory) echo "project: error $path exists but is not a directory; left it alone" ;;
    no-repo)         echo "project: skipped $path is not inside a git repository; run /devloop:init from inside one to create it" ;;
    *)               echo "project: error the shared check gave an unexpected answer: $result" ;;
  esac
fi

exit 0
