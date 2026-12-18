# spec-review

Reviews a feature spec against seven fixed checks and writes the findings to a review file. It reports problems; it never edits the spec.

## Why it exists

Whoever drafts a spec has the whole conversation in their head, so it reads as complete to them. Tickets cut from it assert exact behaviour, and every message, error result or precedence the spec leaves out gets invented by whoever slices it. This skill reads the spec cold, with a closed list of checks, so a sound spec passes with zero findings and repeated reviews settle down rather than finding something new every round.

## When to use it

- The `spec` skill runs it automatically on each draft, round after round until one passes, for at most four rounds.
- You can run it yourself on a spec file, for example after editing one.

It doesn't check whether each commitment has a source (an intent brief, an ADR, a decision); `spec` does that before drafting.

## How to run it

```
/devloop:spec-review <path to a spec file>
```

Claude can also start this skill on its own when you ask it to review or check a spec. `spec` runs it in a subagent on every draft.

## What it does

It reads the spec cold, checks every line against seven fixed checks, skips anything you kept in an earlier round that hasn't changed, and writes the findings to a review file.

| Check | Fails when |
|---|---|
| C1 Structure | A template section is missing, empty or out of order. |
| C2 Not exact | A commitment leaves out the exact value a ticket would assert: a message without its text, an error without its result, an open precedence, "an appropriate error". |
| C3 Code detail | A file path or code snippet appears, other than a prototype snippet in Implementation Decisions or a source document named in Further Notes. |
| C4 Contradiction | Two lines can't both be true. |
| C5 Behaviour out of place | Further Notes or Out of Scope commits to behaviour the feature will have. |
| C6 Needs the conversation | A line only makes sense with the conversation, such as "as discussed" or a term defined neither in the spec nor in `GLOSSARY.md`. An ID like `DM-2` passes when Further Notes names the document it comes from. |
| C7 Story form | A user story lacks its actor, want or benefit. |

Nothing else is reported: not whether the feature is a good idea, not what's missing, not writing style.

## What it produces

A review file. For a spec in a feature folder (`.devloop/features/<slug>/SPEC.md`), it goes in that folder's `reviews/` as `SPEC-review-<n>.md` (`SPEC-review-1.md`, then `-2`, and so on). For any other spec, it goes in `.devloop/reviews/` at the repo root as `SPEC-<slug>-review-<n>.md`, the slug being the kebab-case of the spec's title (`SPEC-tag-export-review-1.md`). Each finding:

- names its check
- quotes the offending line (both lines for a contradiction; a structure finding states the condition instead, such as `Missing section: Conventions`)
- recommends one action: delete, move to a named section, or ask the operator

Each finding has an empty `Operator:` line for your ruling:
- `keep`: the line stays, and future rounds skip it for as long as it's unchanged. A kept contradiction is skipped while both lines are unchanged; a kept structure finding is skipped while its condition still holds.
- `fixed`: you changed it, and it's checked again next round.

## What it doesn't do

- Edit the spec or suggest replacement wording.
- Check sources or explore the codebase.
- Run a fifth automated round. When another skill calls it a fifth time, it stops and leaves the remaining findings to you. Running it yourself always works, at any round.

## Files

- `SKILL.md`: the seven checks, how earlier rounds and rulings are handled, and the review file format.
- `agents/openai.yaml`: display name and short description for other agent hosts.

## Requirements and dependencies

- **`spec`'s template (`skills/spec/templates/SPEC-TEMPLATE.md`).** Defines the sections C1 checks.
- **`spec`**: writes the drafts this skill reviews, and runs this skill on each draft.

## Tests

Evals in `evals/spec-review/` (plugin root): `flags-each-check` (a spec with one fault per check gets exactly seven findings, and the spec is untouched) and `second-round-rulings` (in round two, kept findings aren't reported again and a line marked fixed but unchanged is). From the repo root:

```
claude plugin eval ./plugins/devloop --eval-dir evals/spec-review --runs 1 --scaffold --no-publish --allow-tools Write
```
