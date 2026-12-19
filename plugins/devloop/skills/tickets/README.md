# tickets

Breaks a spec, plan or the current conversation into tickets. Each ticket is a tracer-bullet vertical slice that names the tickets that block it. The skill agrees the breakdown with you, writes every ticket in full, has `ticket-review` review each draft until nothing on its closed list is open, and publishes them to the project's configured tracker.

## Why it exists

A ticket an implementer has to ask questions about gets built on guesses, and a guess becomes a requirement nobody chose. Tickets cut from a source that left behaviour undecided repeat the same open questions in every ticket. This skill checks the source before slicing. It writes each ticket to a fixed format with worked-example acceptance criteria. It has `ticket-review` test each draft with reviewers that never saw the conversation, against a closed list of findings, so the review settles down instead of finding something new every round. A published ticket is either buildable as written or labelled `needs-info` with its open questions recorded.

## When to use it

- A spec, plan or conversation has settled how a feature behaves, and you want it split into buildable tickets with blocking edges.
- A wide refactor needs sequencing into expand, migrate and contract tickets.

Not for deciding behaviour. If the source leaves behaviour open, the skill stops and points you to `spec` or `alignment` to settle it first.

## How to run it

```
/devloop:tickets [a reference: a spec path, an issue number or URL]
```

The reference is optional; without it, the tickets come from the current conversation. Claude never runs it on its own; only you can start it. It needs an issue tracker and ticket labels configured by `/devloop:init`, and stops without them.

## What it does

