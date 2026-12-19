# spec

Turns an intent brief (`INTENT.md`), the conversation, the codebase and ADRs into a feature spec, written to `SPEC.md` next to the brief in its feature folder, `.devloop/features/<slug>/`. It writes down decisions; where the brief leaves exact behaviour open, it puts each gap to you with a recommended answer before drafting. It doesn't decide what the feature is for.

## Why it exists

Work cut from a spec asserts exact behaviour: the message text, the exit status, which error wins. When the spec leaves one of those open, whoever works from it invents the answer, and the invention becomes a requirement nobody chose. An intent brief says what is wanted and why, not those details. This skill lists every commitment, finds a source for each, has you rule on the rest in one round, and has the draft reviewed by a subagent that never saw the conversation, so the spec says only what was decided.

## When to use it

- After `/devloop:intent` has written an `INTENT.md`, to turn the brief into a spec.
- After a conversation or an alignment session has settled how a feature should behave.

Not for working out what the feature is for or who it serves: if the brief leaves that open, the skill stops and sends you back to the brief.

## How to run it

```
/devloop:spec [path to an INTENT.md or other source document]
```

The path is optional; without it, the spec comes from the current conversation and is written to `SPEC.md` in a new feature folder named from the spec's title. Claude can also run it on its own when you ask for a spec. When `SPEC.md` already exists next to the brief, it revises that spec instead of writing a new one. No issue tracker or `/devloop:init` is needed.

## What it does

1. **Explore.** Reads the document you give it in full, plus the ADRs it links to, and as much of the repo as the spec needs. An intent brief's decisions, scope, constraints and success criteria become sources, cited by ID (`DM-2`, `OUT-1`). It stops if:
   - the brief leaves its goal, why or who open, or an open question asks what is wanted rather than how it behaves;
   - the feature depends on another feature whose spec isn't written yet.
2. **Check sources and rule on gaps.** Lists every observable commitment (commands, arguments, outputs and messages, exit or status codes, error precedence, edge cases) and finds a source for each one: an intent brief entry, an accepted ADR, the conversation, or existing code. Each commitment without one is a gap. All gaps go to you in one round, grouped, each with a recommended answer, with any that set a contract (a file format, an exit-code scheme) marked. If your answers leave gaps open, it stops and points you to alignment.
3. **Sketch the seams** where the feature will be tested. It keeps them as few as possible, as high in the code as possible, and reuses existing seams before adding new ones.
4. **Draft** the spec from `templates/SPEC-TEMPLATE.md`, under a title, or, when revising, from a copy of the existing `SPEC.md` with only the requested changes made. A revision deletes the old spec's review files once its draft is written, so it gets a fresh four review rounds. Without a brief, the title gives the new feature folder its slug. Paths and code the brief decided stay in the brief; the spec cites them by ID.
5. **Review.** A fresh subagent runs `spec-review` on the draft, and keeps reviewing until a round passes, for at most four rounds. Claude fixes a finding itself when the fix leaves every commitment and the intent as they are: rewording, moving a line, citing a decision instead of a path, writing in a value a source already settles. It asks you only when the fix would decide something no source settles, conflict with the intent brief (its decisions, scope, constraints, success criteria or who), or significantly change the spec (adding or dropping a story, command, error case or convention). Each round's questions, if any, come in one message. Every change, Claude's or yours, is reviewed by the next round.
6. **Approve.** Once a round passes: one message with the draft file's path, the review result, the seams and every fix Claude made itself (old and new line). The draft isn't pasted; you read it in the file. "Yes" writes the file. Changes you ask for here go through another review round first. If four rounds pass without converging, it says so and lists the unreviewed changes and open findings before asking.
7. **Write** the spec to `SPEC.md`.

Every exit, written or stopped, ends with what to do next, with real paths filled in.

## What it produces

- `SPEC.md` beside the brief, in `.devloop/features/<slug>/` (a new feature folder when there is no brief). Its sections are Problem Statement, Solution, User Stories, Implementation Decisions, Conventions, Testing Decisions, Out of Scope and Further Notes.
- Review files in the feature folder's `reviews/`, as `SPEC-review-<n>.md`, with your ruling on each finding. For a brief kept outside `.devloop/features/`, they go in `.devloop/reviews/SPEC-<slug>-review-<n>.md` instead.

## What it doesn't do

- Decide what the feature is for, or who it serves. That stays in the brief.
- Ask you about review findings it can fix without changing a commitment or the intent.
- Write a fix no reviewer has seen, unless the four-round limit is reached, and then it tells you.
- Replace an existing `SPEC.md` before you approve the revised draft.
- Put file paths or code snippets in the spec, other than a trimmed prototype snippet that captures a decision more precisely than prose can, and the name of its source document in Further Notes.

## Rules worth knowing

- **Sources are strict.** Wording given only as an example, "prints usage" without the text, an intent's open questions, a decision left "for the spec", a superseded ADR and an unwritten spec decide nothing.
- **Old review files count.** For a new spec, review files already in the folder's `reviews/` count as earlier rounds; the skill asks whether to move them aside before reviewing. A revision deletes the old spec's review files instead.

## Files

- `SKILL.md`: the steps, the gaps round, the review loop and the next-step advice for each exit.
- `templates/SPEC-TEMPLATE.md`: the template the spec is drafted from.
- `references/commitments.md`: what counts as an observable commitment and what counts as its source.
- `agents/openai.yaml`: display name and invocation policy for other agent hosts.

## Requirements and dependencies

- **`spec-review`**: the reviewer it runs on each draft. You can also run it yourself on a written spec.
- **`intent`**: writes the brief this skill usually starts from; `intent-review` checks it.
- **`alignment`**: suggested for settling gaps left open after the gaps round.

## Tests

Evals in `evals/spec/`, all covering what happens before drafting (none of them spawns a reviewer or writes a file):

- `asks-gaps-before-drafting`: an intent brief that decides no exact behaviour; it puts the gaps to the user with recommended answers, marks the export format as a contract, and waits.
- `existing-spec-asks-what-to-change`: with `SPEC.md` already next to `INTENT.md`, it treats the run as a revision and asks what to change, writing and deleting nothing first.
- `stops-on-intent-what-open`: the brief leaves who the feature is for open; it stops and points back to the brief.

Not covered: drafting, revising, deleting the old review files, the review rounds (including which findings Claude fixes itself and which it asks about) and writing. They need the user to answer in conversation. The reviewer it runs has its own evals in `evals/spec-review/`.

```
claude plugin eval ./plugins/devloop --eval-dir evals/spec --runs 1 --scaffold --no-publish
```
