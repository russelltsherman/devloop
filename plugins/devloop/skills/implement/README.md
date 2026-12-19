# implement

Builds a whole spec from its tickets, unattended, as a stack of branches: one branch per ticket, each a single commit on top of the one before. It treats the tickets as a task graph, runs a fresh implementer subagent for every ready ticket in parallel, gets each one a code review before it commits, rebases each finished ticket onto the stack, and finishes with a review of the whole stack.

## Why it exists

Working tickets one by one in a single session wastes the parallelism the blocking graph allows, and fills one context window with every ticket's exploration. Implementers that commit without review let mistakes compound across tickets. This skill keeps each implementer's context fresh, runs everything the graph allows at once, gives every commit a second opinion, and stops a ticket, never the whole run, when it hits a question nobody settled.

## When to use it

- A spec has been published and sliced into tickets (`spec`, then `tickets`), and you want it built.

Not for work without tickets. Not for settling open behaviour: every question should already be settled in the tickets, because nothing here waits on you.

## How to run it

```
/devloop:implement <the spec's path or issue reference>
```

Claude never runs it on its own; only you can start it. `tickets` names it as the next step once tickets are published; `discover` names it as one of the downstream skills where building happens. It first runs the plugin's setup check (`scripts/require-devloop.sh`) and stops with its message if the repo isn't set up. It needs an issue tracker and `docs/agents/worktrees.md`, both written by `/devloop:init`, and tells you to run that if either is missing.

## What it does

1. **Reads the spec and tickets** to build the task graph. The **frontier** is every `ready-for-agent` ticket whose blockers are all on the stack. A `needs-info` ticket is off the frontier, and so is everything it blocks.
2. **Optionally researches** topics several tickets need with `research`, which saves cited notes to `.devloop/research/`, and hands implementers their paths, so implementers can focus on building.
3. **Starts an implementer subagent per frontier ticket**, each in its own worktree (`.claude/worktrees/<spec-slug>-<NN>/`, created by the orchestrator per `docs/agents/worktrees.md`), on a branch made from the top of the stack (main while it is empty), in the background. Each one:
   - builds the ticket with `tdd`; if `tdd` stops the ticket as `needs-info`, it reports the question and stops;
   - runs `code-review` on its working tree with the ticket as spec, weighs the findings, and records each round, with reasons for any rejected finding, in the ticket's `## Build record`; at most two rounds;
   - commits everything, including a tracker file edit when the tracker lives in the repo, as one commit named `#<n>: <title>`.
4. **Lands each finished ticket** with a restacker subagent, one at a time: it rebases the commit onto the top of the stack, resolving any conflict inside that commit, and runs the tests. An unresolvable conflict or a failing test stops the ticket as `needs-info`, off the stack. A stopped ticket's branch and worktree are left for you.
5. **Refills the frontier** as landed tickets unblock others.
6. **Reviews the whole stack** (main to the top) with `code-review`, tickets as spec, once the frontier is empty. That review also judges every rejection in the Build records. Each issue goes to the ticket it belongs to: from the bottom up, a fresh implementer amends the fix into that ticket's commit, with its own review, and the branches above are rebased. An issue that belongs to no ticket becomes a new ticket.
7. **Closes out**: resolves each finished ticket the way the tracker closes work, and reports the stack bottom-up, each branch with its `git diff` command, plus every stopped ticket with its question and the tickets waiting on it.
8. **Cleans up** the worktrees of finished tickets.

## What it produces

- A stack of branches named `<spec-slug>/<ticket-number>-<ticket-slug>`, one commit each, no merge commits; `git diff <branch below>..<branch>` shows one ticket's whole change.
- Finished tickets resolved on the tracker, each with a `## Build record` of review rounds, rejected findings and the calls made under existing rules.
- Stopped tickets relabelled `needs-info` with their question, and their branches and worktrees left in place.
- Research notes, if step 2 ran, in `.devloop/research/` in your checkout, uncommitted.

## What it doesn't do

- Ask you anything during the run. A case no ticket and no rule settles stops that ticket.
- Put a stopped ticket on the stack.
- Merge the stack into main, push, or open pull requests.

## Rules worth knowing

- **Every commit belongs to one ticket.** The orchestrator commits nothing, and keeps claims in its own memory rather than in the tracker or the repo.
- **Communication is by pointer.** Subagents get pointers to the spec, tickets, notes and commits, not copies.
- **Implementers own their work.** A review finding they disagree with can be rejected, but the reason goes on record and the final review judges it.
- **Commits must not prompt.** `init` warns that permission prompts for `git commit` stall an unattended run.

## Files

- `SKILL.md`: the task-graph model, the steps and the second-opinion rule.
- `agents/openai.yaml`: display name, short description, and a policy that stops other agent hosts invoking it implicitly.

## Requirements and dependencies

- **An issue tracker configured by `init`**, with the spec and its tickets on it.
- **`docs/agents/worktrees.md`**, written by `init`: where worktrees go, who creates them, and how they're removed.
- **`plugins/devloop/scripts/require-devloop.sh`**: the shared setup check, run before the skill starts.
- **`tdd`**: how each implementer builds its ticket, and how a ticket is stopped as `needs-info`.
- **`code-review`**: the second opinion on every ticket and the final branch review.
- **`research`**: optional shared research before building (step 2).
- **git worktrees**: each ticket gets its own, inside the repo under `.claude/worktrees/`.
- **`triage`**: where a stopped ticket goes to get its question answered (named by `tickets`).

## Tests

None yet: there is no `evals/implement/`.