1. **Gather context.** Reads the reference in full, including an issue's comments. **Pre-flight:** it checks the source for undecided behaviour: unconfirmed defaults, choices left to the implementer, a message or error case without its exact result, or a cross-cutting rule no Conventions section or ADR states. If it finds any, it stops, quotes them, and drafts nothing.
2. **Explore the codebase**, if not done already, for the glossary vocabulary, the ADRs in the area, and prefactoring that would make the change easier.
3. **Draft vertical slices.** Each slice cuts through every layer, is verifiable on its own and fits one fresh context window. A subproject that doesn't exist yet, and new infrastructure such as a database or queue, gets a foundation ticket that blocks everything after it. Each slice must start red: with its blockers done, its first acceptance criterion still fails. Wide refactors are sequenced as expand–contract instead.
4. **Quiz you.** Shows the breakdown as a numbered list (title, blocked by, what it delivers, what starts it red) and asks about granularity, edges, and merges or splits, until you approve it.
5. **Write each ticket in full** from `templates/TICKET-TEMPLATE.md`, running its writer's checklist over every criterion. Gaps it can't fill without guessing are left visible.
6. **Review with `ticket-review`.** Each draft gets its own `ticket-review` run in a fresh subagent, which starts a **blind** reviewer (the ticket alone, checks C1–C7) and an **informed** reviewer (the ticket against its source: B1 can't pass, B3 contradiction, B4 undecided behaviour, D drafting gap). One more run checks the whole set for blocking edges (B2) and contradictions between tickets. Anything off the list is the implementer's call and comes back as a note at most.
   - The riskiest ticket goes first, alone. If it returns 3 or more B4 findings, the skill stops: the source is undecided. Otherwise the rest run, at most 5 reviews at a time (each starts two reviewers of its own, and Claude Code refuses subagents past its concurrent limit rather than queueing them).
   - The skill fixes drafting gaps itself, from the source line the reviewer quoted.
   - It suggests a fix or keep for every other finding, and you rule on all tickets' findings in one round. Blocking-edge changes are always shown to you.
   - It merges duplicate B4 findings across tickets and settles them with you through `alignment` and `domain-modeling`.
   - It records planning gaps as open and stops reviewing those tickets.

   Changed tickets are reviewed again, at most three rounds in all. A ticket still open after that is held.
7. **Publish** in dependency order, blockers first. Ready tickets are labelled `ready-for-agent`; held tickets and those blocked on a planning gap get `needs-info`.

Every exit, published or stopped, ends with the next command to run, with real references filled in.

## What it produces

- **Local files tracker:** one file per ticket at `.devloop/features/<feature-slug>/tickets/<NN>-<slug>.md`, numbered from `01` in dependency order. Each has YAML front matter with `status`, `author`, `labels`, `blocked_by` and `created`.
- **GitHub or GitLab:** one issue per ticket, with native blocking relationships where the platform has them, otherwise a "Blocked by" section. When the source was an issue, each ticket is linked to it as a sub-issue (or with `Part of #<parent>`).
- Draft files at `.devloop/features/<feature-slug>/tickets/<NN>-<slug>.draft.md` while it runs, whatever the tracker. Publishing to local files renames each to `<NN>-<slug>.md`; publishing to GitHub or GitLab deletes it.
- Review files from `ticket-review`, in the feature folder's `reviews/` as `TICKET-<NN>-review-<n>.md` (each with a `.ticket.md` snapshot of the text it reviewed), and `TICKETSET-review-<n>.md` for the set check.
- Answers that outlive a ticket go to `GLOSSARY.md` or an ADR, as `domain-modeling` directs, and cross-cutting answers go into the spec's Conventions.

## Ticket key terms

- **Vertical slice (tracer bullet):** a narrow, complete path through every layer, demoable or verifiable on its own.
- **Blocking edges:** the tickets that must be done before this one can start. The **frontier** is every ticket whose blockers are all done.
- **Foundation ticket:** the scaffold for a new subproject or piece of infrastructure. Verifiable, not necessarily demoable.
- **Ready:** its latest review has no open finding; an implementer can build it test-first without asking anyone about anything the operator or another program would observe. Everything else is the implementer's call, recorded in the Build record.
- **Held:** still has open findings after three review rounds; published `needs-info`.

## What it doesn't do

- Decide behaviour the source left open, or answer review questions on your behalf.
- Settle planning gaps. Those go upstream, to `spec`, `research` or a discovery.
- Run a fourth review round on a ticket, however small the finding.
- Close, retitle, relabel or edit the parent issue.
- Put file paths or code snippets in tickets, other than a trimmed prototype snippet that captures a decision more precisely than prose can.

## Rules worth knowing

- **One ticket per file.** On local files, never a single combined file.
- **Front matter holds only the five fields.** The ticket's number and title live only in the filename and the `#` heading, so they can't drift apart.
- **Later tickets update earlier tests.** When a ticket changes behaviour an earlier ticket's criteria test, both tickets say so under Constraints.
- **The Build record belongs to the implementer.** The template defines a `## Build record` section the implementer appends while building; the ticket writer never fills it.

## Files

- `SKILL.md`: the steps, the slicing rules, how review findings are routed, and the next-step advice for each exit.
- `templates/TICKET-TEMPLATE.md`: the local and issue headers, the ticket body, what each section must hold, the writer's checklist and the Build record format.
- `agents/openai.yaml`: display name and invocation policy for other agent hosts.

## Requirements and dependencies

- **An issue tracker and ticket labels configured by `init`.** Without them, the skill stops before drafting anything.
- **`ticket-review`**: run in a subagent on each draft and once on the whole set, for up to three rounds. It starts subagents of its own, so subagent nesting must be on (the Claude Code default).
- **`alignment` and `domain-modeling`**: loaded in review to settle B4 findings and record terms and ADRs.
- **`spec`**: the usual source, and the suggested fix when the source is undecided.
- **`research`, `discover`**: where planning gaps are sent.
- **`prototype`**: named in the next-step advice.

## Tests

Evals in `evals/tickets/` (plugin root), all on a spec for a small notes command-line program:

- `refuses-without-tracker-config`: with no tracker configured, drafts and writes nothing and points to `/devloop:init`.
- `preflight-stops-on-undecided-spec`: a spec with an "appropriate error" and an order left to the implementer stops at pre-flight. Both are quoted, no tickets are drafted, no reviewer starts, and it recommends `/devloop:spec` or `/devloop:alignment`.
- `stops-for-approval`: a decided spec for a program with no code yet gets a numbered breakdown led by a foundation ticket. Every ticket shows its blockers, what it delivers and what starts it red, the user is asked about granularity, edges and merges or splits, and nothing is written.

None of them reaches drafting, ticket-review or publishing: those need the user's approval and rulings mid-run. From the repo root:

```
claude plugin eval ./plugins/devloop --eval-dir evals/tickets --runs 1 --scaffold --no-publish --allow-tools Write
```

`--allow-tools Write` grants the tool so the "writes nothing" graders can fail.
