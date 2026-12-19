---
name: init
description: "Set up devloop on this machine and configure this repo for the DevLoop skills: make sure ~/.devloop and a .devloop directory at the git repo root exist, then set up the repo's issue tracker, ticket label vocabulary, domain doc layout, worktree rules, and optionally a commit permission for unattended implementers. Run once before first use of the other DevLoop skills. Invoked only by /devloop:init."
disable-model-invocation: true
allowed-tools: Bash(bash ${CLAUDE_SKILL_DIR}/scripts/init.sh) Bash(git remote -v) Bash(git check-ignore *)
---

# Setup DevLoop Skills

## Directory setup

The directory setup already ran before you saw this skill. Its result is below, one line per location (`~/.devloop`, then `.devloop` at the git repo root):

!`bash ${CLAUDE_SKILL_DIR}/scripts/init.sh`

Start your first reply with those lines, exactly as they are. They say what was created, what already existed, what was skipped and why.

If a line says `error`, report it as it is and don't try to fix it. For example, don't delete or rename a file named `.devloop` that is in the way. It belongs to the user, and they decide what happens to it. Go on with the configuration below, but leave `.devloop` to the user: remind them in step 5 that `.devloop` still needs fixing. Leave `.devloop` out of the questions; the step 5 reminder is the one place it comes up. Section A's recommendation stands: local markdown works once the user has fixed `.devloop`.

If the `project:` line says `skipped`, there is no git repo here. Tell the user the configuration needs one and ask whether to run `git init` in this directory. On yes, run it, then run `bash ${CLAUDE_SKILL_DIR}/scripts/init.sh` again so it creates `.devloop`, show its lines, and go on. On no, stop.

If the result is `[shell command execution disabled by policy]`, the setup could not run. Reply exactly:

Nothing changed: shell execution for skills is disabled by policy, so /devloop:init could not run.

Don't create the `.devloop` directories some other way, don't configure the repo, and don't call any tools.

Never create `.devloop`, `~/.devloop` or `.devloop/.gitkeep` yourself: `scripts/init.sh` does that.

## Configuration

Scaffold the per-repo configuration that the DevLoop skills assume:

- **Issue tracker**: where issues live (GitHub by default; local markdown is also supported out of the box)
- **Ticket labels**: the strings used for the seven canonical triage roles (two category, five state)
- **Domain docs**: where `GLOSSARY.md`, the arc42 architecture docs (`docs/architecture/`), and ADRs live, and the consumer rules for reading them
- **Worktrees**: where agents' git worktrees live (`.claude/worktrees/` inside the repo) and how they are created and removed
- **Commit permission** (optional): a local allow rule so unattended implementers can commit

This is a prompt-driven skill, not a deterministic script. Explore, present what you found, confirm with the user, then write.

## Process

### 1. Explore

Look at the current repo to understand its starting state. Read whatever exists; don't assume:

- `git remote -v` and `.git/config`: is this a GitHub repo? Which one?
- `AGENTS.md` and `CLAUDE.md` at the repo root: does either exist? Is there already an `## Agent skills` section in either?
- `GLOSSARY.md` at the repo root, and whether it already has a `## Contexts` section (that section, linking to per-context `GLOSSARY.md` files, is what makes a repo multi-context).
- `docs/adr/` at the root and any other `docs/adr/` directories in the repo (their parent directories hint at where contexts live)
- `docs/agents/`: does this skill's prior output already exist?
- `.gitignore`: does a line in it already cover `.claude/worktrees/`? Run `git check-ignore -v .claude/worktrees/x`: it is covered only when the printed source is a `.gitignore` file (`.gitignore:20:.claude/worktrees …`, or a line such as `.claude/`). A match from `.git/info/exclude` or a global ignore file doesn't count: Nx and Prettier read `.gitignore`, not those.
- `.devloop/`: feature directories in it (`.devloop/features/<feature>/SPEC.md` or `.devloop/features/<feature>/tickets/`) are a sign that a local-markdown issue tracker convention is already in use. The directory alone is not: `scripts/init.sh` creates it in every repo, and `.devloop/research/` belongs to the `devloop:research` skill.
- Monorepo signals: an `nx.json`, a `pnpm-workspace.yaml`, a `workspaces` field in `package.json`, or a populated `packages/*` with its own `src/`. These are present only in a genuinely large multi-package repo; their absence means single-context, which is almost every repo.

