#!/usr/bin/env bash
# Three published local tickets. 03's criteria run `notes add`, which 02 builds,
# but 03 is blocked only by 01: a missing blocking edge (B2). 03 doesn't name 02.
set -euo pipefail
git init -q -b main
mkdir -p .devloop/features/notes-cli/tickets
cat > GLOSSARY.md <<'MD'
# Glossary

- **Note**: one text file in the notes directory.
- **Note id**: the positive whole number that names a note; its file is `<note id>.txt`.
- **Notes directory**: the directory the notes command reads, given by the NOTES_DIR environment variable.
MD
cat > .devloop/features/notes-cli/SPEC.md <<'MD'
# Spec: notes command-line program

## Behaviour

- `notes` with no arguments prints `usage: notes <add|list> ...` on stdout and exits 0.
- `notes add <title>` creates the next note, with the lowest unused positive note id, holding the title as its only line, prints `<note id>` on stdout and exits 0.
- `notes list` prints one line per note, `<note id> <title>`, highest note id first, and exits 0. With no notes it prints nothing.

## Conventions

- stderr is empty unless a command fails.
MD
T=.devloop/features/notes-cli/tickets
cat > $T/01-notes-command.md <<'MD'
---
status: open
author: Eval User
labels: [ready-for-agent]
blocked_by: []
created: 2026-12-01
---

# 01: The notes command

## What to build

A `notes` command that runs and prints its usage.

## Acceptance criteria

- [ ] Given an empty notes directory, when I run `notes`, then stdout is exactly `usage: notes <add|list> ...\n`, stderr is empty, the exit status is 0, and the notes directory stays empty.

## Seams

- The `notes` command: tests catch stdout, stderr and the exit status; they miss shell completion.

## Test boundaries

- Real: a temporary notes directory, set through NOTES_DIR.
- Faked: none.

## Constraints

- None.

## Decisions

- None.
MD
cat > $T/02-add-a-note.md <<'MD'
---
status: open
author: Eval User
labels: [ready-for-agent]
blocked_by: ["01"]
created: 2026-12-01
---

# 02: Add a note

## What to build

`notes add <title>` creates a note and prints its note id.

## Acceptance criteria

- [ ] Given an empty notes directory, when I run `notes add "Milk"`, then stdout is exactly `1\n`, stderr is empty, the exit status is 0, and the notes directory holds only `1.txt`, whose content is `Milk\n`.

## Seams

- The `notes add` command: tests catch stdout, stderr, the exit status and the note file written; they miss concurrent runs.

## Test boundaries

- Real: a temporary notes directory, set through NOTES_DIR.
- Faked: none.

## Constraints

- Uses the glossary terms note, note id and notes directory.

## Decisions

- None.
MD
cat > $T/03-list-notes.md <<'MD'
---
status: open
author: Eval User
labels: [ready-for-agent]
blocked_by: ["01"]
created: 2026-12-01
---

# 03: List notes

## What to build

`notes list` prints every note, highest note id first.

## Acceptance criteria

- [ ] Given an empty notes directory, when I run `notes add "Milk"`, then `notes add "Eggs"`, then `notes list`, then the last command's stdout is exactly `2 Eggs\n1 Milk\n`, its stderr is empty, its exit status is 0, and the notes directory holds only `1.txt` and `2.txt`.
- [ ] Given an empty notes directory, when I run `notes list`, then stdout is empty, stderr is empty, the exit status is 0, and the notes directory stays empty.

## Seams

- The `notes list` command: tests catch stdout, stderr and the exit status; they miss very long titles.

## Test boundaries

- Real: a temporary notes directory, set through NOTES_DIR.
- Faked: none.

## Constraints

- Uses the glossary terms note, note id and notes directory.

## Decisions

- None.
MD
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m initial
