#!/usr/bin/env bash
# No tracker configured. An intent brief for tag export that decides what and why, but none of the exact behaviour.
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

A notes user can export every note that carries a given tag to a file of its own.

## Why

Users want to hand the notes on one topic to someone else without sending the whole notes file.

## Who

- Terminal users of the notes program.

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

None.
MD
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m initial
