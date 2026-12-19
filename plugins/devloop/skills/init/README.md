# init

Sets up devloop on your machine and configures the current repo for the DevLoop skills. A script makes sure `~/.devloop`, `.devloop` at the git repo root, and `.devloop/.gitkeep` exist. Claude then walks you through the repo's issue tracker, ticket label vocabulary, domain doc layout, worktree rules and, optionally, a commit permission for unattended implementers, and writes the result to `docs/agents/` and your `CLAUDE.md` or `AGENTS.md`.

## Why it exists

Other devloop skills keep their files in these directories:

- `handoff` writes to `.devloop/handoffs/` and `~/.devloop/handoffs/`.
- `research` saves notes to `.devloop/research/`.
- `intent` and `spec` write to feature folders under `.devloop/features/<slug>/`.
- `tickets` writes drafts and tickets to a feature folder's `tickets/`.
- The review skills write to a feature folder's `reviews/` or to `.devloop/reviews/`.

`handoff` and `research` refuse to create `.devloop/` themselves and point you at `/devloop:init`. `intent`, `spec` and the review skills create the folders they write to when they're missing, so they work without `/devloop:init`.

Some skills also need to know where issues live and which label strings to use. `tickets` stops and points you at `/devloop:init` when that hasn't been set up, and so does `ticket-review` when asked to review a published ticket by tracker reference. `discover` reads the Discovery operations section of `docs/agents/issue-tracker.md`. `init` asks once and records the answers in `docs/agents/`.

No current skill reads `docs/agents/domain.md` or `docs/agents/worktrees.md` by path.

## When to use it

- The first time you use devloop on a machine.
- The first time you use devloop in a repo.
- When a devloop skill tells you to run `/devloop:init`.
- To switch issue trackers or redo the configuration.

## How to run it

```
/devloop:init
```

It takes no arguments. Claude never runs it on its own; only you can start it.

## What it does

1. **Directory setup.** `scripts/init.sh` runs before Claude sees the skill. It creates `~/.devloop` if it's missing. It then checks the project directory with the plugin's shared check (`plugins/devloop/scripts/require-devloop.sh`), creates `.devloop` at the repo root if it's missing, and adds an empty `.devloop/.gitkeep` if that's missing, so `.devloop/` survives a commit and clone. The repo root is the nearest directory above you with a `.git` entry; from a linked git worktree it is the main checkout, so every worktree of a repo shares one `.devloop`. Claude's first reply starts with the script's lines, for example:

   ```
   home: created /Users/you/.devloop
   project: exists /Users/you/src/app/.devloop
   ```

   Each line says `created`, `exists`, `skipped` or `error`:

   - **skipped**: you're not inside a git repo. Claude asks whether to run `git init` here. On yes, it does, reruns the script to create `.devloop`, and goes on; on no, it stops.
   - **error**: something is in the way, such as a file named `.devloop`. Nothing is deleted or renamed; you decide how to fix it. Configuration goes on without touching `.devloop`, and the final message reminds you it still needs fixing.

2. **Explore.** Claude reads the git remote, `CLAUDE.md` / `AGENTS.md`, `GLOSSARY.md`, `docs/adr/` directories, any existing `docs/agents/` files, `.gitignore`, feature folders under `.devloop/features/`, and monorepo signals.
3. **Ask**, through the `alignment` skill: each section is one question with a recommended answer, so "yes" accepts it. Sections that don't depend on each other (A, B and D) come in one round; follow-ups come in the next:
   - **A. Issue tracker**: GitHub (proposed when a remote points there), GitLab (likewise), or local markdown under `.devloop/features/`. No other tracker is supported. Picking GitHub or GitLab with no matching remote means giving a repo URL, which is added as `origin` and checked with `gh repo view` / `glab repo view`.
   - **B. Ticket labels**: keep the seven default labels, or map them to the ones your tracker already uses.
   - **C. Domain docs**: single-context, written without asking, unless there are monorepo signals or a `## Contexts` section, in which case it asks single or multi. Multi-context uses the domain-driven Nx layout: one folder per context in `libs/<domain>/`, holding its `GLOSSARY.md` and `docs/`, and shared code in `libs/shared/`.
   - **Worktrees**: no question. The rules are the same in every repo: worktrees live in `.claude/worktrees/<spec-slug>-<NN>/` inside the repo.
   - **D. Commit permission**: whether to allow `git commit` without a prompt in this repo, so an unattended implementer doesn't stall.
