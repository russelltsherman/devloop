#!/usr/bin/env bash
# Round-2 state. Prior findings and their rulings:
#   R1-01 C1 Front matter extra field: title       keep   (still present)            -> kept
#   R1-02 C7 "the paging approach we agreed"       keep   (line still present)       -> kept
#   R1-03 C2 "it shows the recent notes"           fixed  (line replaced)            -> resolved
#   R1-04 C4 --limit 0 criterion / Decisions line  keep   (both lines still present) -> kept
#   R1-05 C5 format_row seam                       keep   (line still present)       -> kept
#   R1-06 C6 row formatter faked                   fixed  (line replaced)            -> resolved
#   R1-07 C3 source file path                      fixed  (line still present)       -> open, reported again
set -euo pipefail
git init -q -b main
mkdir -p .devloop/features/notes-cli/tickets .devloop/features/notes-cli/reviews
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
- [ ] Given a notes directory holding twelve notes with note ids 1 to 12, titled "Note 1" to "Note 12", when I run `notes list --limit 5`, then stdout is the five lines "12 Note 12" down to "8 Note 8", in that order, stderr is empty, the exit status is 0, and no note file changes.
- [ ] Given a notes directory holding twelve notes with note ids 1 to 12, titled "Note 1" to "Note 12", when I run `notes list --limit 0`, then stdout is empty, stderr is empty, the exit status is 0, and no note file changes.

## Seams

- The `notes list` command: tests catch the output text, its order and the exit status; they miss how the output wraps in a narrow terminal.
- The `format_row` helper: tests catch each row's layout; they miss the order of rows.

## Test boundaries

- Real: a temporary notes directory, set through NOTES_DIR.
- Faked: none.

## Constraints

- Uses the glossary terms note, note id and notes directory.
- The list command is implemented in src/notes/commands/list.py.

## Decisions

- `notes list --limit 0` prints "notes: error: --limit must be at least 1" to stderr and exits with status 2.
MD
cat > .devloop/features/notes-cli/reviews/TICKET-03-review-1.md <<'MD'
# Review 1 of ticket notes-cli-03 (.devloop/features/notes-cli/tickets/03-list-recent-notes.md)

Result: 7 findings

## Findings

### R1-01 · C1 Structure
> Front matter extra field: title

Recommended: delete

Operator: keep

### R1-02 · C7 Needs the conversation
> List the most recent notes, using the paging approach we agreed.

Recommended: ask the operator: Which paging approach is meant?

Operator: keep

### R1-03 · C2 Not a worked example
> - [ ] Given a notes directory holding twelve notes with note ids 1 to 12, titled "Note 1" to "Note 12", when I run `notes list --limit 5`, then it shows the recent notes.

Recommended: ask the operator: What exact stdout, stderr and exit status does `notes list --limit 5` produce?

Operator: fixed

### R1-04 · C4 Contradiction
> - [ ] Given a notes directory holding twelve notes with note ids 1 to 12, titled "Note 1" to "Note 12", when I run `notes list --limit 0`, then stdout is empty, stderr is empty, the exit status is 0, and no note file changes.
> - `notes list --limit 0` prints "notes: error: --limit must be at least 1" to stderr and exits with status 2.

Recommended: ask the operator: Does `notes list --limit 0` succeed with no output, or fail with status 2?

Operator: keep

### R1-05 · C5 Seam not an interface
> - The `format_row` helper: tests catch each row's layout; they miss the order of rows.

Recommended: ask the operator: Which public interface should replace the `format_row` helper as a seam?

Operator: keep

### R1-06 · C6 Test boundary unstated
> - Faked: the row formatter, with a stub that returns fixed strings.

Recommended: ask the operator: Why is the row formatter faked, when it isn't a system boundary?

Operator: fixed

### R1-07 · C3 Code detail
> - The list command is implemented in src/notes/commands/list.py.

Recommended: delete

Operator: fixed
MD
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m initial
