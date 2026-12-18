#!/usr/bin/env bash
# Save a research note read from stdin.
#
#   bash save.sh <topic-slug> <<'DEVLOOP_RESEARCH_EOF'
#   ...note...
#   DEVLOOP_RESEARCH_EOF
#
# Writes <repo root>/.devloop/research/<topic-slug>.md, content unchanged, creating research/ if
# it is missing. When that name is taken it writes <topic-slug>-2.md, -3.md, ..., never
# overwriting a note. The .devloop path is the shared check's answer
# (plugins/devloop/scripts/require-devloop.sh).
#
# Prints one line: "saved <path>", or "error: ..." saying what to do next.
# Never creates .devloop itself and never runs git. Writes nothing unless every check passes.
# Exit: 0 saved, 2 usage or empty note, 4 .devloop missing or not a repo, 1 write failed.
set -uo pipefail

if [ $# -ne 1 ] || [[ ! "$1" =~ ^[a-z0-9][a-z0-9-]{0,59}$ ]]; then
  echo "error: usage: bash save.sh <topic-slug> < note (slug: lowercase letters, digits, hyphens). Nothing written."
  exit 2
fi
slug="$1"

note="$(cat; printf x)"; note="${note%x}"
if [[ ! "$note" =~ [^[:space:]] ]]; then
  echo "error: the note is empty. Nothing written."
  exit 2
fi

require="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../scripts" 2>/dev/null && pwd)/require-devloop.sh"
if [ ! -f "$require" ]; then
  echo "error: the shared check $require was not found. Nothing written."
  exit 4
fi
result="$(bash "$require" research)"
status="${result%% *}"; rest="${result#* }"
case "$status" in
  ok) base="$rest" ;;
  no-repo) echo "error: $(pwd -P) is not inside a git repository, so there is no .devloop/. Nothing written."; exit 4 ;;
  missing) echo "error: ${rest%: *} does not exist: devloop is not set up here. Run /devloop:init first, then /devloop:research again. Nothing written."; exit 4 ;;
  not-a-directory) echo "error: ${rest%: *} exists but is not a directory. Nothing written."; exit 4 ;;
  *) echo "error: the shared check gave an unexpected answer: $result. Nothing written."; exit 4 ;;
esac

dir="$base/research"
if [ ! -d "$dir" ] && ! mkdir "$dir" 2>/dev/null; then
  echo "error: could not create $dir. Nothing written."
  exit 1
fi

# noclobber makes each attempt an exclusive create, so a note is never overwritten, even by a
# save running at the same moment.
file="$dir/$slug.md"; n=2
until ( set -C; printf '%s' "$note" > "$file" ) 2>/dev/null; do
  if [ ! -e "$file" ]; then echo "error: could not write $file. Nothing written."; exit 1; fi
  file="$dir/$slug-$n.md"; n=$((n + 1))
done
echo "saved $file"
