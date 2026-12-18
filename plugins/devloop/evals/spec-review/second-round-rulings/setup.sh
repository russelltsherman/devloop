#!/usr/bin/env bash
# Round-2 state. Prior findings and their rulings:
#   R1-01 C1 Missing section: Testing Decisions   keep   (still missing)            -> kept
#   R1-02 C2 "an appropriate error"               fixed  (line replaced)            -> resolved
#   R1-03 C3 source file path                     fixed  (line still present)       -> open, reported again
#   R1-04 C4 single-note story / Out of Scope     keep   (both lines still present) -> kept
#   R1-05 C5 archived notes in Further Notes      keep   (line still present)       -> kept
#   R1-06 C6 "the migration we discussed"         fixed  (line replaced)            -> resolved
#   R1-07 C7 story with no benefit                keep   (line still present)       -> kept
set -euo pipefail
git init -q -b main
mkdir -p .devloop/features/tag-export/reviews
cat > .devloop/features/tag-export/SPEC.md <<'MD'
# Tag export

## Problem Statement

People who keep notes in the notes app cannot get a list of their tags out of it, so they copy tags by hand when they move to another tool.

## Solution

A new subcommand of the notes command line, export-tags, writes every tag in the notebook to a plain text file, one tag per line, with the number of notes that carry it.

## User Stories

1. As a note-taker, I want to export all my tags to a file, so that I can import them into another tool.
2. As a note-taker, I want each tag's note count in the export, so that I can see which tags I actually use.
3. As a note-taker, I want to export the tags of a single note, so that I can send one note's tags to a colleague.
4. As a note-taker, I want the export to be a plain text file.

## Implementation Decisions

- The export-tags subcommand takes exactly one argument, the output file path.
- Each line of the output file holds the tag name, one tab character, the number of notes carrying the tag in decimal digits, and a newline.
- Lines are sorted by tag name in ascending byte order.
- With no argument or more than one, the command prints "notes: error: export-tags takes exactly one output file" and exits with status 1.
- If the output file already exists, the command prints "notes: error: "<path>" already exists" and exits with status 1, leaving the file unchanged.
- If the output directory is not writable, the command prints "notes: error: cannot write "<path>"" and exits with status 1.
- The command is implemented in src/commands/export_tags.py.

## Conventions

- Message and error format: errors go to standard error as one line starting "notes: error: ", and the command exits with status 1. On success the command prints nothing and exits with status 0.
- Precedence: when several errors apply, the first in this order wins: wrong number of arguments, output file already exists, output directory not writable.
- Paths in messages: the output path appears exactly as the user typed it, in double quotes, in place of <path>.
- Input handling: the output path is taken as given; an argument starting with a hyphen is treated as a path, not a flag.
- Rules checked in review: the command makes no network access.

## Out of Scope

- Importing tags.
- Exporting the tags of a single note.

## Further Notes

- Users have asked for this in support requests over the past year.
- The export also includes tags used only on archived notes.
MD
cat > .devloop/features/tag-export/reviews/SPEC-review-1.md <<'MD'
# Review 1 of spec .devloop/features/tag-export/SPEC.md (file)

Result: 7 findings

## Findings

### R1-01 · C1 Structure
> Missing section: Testing Decisions

Recommended: ask the operator: What testing decisions belong in a Testing Decisions section?

Operator: keep

### R1-02 · C2 Not exact
> - If the output file already exists, the command fails with an appropriate error.

Recommended: ask the operator: What message is printed, with what exit status, and is the existing file left unchanged?

Operator: fixed

### R1-03 · C3 Code detail
> - The command is implemented in src/commands/export_tags.py.

Recommended: delete

Operator: fixed

### R1-04 · C4 Contradiction
> 3. As a note-taker, I want to export the tags of a single note, so that I can send one note's tags to a colleague.
> - Exporting the tags of a single note.

Recommended: ask the operator: Is exporting a single note's tags in scope or out?

Operator: keep

### R1-05 · C5 Behaviour out of place
> - The export also includes tags used only on archived notes.

Recommended: move to Implementation Decisions

Operator: keep

### R1-06 · C6 Needs the conversation
> - Users have asked for this since the migration we discussed.

Recommended: ask the operator: Which migration is meant?

Operator: fixed

### R1-07 · C7 Story form
> 4. As a note-taker, I want the export to be a plain text file.

Recommended: ask the operator: What is the benefit of a plain text export?

Operator: keep
MD
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m initial