### 2. Present findings and ask

Summarise what's present and what's missing. Then call the Skill tool for "devloop:alignment" and ask the sections below through it, narrowed this way:

- **The tree is these sections**, each one decision with the recommendation given below.
- **Skip a section exploration already settled** (Section C when there's no monorepo).
- **Step 1 found the facts.** Dispatch no sub-agent to look them up again.
- **Independent sections share a round.** A, B and D hang on nothing, so they go in the first round; a follow-up, such as the repo URL for a GitHub or GitLab tracker with no matching remote, goes in the next.
- **The user's confirmation leads to step 3**, the drafts. Nothing is written before then.

Each section's context paragraph is the context of its question block.

**Section A: Issue tracker.**

Context: The "issue tracker" is where issues live for this repo. Skills like `devloop:tickets` and `devloop:spec` read from and write to it. They need to know whether to call `gh issue create`, call `glab issue create`, or write a markdown file under `.devloop/`. GitHub, GitLab and local markdown are the only trackers the skills support. Pick the place you actually track work for this repo.

Default posture: these skills were designed for GitHub. If a `git remote` points at GitHub, propose that. If a `git remote` points at GitLab (`gitlab.com` or a self-hosted host), propose GitLab. Otherwise (or if the user prefers), offer:

- **GitHub**: issues live in the repo's GitHub Issues (uses the `gh` CLI)
- **GitLab**: issues live in the repo's GitLab Issues (uses the [`glab`](https://gitlab.com/gitlab-org/cli) CLI)
- **Local markdown**: issues live as files under `.devloop/features/<feature>/` in this repo (good for solo projects or repos without a remote)

Record the choice in `docs/agents/issue-tracker.md`.

A GitHub or GitLab tracker needs a reachable repo. When the user picks one and no `git remote` points at that host, get the repo URL from them and wire it up (`git remote add origin <url>`) before going further. Done when `gh repo view` / `glab repo view` prints the project from inside this directory; if it can't, stop and tell the user what's missing.

**Section B: Ticket label vocabulary.**

The question: keep the default ticket labels? Recommended answer: **yes**.

The defaults are the seven canonical roles, each label string equal to its name: the category roles `bug` and `enhancement`, and the state roles `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`. On **yes**, write them as-is. Only if the user says no, usually because their tracker already uses other names (e.g. `bug:triage` for `needs-triage`), collect the overrides so the skills apply existing labels instead of creating duplicates.

**Section C: Domain docs.** Default to **single-context** (one `GLOSSARY.md` + `docs/architecture/` + `docs/adr/` at the repo root). This fits almost every repo; write it without asking.

Offer **multi-context** (the root `GLOSSARY.md` keeps repo-wide terms and adds a `## Contexts` section linking to each context's own `GLOSSARY.md`) only when exploration found monorepo signals or an existing `## Contexts` section. Then confirm which layout they want. Multi-context always uses the domain-driven Nx layout in the template: one domain folder per context under `libs/`, shared code in `libs/shared/`. Take the context names from the existing `libs/*` folders (leaving out `shared`), or ask the user for them when there are none yet. When writing `docs/agents/domain.md`, keep only the file-structure tree that matches the chosen layout, with the real domain names in place of `ordering` and `billing`. Every glossary file is named `GLOSSARY.md`; never create a separate map file.

**Worktrees** need no section: the rules are the same in every repo, so write them without asking.

**Section D: Commit permission.**

Context: an unattended implementer commits each ticket's work. If Claude Code stops to ask permission for `git commit` (or auto mode's classifier refuses it), the run stalls. An allow rule for `git commit` in `.claude/settings.local.json` prevents that. It applies to every Claude Code session in this repo, not just implementers, because Claude Code doesn't let a plugin scope permissions to its own agents.

The question: allow `git commit` without a prompt in this repo? Recommended answer: **yes**.

Offer only the commit rule. DevLoop pushes only when the user asks for a pull request, and argument patterns can't reliably confine `git push`, so pushing stays with the user.

### 3. Confirm and edit

Show the user a draft of:

- The `## Agent skills` block to add to whichever of `CLAUDE.md` / `AGENTS.md` is being edited (see step 4 for selection rules)
- The contents of `docs/agents/issue-tracker.md`, `docs/agents/domain.md`, `docs/agents/ticket-labels.md`, and `docs/agents/worktrees.md`
- The line `.claude/worktrees/` to add to `.gitignore`, when exploration found no `.gitignore` line covering it
- On a **yes** to Section D, the `Bash(git commit *)` entry to add to `.claude/settings.local.json`

Let them edit before writing.

### 4. Write

**Pick the file to edit:**

- If `CLAUDE.md` exists, edit it.
- Else if `AGENTS.md` exists, edit it.
- If neither exists, ask the user which one to create; don't pick for them.

Never create `AGENTS.md` when `CLAUDE.md` already exists (or vice versa); always edit the one that's already there.

If an `## Agent skills` block already exists in the chosen file, update its contents in-place rather than appending a duplicate. Don't overwrite user edits to the surrounding sections.

The block:

```markdown
## Agent skills

### Issue tracker

[one-line summary of where issues are tracked]. See `docs/agents/issue-tracker.md`.

### Ticket labels

[one-line summary of the label vocabulary]. See `docs/agents/ticket-labels.md`.

### Domain docs

[one-line summary of layout: "single-context" or "multi-context"]. See `docs/agents/domain.md`.

### Worktrees

Agents' git worktrees live in `.claude/worktrees/<spec-slug>-<NN>/` inside the repo. See `docs/agents/worktrees.md`.
```

On GitHub or GitLab, create each configured label the tracker lacks (`gh label create` / `glab label create`).

Then write the docs files using the seed templates in this skill's `templates/` folder as a starting point:

- [templates/ISSUE-TRACKER-GITHUB-TEMPLATE.md](./templates/ISSUE-TRACKER-GITHUB-TEMPLATE.md): GitHub issue tracker
- [templates/ISSUE-TRACKER-GITLAB-TEMPLATE.md](./templates/ISSUE-TRACKER-GITLAB-TEMPLATE.md): GitLab issue tracker
- [templates/ISSUE-TRACKER-LOCAL-TEMPLATE.md](./templates/ISSUE-TRACKER-LOCAL-TEMPLATE.md): local-markdown issue tracker
- [templates/TICKET-LABELS-TEMPLATE.md](./templates/TICKET-LABELS-TEMPLATE.md): label mapping
- [templates/DOMAIN-TEMPLATE.md](./templates/DOMAIN-TEMPLATE.md): domain doc consumer rules + layout
- [templates/WORKTREES-TEMPLATE.md](./templates/WORKTREES-TEMPLATE.md): worktree location, names and lifecycle, written as-is

When no `.gitignore` line covers `.claude/worktrees/`, append the line `.claude/worktrees/` to `.gitignore`, creating the file if it is missing. Leave every other line as it is. `docs/agents/worktrees.md` puts every worktree there, and this line keeps their contents out of the main checkout's status and out of tools that read `.gitignore`.

On a **yes** to Section D, add `"Bash(git commit *)"` to the `permissions.allow` list in `.claude/settings.local.json`, creating the file if it is missing. Merge into what is there: keep every existing setting and rule, and add the entry only if it is absent.

### 5. Done

Tell the user the setup is complete and which DevLoop skills will now read from these files. Mention they can edit `docs/agents/*.md` directly later; re-running this skill is only necessary if they want to switch issue trackers or restart from scratch.
