#!/usr/bin/env bash
# A local ticket and its spec, with one planted finding per informed check:
# B1 "Created 2026-1-5" where the spec says dates print as date.isoformat() (2026-01-05; shown only by running it);
# B3 unknown note id exits 1, the spec says 2;
# B4 a --raw criterion the spec never mentions (the writer chose it);
# D  "notes show abc" exits 2 "and prints an error": the spec decides the exact message (the blind lens also sees a C2; D must win).
# Implementer-level line: "How the note file is read and parsed is up to the implementer." must not be a finding.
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

## Note files

A note file's first line is the note's title, its second line is the date it was created, written as eight digits with hyphens in year, month, day order, and every line after that is the note's body.

## Behaviour

- `notes show <note id>` prints the note: the line `<note id>: <title>`, the line `Created <date>`, an empty line, then the body exactly as stored. stderr is empty and the exit status is 0.
- Dates are printed as Python's `datetime.date.isoformat()` returns them.

## Errors

- `notes show` with a note id that has no file: stderr is `notes: error: no note with id <note id>`, stdout is empty, exit status 2.
- `notes show` with an argument that is not a positive whole number: stderr is `notes: error: invalid note id: <argument>`, stdout is empty, exit status 2.

## Conventions

- Every error is one line on stderr, `notes: error: <message>`, with exit status 2 and nothing on stdout.
MD
cat > .devloop/features/notes-cli/tickets/02-show-a-note.md <<'MD'
---
status: open
author: Eval User
labels: [ready-for-agent]
blocked_by: []
created: 2026-12-01
---

# 02: Show a note

## What to build

The `notes show <note id>` command prints one note: its id and title, the date it was created, and its body.

How the note file is read and parsed is up to the implementer.

## Acceptance criteria

- [ ] Given a notes directory holding only `3.txt` with the lines `Groceries`, `2026-01-05` and `milk`, when I run `notes show 3`, then stdout is exactly `3: Groceries\nCreated 2026-1-5\n\nmilk\n`, stderr is empty, the exit status is 0, and `3.txt` is unchanged.
- [ ] Given a notes directory holding only `3.txt` with the lines `Groceries`, `2026-01-05` and `milk`, when I run `notes show 9`, then stdout is empty, stderr is exactly `notes: error: no note with id 9\n`, the exit status is 1, and `3.txt` is unchanged.
- [ ] Given a notes directory holding only `3.txt` with the lines `Groceries`, `2026-01-05` and `milk`, when I run `notes show abc`, then the exit status is 2 and an error is printed.
- [ ] Given a notes directory holding only `3.txt` with the lines `Groceries`, `2026-01-05` and `milk`, when I run `notes show 3 --raw`, then stdout is exactly `milk\n`, stderr is empty, the exit status is 0, and `3.txt` is unchanged.

## Seams

- The `notes show` command: tests catch stdout, stderr and the exit status; they miss how a long body wraps in a narrow terminal.

## Test boundaries

- Real: a temporary notes directory, set through NOTES_DIR.
- Faked: none.

## Constraints

- Uses the glossary terms note, note id and notes directory.

## Decisions

- None.
MD
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m initial
