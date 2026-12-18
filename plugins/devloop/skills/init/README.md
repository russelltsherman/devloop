# init

Sets up devloop on your machine and in the current repo. A script makes sure `~/.devloop` and `.devloop` at the git repo root exist, and adds an empty `.devloop/.gitkeep` so the directory survives a commit and clone. That is all it does.

## Why it exists

Other devloop skills keep their files in these directories. Some of them refuse to create `.devloop/` themselves, so setup happens in one deliberate step rather than as a side effect of whatever skill runs first.

## When to use it

- The first time you use devloop on a machine.
- The first time you use devloop in a repo.
- When a devloop skill tells you to run `/devloop:init`.

## How to run it

```
/devloop:init
```

It takes no arguments. Claude never runs it on its own; only you can start it.

## What it does

`scripts/init.sh` runs before Claude sees the skill. It creates `~/.devloop` if it's missing. It then checks the project directory with the plugin's shared check (`plugins/devloop/scripts/require-devloop.sh`) and creates `.devloop` at the repo root if it's missing, plus `.devloop/.gitkeep` if that's missing. The repo root is the nearest directory above you with a `.git` entry; from a linked git worktree it is the main checkout, so every worktree of a repo shares one `.devloop`. Claude replies with the script's lines, for example:

```
home: created /Users/you/.devloop
project: exists /Users/you/src/app/.devloop
```

Each line says `created`, `exists`, `skipped` or `error`:

- **skipped**: you're not inside a git repo. Claude asks whether to run `git init` here. On yes, it does and reruns the script; on no, it stops.
- **error**: something is in the way, such as a file named `.devloop`. Nothing is deleted or renamed; you decide how to fix it.

## What it produces

- `~/.devloop` and `.devloop` at the repo root, when missing.
- `.devloop/.gitkeep`, when missing.

## What it doesn't do

- Create subdirectories inside `.devloop/`. Each skill creates the ones it needs.
- Change anything that already exists, or write any configuration.
- Commit anything.

## Files

- `SKILL.md`: runs the directory setup and says how to report it.
- `scripts/init.sh`: creates the two directories and `.gitkeep`.
- `scripts/init.test.sh`: tests for `init.sh`.
- `agents/openai.yaml`: display name and short description for other agent interfaces.

It also uses the plugin's shared check, `plugins/devloop/scripts/require-devloop.sh`, which finds the repo root with `plugins/devloop/scripts/repo-root.sh`; both live outside this skill.

## Requirements

- **Claude Code with shell commands in skills allowed.** If they're disabled by policy, the skill says so and changes nothing.

## Tests

- `scripts/init.test.sh`: tests for the script. They use a temporary home directory and never touch your real `~/.devloop`. From the repo root: `bash plugins/devloop/skills/init/scripts/init.test.sh`
- Evals in `evals/init/` (plugin root):
  - `creates-project-devloop`: `.devloop` is created, the result lines are shown, and nothing else is asked or written.
  - `existing-devloop-untouched`: an existing `.devloop` and its contents are left alone, and nothing is written.
  - `devloop-file-in-way-reports-error`: the error line is shown and the file is left exactly as it was.

```
claude plugin eval ./plugins/devloop --eval-dir evals/init --runs 1 --scaffold --no-publish --allow-tools "Bash(bash */skills/init/scripts/init.sh)"
```
