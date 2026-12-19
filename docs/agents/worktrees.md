# Worktrees

Every git worktree an agent works in lives inside this repo, under `.claude/worktrees/` at the repo root. That is Claude Code's own default location (`claude --worktree`), and it keeps all work inside the folder Claude Code was launched in.

## Location and names

- A ticket's worktree is `.claude/worktrees/<spec-slug>-<NN>/`, checked out on the ticket's branch `<spec-slug>/<NN>-<ticket-slug>`. Ticket 14 of the `todo` spec works in `.claude/worktrees/todo-14/` on `todo/14-…`.
- Work that belongs to no ticket uses `.claude/worktrees/<slug>/`, the slug naming the work.
- `.claude/worktrees/` is listed in `.gitignore`, so worktree contents never show in the main checkout's status.
- The folder name is Docker Compose's default project name, so containers, networks and volumes a worktree starts carry its `<spec-slug>-<NN>` prefix.
- Tools run from the repo root that walk the tree without reading `.gitignore` (ESLint's flat config is one) see every worktree's copy of the code. Give them `.claude/worktrees/` in their ignores, or run them per project.

## Lifecycle

1. **Create** the worktree before any work starts, and hand a subagent that works in it its absolute path:
   - a new ticket branch: `git worktree add .claude/worktrees/<spec-slug>-<NN> -b <branch> <base>`
   - an existing branch, such as a ticket getting a fix after review: `git worktree add .claude/worktrees/<spec-slug>-<NN> <branch>`

   Subagents work in the path they are given. Launch them without the Agent tool's `isolation: "worktree"`: it picks its own branch name, and a sweep removes its worktrees after `cleanupPeriodDays`, which would take a stopped ticket's worktree from the user.
2. **Work.** All of a ticket's work happens in its one worktree: the build, its review, the commit, and any rebase and test run. After a fix to a ticket with branches stacked above it, rebase those branches from that same worktree.
3. **Rebase with `--update-refs`.** First run `git worktree list`. Every branch the rebase moves must be checked out nowhere else, the user's own checkout included. When the user's checkout holds one of those branches, stop the rebase and tell the user which branch it holds; the user moves their checkout.
4. **Remove.** Once `git status --short` in the worktree prints nothing:
   - if the worktree started Compose services, run `docker compose down -v` from it, which deletes that worktree's own containers, network and volumes;
   - then `git worktree remove .claude/worktrees/<name>`, which keeps the branch.

   Remove a ticket's worktree when the ticket lands. A stopped ticket keeps its worktree for the user.
