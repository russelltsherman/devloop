# handoff

Turns the current conversation into a handoff document, so a fresh agent session can pick up the work without the full history.

## Why it exists

Long sessions fill their context, and a new session starts with none of it. A handoff document carries over what the next agent needs: where things stand, what was decided, and what to do next. It points at specs, plans, issues and commits rather than copying them.

## When to use it

- A session is getting long and you want to continue in a fresh one.
- You're stopping for now and want to resume later without re-explaining.
- The next piece of work belongs in a different project (use a user handoff).

## How to run it

```
/devloop:handoff [focus of the next session]
/devloop:handoff user [focus of the next session]
```

- **Project handoff** (default): the next session runs in this same repo.
- **User handoff** (the arguments start with `user`): the next session runs in a different project.

The focus text is optional. If you give it, the document is tailored to that work.

Claude never runs it on its own; only you can start it.

## What it does

1. **Checks the repo's setup before Claude sees the skill.** The plugin's shared check (`plugins/devloop/scripts/require-devloop.sh`) reports whether `.devloop/` exists at the repo root. A project handoff stops there if it doesn't; a user handoff goes on, since it writes to `~/.devloop/` instead.
2. **Writes the document** from the conversation: where things stand, what was decided, what to do next, and the suggested skills. Existing artifacts are referenced, not copied, and secrets are redacted.
3. **Saves it through `scripts/save.sh`,** never by writing the file directly. The script checks where the file goes, refuses a user handoff that still has relative file paths (listing them so Claude can fix them and retry), and writes nothing if any check fails.
4. **Reports the path** it saved to, or the error as the script printed it.

## What it produces

One Markdown file:

| Kind | Saved in | File references |
|---|---|---|
| Project | `.devloop/handoffs/` at the repo root (the main checkout, when you're in a linked worktree) | Relative to the repo root |
| User | `~/.devloop/handoffs/` | Full absolute paths, plus the repo's path if there is one |

The document always includes a **suggested skills** section naming the skills the next agent should load.

It references existing artifacts by path or URL rather than copying them, and redacts secrets and personal information, such as API keys, passwords and email addresses.

## What it doesn't do

- Create `.devloop/` or `~/.devloop/`. If the one it needs is missing, it writes nothing and tells you to run `/devloop:init` first.
- Start the next session or carry on with the work.

## Files

- `SKILL.md`: picking the kind of handoff, the setup check, what the document holds, and how to save it.
- `scripts/save.sh`: saves the document after checking its destination and, for a user handoff, its paths.
- `scripts/save.test.sh`: tests for `save.sh`.
- `agents/openai.yaml`: display name and short description for other agent interfaces.

## Requirements and dependencies

- **`/devloop:init` has been run:** in this repo for a project handoff, on this machine for a user handoff.
- **Shell commands in skills allowed,** for the setup check and the save script.

## Tests

- `scripts/save.test.sh`: tests for the save script. They run in temporary directories with `HOME` overridden and never touch your real `~/.devloop`. From the repo root: `bash plugins/devloop/skills/handoff/scripts/save.test.sh`
- Evals in `evals/handoff/` (plugin root): `writes-handoff-to-devloop` (one project handoff in `.devloop/handoffs/`, referencing artifacts by path, with suggested skills and no secrets), `no-devloop-dir-refuses` (no `.devloop/`: nothing written, tells you to run init), `user-handoff-writes-absolute-paths`, `user-handoff-planned-file-absolute` (user handoffs use absolute paths, even for files not yet created) and `user-handoff-no-home-devloop-refuses`. From the repo root:

```
claude plugin eval ./plugins/devloop --eval-dir evals/handoff --runs 1 --scaffold --no-publish --allow-tools "Bash(bash */scripts/require-devloop.sh handoff)" "Bash(bash */skills/handoff/scripts/save.sh *)" Write
```
