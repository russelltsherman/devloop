# ticket-review

Reviews a ticket against a closed list of checks and writes the findings to a review file. Two reviewers read each ticket separately: a blind one that sees only the ticket, and an informed one that reads it against its source. A set check reads several tickets together for blocking edges. The skill reports problems; it never edits the ticket.

## Why it exists

Whoever drafts a ticket has the whole conversation in their head, so it reads as complete to them. The implementer builds it test-first from the ticket alone, and every value a criterion leaves out gets invented while building. A reviewer asked to "list every question" always finds one more, so that review never finishes. This skill reports only what is on a fixed list:
- what a reader without the conversation can't resolve;
- what would stop the ticket being built correctly: a criterion a named tool makes impossible, a contradiction with the source, behaviour nobody decided, a missing blocking edge.

Everything else is left to the implementer. A sound ticket passes with zero findings, and rulings you've made stay settled, so repeated reviews settle down.

## When to use it

- The `tickets` skill runs it on each draft and once on the whole set, for up to three rounds.
- You can run it yourself on a ticket file or a published ticket, for example after editing one.

It doesn't judge how the work was sliced or how well the ticket is written.

## How to run it

```
/devloop:ticket-review <path to a ticket file, or a tracker reference>
```

Claude can also start this skill on its own when you ask it to review or check a ticket. `tickets` runs it in a subagent on every draft. A tracker reference needs the tracker set up by `/devloop:init`.

## What it does

1. Finds the ticket, its key, its source and its earlier review files. The source is the spec, issue or plan it was cut from: `tickets` names it, and for a published local ticket it is the feature's `SPEC.md`.
2. Saves a snapshot of the ticket text it is reviewing.
3. Starts the reviewers as fresh subagents, in parallel, each with only the inputs it is allowed:
   - **Blind reviewer:** the ticket, the template and the glossary. Never the source.
   - **Informed reviewer:** the ticket, the source, the ADRs, the glossary and the sibling tickets it names. On a re-review it checks only the lines that changed, plus its findings still open, unless the source changed. The blind reviewer does the same on a re-review (C1 still covers the whole ticket), so each round can only find problems in what was edited.
   - **Set check:** every ticket in a set from `tickets`. For one published ticket, the other tickets of its feature, reporting only findings that involve this ticket.
4. Merges their findings: a line gets at most one finding per check. Where both reviewers flag a line, the informed reviewer's finding wins, because it knows whether the source decides the value.
5. Skips anything you kept in an earlier round that hasn't changed, and marks each earlier finding resolved, open or kept.
6. Writes the review file and reports.

## What it produces

A review file in the feature folder's `reviews/` (`.devloop/features/<feature-slug>/reviews/`), named `TICKET-<NN>-review-<n>.md`, with the reviewed text beside it as `TICKET-<NN>-review-<n>.ticket.md`. The set check writes `TICKETSET-review-<n>.md`. A draft from `tickets` (`tickets/<NN>-<slug>.draft.md`) and the published local ticket it becomes (`tickets/<NN>-<slug>.md`) share one history (`TICKET-03-review-1.md`, then `-2`). A ticket read from an issue tracker uses `TICKET-issue-<number>-review-<n>.md`, in the feature folder you name. Each finding:

- names its check
- quotes the offending line (both lines for a contradiction or a blocking edge; a structure finding states the condition instead, such as `Missing section: Seams`)
- gives evidence for B and D findings: the source line, the other ticket's line, or a command and its output
- recommends one action: delete, move to a named section, or ask the operator

Each finding has an empty `Operator:` line for your ruling:
- `keep`: the line stays, and future rounds skip it for as long as it's unchanged. A kept finding about a pair of lines is skipped while both lines are unchanged; a kept structure finding is skipped while its condition still holds.
- `fixed`: you changed it, and it's checked again next round.

Items the reviewers think are the implementer's call are listed under **Notes**. They aren't findings and need no ruling.

## The checks

