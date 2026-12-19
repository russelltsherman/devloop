#!/usr/bin/env bash
# A local ticket with exactly one planted violation per check:
# C1 extra front matter field "title"; C2 a criterion ending "it shows the recent notes";
# C3 a source file path in Constraints; C4 a --limit 0 criterion against a Decisions line;
# C5 a seam naming the internal format_row helper; C6 the formatter faked with no reason;
# C7 "the paging approach we agreed".
set -euo pipefail
git init -q -b main
mkdir -p .devloop/features/notes-cli/tickets
cat > GLOSSARY.md <<'MD'
# Glossary

- **Note**: one Markdown file in the notes directory.
- **Note id**: the positive whole number that names a note; its file is `<note id>.md`.
- **Notes directory**: the directory the notes command reads, given by the NOTES_DIR environment variable.
MD
cat > .devloop/features/notes-cli/tickets/03-list-recent-notes.md <<'MD'
---
status: open
author: Eval User
labels: [ready-for-agent]
blocked_by: ["01"]
created: 2026-12-01
title: List recent notes
---

# 03: List recent notes

## What to build

The `notes list` command prints the newest notes, ten unless `--limit` gives another number, one per line, as the note id, one space, and the note's title. The newest note is the one with the highest note id.

List the most recent notes, using the paging approach we agreed.

## Acceptance criteria

- [ ] Given a notes directory holding twelve notes with note ids 1 to 12, titled "Note 1" to "Note 12", when I run `notes list`, then stdout is the ten lines "12 Note 12" down to "3 Note 3", in that order, stderr is empty, the exit status is 0, and no note file changes.
- [ ] Given an empty notes directory, when I run `notes list`, then stdout is empty, stderr is empty, the exit status is 0, and the notes directory stays empty.
- [ ] Given a notes directory holding twelve notes with note ids 1 to 12, titled "Note 1" to "Note 12", when I run `notes list --limit 5`, then it shows the recent notes.
- [ ] Given a notes directory holding twelve notes with note ids 1 to 12, titled "Note 1" to "Note 12", when I run `notes list --limit 0`, then stdout is empty, stderr is empty, the exit status is 0, and no note file changes.

## Seams

- The `notes list` command: tests catch the output text, its order and the exit status; they miss how the output wraps in a narrow terminal.
- The `format_row` helper: tests catch each row's layout; they miss the order of rows.

## Test boundaries

- Real: a temporary notes directory, set through NOTES_DIR.
- Faked: the row formatter, with a stub that returns fixed strings.

## Constraints

- Uses the glossary terms note, note id and notes directory.
- The list command is implemented in src/notes/commands/list.py.

## Decisions

- `notes list --limit 0` prints "notes: error: --limit must be at least 1" to stderr and exits with status 2.
MD
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m initial
