#!/usr/bin/env bash
# No tracker configured. The intent brief leaves who the feature is for as an open question.
set -euo pipefail
git init -q -b main
cat > GLOSSARY.md <<'MD'
# Glossary

- **Note**: one line in the notes file: a note id and a title.
- **Note id**: the positive whole number that names a note, given in order of adding, starting at 1.
- **Notes file**: the file named by the NOTES_FILE environment variable, holding every note.
- **Tag**: a word in a note's title that starts with `#`.
MD
cat > INTENT.md <<'MD'
# Intent: tag export for notes

## Goal

Notes that carry a given tag can be exported to a file of their own.

## Why

Someone needs the notes on one topic without the whole notes file.

## Who

Not decided yet: see the open question.

## Success criteria

- SC-1: Exporting a tag produces a file that holds exactly the notes carrying that tag.

## Scope

**In:**
- IN-1: An export subcommand for the notes program.

**Out:**
- OUT-1: Importing an exported file.

## Constraints

None.

## Decisions already made

- DM-1: Part of the existing notes program, written in Python 3.12.

## Open questions

- Who is the export for: the user reading their own notes elsewhere, or other people receiving them? The answer changes what the export is for.
MD
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m initial