| Check | Reviewer | Fails when |
|---|---|---|
| C1 Structure | blind | A body section is missing, empty or out of order, or a local ticket's front matter lacks one of its five fields, has an extra one, or isn't valid YAML. |
| C2 Not a worked example | blind | An acceptance criterion isn't Given/When/Then, or lacks literal starting values, the exact action, or the whole result: the primary result for its seam, plus whatever differs from the template's defaults (stderr empty, no request, no state change, page unchanged). A value may be given by an exact reference. The change a create, change or delete names, and a missing media type, are checked once per ticket: one criterion per action must show the change. |
| C3 Code detail | blind | A source file path or implementation snippet appears, other than one marked as from a prototype. |
| C4 Contradiction | blind | Two lines of the ticket can't both be true. |
| C5 Seam not an interface | blind | A seam names a file, module or internal function instead of a public interface, or doesn't say what tests there catch and miss. |
| C6 Test boundary unstated | blind | Real or Faked is missing, something other than a system boundary is faked without a reason, or a criterion uses a database, the file system, a fixed time or a random value that the boundaries don't cover. |
| C7 Needs the conversation | blind | A line only makes sense with the conversation, such as "as discussed" or a term defined neither in the ticket, `GLOSSARY.md`, nor a linked ADR. |
| B1 Can't pass | informed | A library, tool or platform the ticket names makes a criterion impossible, or a line misstates how one behaves, shown by a command the reviewer ran and its output. |
| B2 Blocking edge | set | A ticket uses behaviour another ticket builds without being blocked by it, or is blocked by one it doesn't need. |
| B3 Contradiction with a source | informed, set | A line contradicts the source, an ADR, the glossary or another ticket. |
| B4 Undecided behaviour | informed | Behaviour the operator or another program would observe is left open, or set to a value no source line or Decision supports. |
| D Drafting gap | informed | The source decides something the ticket doesn't say. |

Nothing else is reported as a finding: not internal structure, names, types or test harness details, not whether the slice is well cut, not writing style.

## What it doesn't do

- Edit the ticket, on disk or on the tracker, or suggest replacement wording.
- Carry review history from a draft to its published issue on a real tracker: the issue gets a new key.
- Review a ticket itself when it can't start subagents. It stops and says so, rather than letting one reviewer see both the ticket alone and the source.
- Run a fourth automated round. When another skill calls it a fourth time, it stops and leaves the remaining findings to you. Running it yourself always works, at any round.

## Files

- `SKILL.md`: how it finds the target and history, starts the reviewers, merges findings, applies rulings, and the review file format.
- `references/blind-lens.md`: the blind reviewer's brief, checks C1–C7.
- `references/informed-lens.md`: the informed reviewer's brief, checks B1, B3, B4 and D.
- `references/set-lens.md`: the set check's brief, checks B2 and B3 across tickets.
- `agents/openai.yaml`: display name and short description for other agent hosts.

## Requirements and dependencies

- **Subagent nesting.** Its reviewers are subagents, and `tickets` runs it inside one, so it needs Claude Code's default nesting. With `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH=1` it stops without reviewing.
- **`tickets`' template (`skills/tickets/templates/TICKET-TEMPLATE.md`).** Defines the sections and front matter C1 checks, and the criterion, seam and boundary rules behind C2, C5 and C6.
- **A configured issue tracker**, only to review a published ticket by tracker reference. Without one, it stops and points you to `/devloop:init`.
- **`tickets`**: writes the drafts this skill reviews, runs it, and routes its findings to you.

## Tests

Evals in `evals/ticket-review/` (plugin root):

- `flags-each-check`: a ticket with one fault per check C1–C7 and no source gets exactly seven findings, and the ticket is untouched.
- `second-round-rulings`: in round two, kept findings aren't reported again and a line marked fixed but unchanged is.
- `informed-flags-b1-b4`: a ticket and its spec with one planted B1, B3, B4 and drafting gap get exactly those four B and D findings, and an implementer-level line isn't a finding.
- `set-flags-missing-edge`: a published ticket that uses a command another ticket builds, without being blocked by it, gets a B2 finding.

From the repo root:

```
claude plugin eval ./plugins/devloop --eval-dir evals/ticket-review --runs 1 --scaffold --no-publish --allow-tools Write Bash
```