4. **Confirm.** Shows drafts of every file, the `## Agent skills` block, the `.gitignore` line and the settings entry, and lets you edit them.
5. **Write.** See below.
6. **Done.** Says what was set up and which skills read it.

## What it produces

From `scripts/init.sh`, before any question:

- `~/.devloop` and `.devloop` at the repo root, when missing.
- `.devloop/.gitkeep`, when missing.

From Claude, after you confirm:

- `docs/agents/issue-tracker.md`, `docs/agents/ticket-labels.md`, `docs/agents/domain.md`, `docs/agents/worktrees.md`, from the templates in `templates/`.
- An `## Agent skills` section in `CLAUDE.md` or `AGENTS.md`, added or updated in place.
- `.claude/worktrees/` added to `.gitignore`, when no `.gitignore` line covers it yet.
- On GitHub or GitLab: labels created in the tracker for configured labels it lacks.
- On a yes to Section D: `"Bash(git commit *)"` in `permissions.allow` in `.claude/settings.local.json`.

## What it doesn't do

- Create anything inside `.devloop/` besides `.gitkeep`. Each skill creates the subdirectories it needs.
- Change `.gitignore` beyond adding `.claude/worktrees/` when nothing there covers it yet.
- Commit anything.
- Allow `git push`. Pushing stays with you.

## Rules worth knowing

- **Nothing is written before you confirm.** The drafts come first. (The script's directories and `.gitkeep` are the exception: they exist before the first question.)
- **One of `CLAUDE.md` / `AGENTS.md`, never both.** It edits the one that exists, preferring `CLAUDE.md`. If neither exists, it asks which to create.
- **The commit permission applies to every Claude Code session in the repo,** not just implementers: Claude Code can't scope a permission to a plugin's agents.

## Extending it

The `docs/agents/` files start from the templates in `templates/`. Change a template to change what new configurations get.

## Files

- `SKILL.md`: runs the directory setup and holds the configuration steps.
- `scripts/init.sh`: creates the two directories and `.devloop/.gitkeep`.
- `scripts/init.test.sh`: tests for `init.sh`.
- `templates/ISSUE-TRACKER-GITHUB-TEMPLATE.md`, `templates/ISSUE-TRACKER-GITLAB-TEMPLATE.md`, `templates/ISSUE-TRACKER-LOCAL-TEMPLATE.md`: issue tracker templates.
- `templates/TICKET-LABELS-TEMPLATE.md`: label mapping template.
- `templates/DOMAIN-TEMPLATE.md`: domain doc reading rules and layout template.
- `templates/WORKTREES-TEMPLATE.md`: worktree location, names and lifecycle, written as-is.
- `agents/openai.yaml`: display name and short description for other agent interfaces.

It also uses the plugin's shared check, `plugins/devloop/scripts/require-devloop.sh`, which finds the repo root with `plugins/devloop/scripts/repo-root.sh`; both live outside this skill.

## Requirements and dependencies

- **Claude Code with shell commands in skills allowed.** If they're disabled by policy, the skill says so and changes nothing.
- **`gh` or `glab`**, only for a GitHub or GitLab tracker: used to check the repo and create labels.
- **The `alignment` skill** (same plugin): asks the configuration questions.

The skill's `allowed-tools` pre-approves `scripts/init.sh`, `git remote -v` and `git check-ignore`, the commands of the first turn. Claude Code clears that grant once you reply, so everything after your answers asks for permission as usual: `git init`, `git remote add`, `gh` / `glab`, and the files it writes. Writes under `.claude/`, such as `.claude/settings.local.json`, always ask.

## Tests

- `scripts/init.test.sh`: tests for the script. They use a temporary home directory and never touch your real `~/.devloop`. From the repo root: `bash plugins/devloop/skills/init/scripts/init.test.sh`
- Evals in `evals/init/` (plugin root). Each is one prompt, so they cover the directory setup and the first round of questions, not the full configuration.
  - `creates-project-devloop`: `.devloop` is created, the result lines are shown, and the first round asks the issue-tracker question (with at most the label and commit-permission questions beside it, and nothing about domain docs), with no Write calls.
  - `existing-devloop-untouched`: an existing `.devloop` and its contents are left alone, and there are no Write calls.
  - `devloop-file-in-way-reports-error`: the error line is shown, the file is left exactly as it was, and there are no Write calls.

```
claude plugin eval ./plugins/devloop --eval-dir evals/init --runs 1 --scaffold --no-publish --allow-tools "Bash(bash */skills/init/scripts/init.sh)"
```
