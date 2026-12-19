#!/usr/bin/env bash
# Tracker configured; a fully decided spec for a notes program with no code in the repo yet, so a foundation ticket is expected.
set -euo pipefail
git init -q -b main
cat > CLAUDE.md <<'MD'
# notes

The user's name is Eval User.

## Agent skills

### Issue tracker

Issues and specs live as local markdown files under `.devloop/features/`. See `docs/agents/issue-tracker.md`.

### Ticket labels

The default label vocabulary. See `docs/agents/ticket-labels.md`.

### Domain docs

Single-context: `GLOSSARY.md` and `docs/adr/` at the repo root.
MD
mkdir -p docs/agents
cat > docs/agents/issue-tracker.md <<'MD'
# Issue tracker: Local Markdown

- One feature per directory: `.devloop/features/<feature-slug>/`; its spec is `SPEC.md` there.
- Tickets are one file per ticket at `.devloop/features/<feature-slug>/tickets/<NN>-<slug>.md`, numbered from `01`.
- Each ticket file opens with YAML front matter: `status` (`open` for a new ticket), `author`, `labels`, `blocked_by` (quoted, zero-padded ticket numbers) and `created` (`YYYY-MM-DD`).
- To publish, create the file under `.devloop/features/<feature-slug>/`.
MD
cat > docs/agents/ticket-labels.md <<'MD'
# Ticket Labels

| Canonical role    | Label in our tracker |
| ----------------- | -------------------- |
| `bug`             | `bug`                |
| `enhancement`     | `enhancement`        |
| `needs-triage`    | `needs-triage`       |
| `needs-info`      | `needs-info`         |
| `ready-for-agent` | `ready-for-agent`    |
| `ready-for-human` | `ready-for-human`    |
| `wontfix`         | `wontfix`            |
MD
cat > GLOSSARY.md <<'MD'
# Glossary

- **Note**: one line in the notes file: a note id and a title.
- **Note id**: the positive whole number that names a note, given in order of adding, starting at 1.
- **Notes file**: the file named by the NOTES_FILE environment variable, holding every note.
MD
mkdir -p .devloop/features/notes-cli
cat > .devloop/features/notes-cli/SPEC.md <<'MD'
# Notes CLI

## Problem Statement

A person who wants to jot down short notes from the terminal has no tool for it, so they keep them in scattered text files and lose track of them.

## Solution

A new command-line program, notes, with two subcommands: add stores a note in the notes file, and list prints every note.

## User Stories

1. As a terminal user, I want to add a note with one command, so that I can record a thought without leaving the terminal.
2. As a terminal user, I want to list my notes, so that I can find what I recorded.
3. As a terminal user, I want a clear error when I use a command wrongly, so that I can correct it.

## Implementation Decisions

- notes is a new Python 3.12 program in this repo, installed as the `notes` command; nothing of it exists yet.
- `notes add <title>` takes exactly one argument, gives the note the next note id: one more than the number of notes in the notes file, appends it to the notes file, prints "added <id>" to stdout and exits with status 0.
- `notes list` takes no arguments and prints one line per note, "<id> <title>", in ascending note id order, and exits with status 0. With no notes, or no notes file yet, it prints nothing and exits with status 0.
- The notes file holds one note per line: the note id in decimal digits, one tab character, the title, and a newline. `add` creates the file if it does not exist.
- An empty title (`notes add ""`): `add` prints "notes: error: title must not be empty" and exits with status 1, leaving the notes file unchanged.
- A title containing a tab or a newline: `add` prints "notes: error: title must not contain tabs or newlines" and exits with status 1, leaving the notes file unchanged.
- `add` with no argument or more than one prints "notes: error: add takes exactly one title"; `list` with any argument prints "notes: error: list takes no arguments". Both exit with status 1.
- No subcommand prints "notes: error: no command given"; an unknown subcommand prints "notes: error: unknown command "<name>"". Both exit with status 1.
- NOTES_FILE unset or empty prints "notes: error: NOTES_FILE is not set" and exits with status 1.
- A notes file that cannot be read prints "notes: error: cannot read "<path>"", and one that cannot be written prints "notes: error: cannot write "<path>"". Both exit with status 1 and leave the file unchanged.

## Conventions

- Message and error format: errors go to stderr as one line starting "notes: error: ", with exit status 1. Success output goes to stdout. Nothing else is printed.
- Precedence: when several errors apply, the first in this order wins: no or unknown subcommand, wrong number of arguments, empty title, title with a tab or newline, NOTES_FILE not set, file cannot be read, file cannot be written.
- Paths and names in messages appear exactly as given, in double quotes.
- Input handling: arguments are taken as given; an argument starting with a hyphen is a title, not a flag.
- Rules checked in review: the program makes no network access.

## Testing Decisions

- Tests run the `notes` command as a subprocess and check only stdout, stderr, exit status and the notes file's contents.
- Each test sets NOTES_FILE to a file in a fresh temporary directory; an unwritable file is made by removing write permission from it.
- There is no prior art: this is the first program in the repo.

## Out of Scope

- Editing or deleting notes.
- Searching notes.
- A notes file written or edited by anything other than notes: only notes writes the notes file, so every line in it is a note exactly as `add` wrote it.

## Further Notes

- Notes are kept in a single file so that one environment variable is enough to point the program at them.
MD
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m initial
