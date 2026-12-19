---
name: implement
description: "Build a published spec and its tickets, unattended. Needs an issue tracker set up by /devloop:init and tickets labelled ready-for-agent. Works the ticket graph one fresh subagent per ticket (test-first with tdd, a code-review second opinion before each commit), lands each ticket as one commit on its own branch in a linear stack of branches, runs a final code-review, and resolves the tickets in the tracker. Reports the stack and any ticket stopped as needs-info."
disable-model-invocation: true
allowed-tools: Bash(bash ${CLAUDE_PLUGIN_ROOT}/scripts/require-devloop.sh implement)
---

## Before starting

The devloop setup check already ran before you saw this skill. Its result:

!`bash ${CLAUDE_PLUGIN_ROOT}/scripts/require-devloop.sh implement`

- `ok <path>`: the repo is set up; go on.
- `missing ...`, `not-a-directory ...` or `no-repo ...`: stop. Don't build anything, and don't create `.devloop/` or fix anything yourself. Reply with the line exactly as printed: it already says what is wrong and what the user should run next. `/devloop:init` has to be run by the user, so telling them is the only way forward.
- `[shell command execution disabled by policy]`, or anything else: the check could not run, so it is unknown whether the repo is set up. Stop and tell the user that the devloop setup check could not run, quoting what appeared above. Don't check for `.devloop/` some other way.

## Implement

You have been provided a spec. This spec should have tickets associated with it, describing how to implement the spec.

The issue tracker should have been provided to you, and so should `docs/agents/worktrees.md`: where every worktree goes, who creates it, and how it is removed. Every worktree in this run follows it. If either is missing, tell the user to run `/devloop:init`.

The goal is the entire spec implemented as a **stack**: one branch per ticket, each branch exactly one commit on top of the branch below it, the bottom branch on main. The stack is linear, so the user reads one ticket's whole change as `git diff <branch below>..<its branch>`. The topmost branch is the **top** of the stack.

The tickets are not a list of steps. They are a **task graph** with blocking relationships between them. This means there is always a **frontier** of tickets which are ready to be grabbed: tickets labelled `ready-for-agent` whose blockers are all on the stack. A ticket labelled `needs-info` is off the frontier, and so is everything it blocks.

The run is **unattended**: every question was settled when the tickets were written, and nothing here waits on the user. A case no ticket and no rule settles stops that ticket (`needs-info`, per `/devloop:tdd`), never the run.

Every commit belongs to exactly one ticket and is made by that ticket's implementer subagent or by the restacker. You, the orchestrator, read the graph, dispatch subagents and report; you commit nothing. Track which tickets are claimed in your own working memory, not in the tracker or the repo.

Start every subagent with a fresh context window.

Communication to and from subagents should be sparse. Communicate primarily through **context pointers**: to the spec, tickets, research notes, and previous commits. Don't duplicate information already available via pointers.

**Implementer subagents** should be run in the background where possible for maximum concurrency.

## Steps

1. Read the spec and tickets to understand the task graph. Name the stack's branches `<spec-slug>/<ticket-number>-<ticket-slug>`.

2. (optional) When tickets need the same exploration (external documentation, or how part of the codebase works), call the Skill tool with `devloop:research` once per topic. It saves cited notes to `.devloop/research/<topic-slug>.md` in the main checkout and reports each path. Hand an implementer the absolute path of every note its ticket needs: notes are not committed, so a ticket's worktree has no copy of them. This lets **implementer subagents** focus on implementation rather than exploration.

3. Use a fresh **implementer subagent** for each frontier ticket, each in its own worktree on its own branch, created from the current top (main while the stack is empty). You create each worktree and hand the subagent its path. Each implementer subagent:
   - calls the Skill tool with `devloop:tdd` to build the ticket; if tdd stops the ticket as `needs-info`, reports it stopped, with its question, and does nothing more;
   - when it believes the ticket is done, gets a **second opinion** before committing (below);
   - resolves the ticket the way the issue tracker closes work, when that is an edit to a file in the repo, so the edit lands in this commit;
   - commits all of its work as one commit, with the message `#<ticket-number>: <ticket title>`, and reports done.

   **Second opinion.** Call the Skill tool with `devloop:code-review` on the working tree, with the ticket as the spec source. Weigh every finding and make the changes you judge right; you own the work, so a finding you disagree with can be rejected. Record each round in the ticket's `## Build record` under **Review**: the findings, and every rejected finding with your reason for rejecting it. Then run a second round the same way, recording a finding you reject again a second time. After at most two rounds, commit. Every rejection on record is read again by the final review in step 6.

4. Once an **implementer subagent** completes, land its commit on the stack with a **restacker subagent**, one ticket at a time so the stack stays linear. In the ticket's worktree, the restacker:
   - rebases the ticket's commit onto the current top, resolving any conflict inside that commit, so the commit stays one ticket's whole change;
   - runs the full test suite (only the ticket's own tests when the ticket says green is promised only at a later ticket);
   - removes the worktree, keeping the branch, which is now the new top.

   When a conflict has no resolution that keeps both tickets' behaviour, or the tests fail, the restacker stops the ticket as `needs-info` with the question, leaves it off the stack, and keeps its worktree. A ticket reported stopped by its implementer also stays off the stack; leave its branch and worktree for the user.

5. When a ticket lands, its dependents may join the **frontier**: kick off more **implementer subagents** for them, branching from the new top. This allows for maximum concurrency.

6. Once the frontier is empty, call the Skill tool with `devloop:code-review` on main..top, with the tickets as the spec source, so it also judges every rejected finding in their Build records. Assign each issue it raises to the ticket whose commit it belongs to; an issue that belongs to no ticket becomes a new ticket, left for the user. Then, one ticket at a time from the bottom of the stack up, a fresh **implementer subagent** fixes that ticket's issues on its branch, in the ticket's worktree, gets its own second opinion, and amends them into the ticket's commit; a **restacker subagent** then rebases every branch above it with `git rebase --update-refs` from that worktree and runs the full test suite on the top.

7. Resolve each finished ticket the way the issue tracker closes work, unless step 3 already did. Report the stack from the bottom up, each branch with its ticket and its `git diff <branch below>..<branch>` command, then every stopped ticket with its open question and the tickets waiting on it.

8. Clean up any worktrees left by finished tickets.
