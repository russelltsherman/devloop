# research

Investigates a question against primary sources and saves the cited findings as a Markdown note in the repo.

## Why it exists

Answers drawn from memory or from secondary write-ups are often stale or wrong. This skill traces each claim back to the source that owns it (official docs, source code, specs, first-party APIs) and records where each claim came from, so the findings can be checked and reused later. The reading runs in a background agent, so the main session keeps working while it does.

## When to use it

- A decision depends on a fact you don't have yet, such as how an API behaves, what a spec says, or what a library actually does.
- You want docs or API facts gathered and written down with citations.
- You want reading legwork handed off so the session can continue meanwhile.

## How to run it

```
/devloop:research <question or topic>
```

Claude can also run it on its own when a task needs researching.

## What it does

1. **Checks the repo's setup before Claude sees the skill,** with the plugin's shared check (`plugins/devloop/scripts/require-devloop.sh`). If `.devloop/` is missing, it stops and passes on the check's message.
2. **Starts a background agent** with a fresh context, so the main session keeps working.
3. **The agent traces each claim to its primary source** and writes the findings, with citations, as one note.
4. **The agent saves the note with `scripts/save.sh`**, which picks the path and never overwrites a note, so the note's text stays out of the main session.
5. **Reports the script's result** to you as printed: the note's path, or the error and its next step.

## What it produces

One Markdown file in `.devloop/research/` at the repo root (the main checkout, when run from a linked worktree), named after the topic as a lowercase hyphenated slug (`<topic-slug>.md`). Each claim cites its source. If a file of that name already exists, the new note gets a distinct name; existing notes are never overwritten. The path is reported when the note is saved.

## What it doesn't do

- Create `.devloop/`. If it is missing, it does no research and tells you to run `/devloop:init` first.
- Save research outside the repo. Notes always go to the project's `.devloop/research/`, never to `~/.devloop/`.
- Treat secondary sources (blog posts, summaries, forum answers) as the authority for a claim.

## Files

- `SKILL.md`: the setup check and the background agent's instructions.
- `scripts/save.sh`: saves a note from stdin to `.devloop/research/<topic-slug>.md`, a distinct name when that one is taken.
- `scripts/save.test.sh`: tests for the save script. From the repo root: `bash plugins/devloop/skills/research/scripts/save.test.sh`
- `agents/openai.yaml`: display name and short description for other agent interfaces.

## Requirements and dependencies

- **`/devloop:init` has been run in this repo.**
- **Shell commands in skills allowed,** for the setup check.
- **The background agent may run `scripts/save.sh`.** The skill's `allowed-tools` covers the main conversation; the Claude Code docs don't say it reaches the background agent. Without an allow rule or a permission mode that passes it, the save surfaces as a permission prompt in your session.

## Tests

Evals in `evals/research/` (plugin root): `writes-cited-note` (one cited, correct note in `.devloop/research/`, written by a background agent) and `existing-note-not-overwritten`. The shared `.devloop/` check is not re-tested here. From the repo root:

```
claude plugin eval ./plugins/devloop --eval-dir evals/research --runs 1 --scaffold --no-publish --ablation none --allow-tools "Bash(bash */scripts/require-devloop.sh research)" "Bash(bash */skills/research/scripts/save.sh *)"
```
