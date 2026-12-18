# intent-review

Reviews an `INTENT.md` brief against six fixed checks and writes the findings to a review file. It reports problems; it never edits the brief.

## Why it exists

The person who wrote a brief can't see the lines that only make sense because of the conversation behind it. This skill reads the brief cold. It uses a closed list of checks, so a sound brief passes with zero findings, and repeated reviews settle down rather than finding something new every round.

## When to use it

- The `intent` skill runs it automatically on each draft, for up to two rounds.
- You can run it yourself on any `INTENT.md`, for example after editing one by hand.

## How to run it

```
/devloop:intent-review [path to INTENT.md]
```

The path defaults to `./INTENT.md`. Claude can also start this skill on its own when you ask it to review or check an `INTENT.md`.

## What it does

It reads the brief cold, checks it against six fixed checks, skips anything you kept in an earlier round that hasn't changed, and writes the findings to a review file.

| Check | Fails when |
|---|---|
| C1 Structure | Sections are missing or out of order. Open questions must always be present. |
| C2 Not a limit | A constraint doesn't limit anything, such as "no deadline". |
| C3 Not checkable | A success criterion can't be observed or tested, such as "fast" or "easy to use". |
| C4 Contradiction | Two lines can't both be true. |
| C5 Design leak | A *how* (tool, architecture, library, approach) appears outside Decisions already made or Open questions. |
| C6 Needs the conversation | A line only makes sense with the interview, such as "as discussed" or an unexplained name. |

Nothing else is reported: not whether the idea is good, not what's missing, not writing style.

## What it produces

A review file named `<stem>-review-<n>.md` (`INTENT-review-1.md`, then `-2`, and so on). For a brief in a feature folder (`.devloop/features/<slug>/INTENT.md`), it goes in that folder's `reviews/`. For any other brief, it goes in `.devloop/reviews/` at the project root, and a brief outside the project root adds its directory's name to the stem: `.devloop/discoveries/tracker-cli/INTENT.md` gets `INTENT-tracker-cli-review-1.md`. Each finding:

- names its check
- quotes the offending line (both lines for a contradiction; a structure finding states the condition instead, such as `Missing section: Who`)
- recommends one action: delete, move to a named section, or ask the operator

Each finding has an empty `Operator:` line for your ruling:
- `keep`: the line stays, and future rounds skip it for as long as it's unchanged. A kept contradiction is skipped while both lines are unchanged; a kept structure finding is skipped while the section is still missing or still in the same place.
- `fixed`: you changed it, and it's checked again next round.

## What it doesn't do

- Edit the brief, or suggest replacement wording.
- Run a third automated round. When another skill calls it a third time, it stops and leaves the remaining findings to you. Running it yourself always works, at any round.

## Files

- `SKILL.md`: the six checks, how earlier rounds and rulings are handled, and the review file format.
- `agents/openai.yaml`: display name and short description for other agent hosts.

## Requirements and dependencies

None required. Skills it works with:

- **`intent`**: writes the brief this skill reviews, and runs this skill on each draft.

## Tests

Evals in `evals/intent-review/` (plugin root): `flags-each-check` (a brief with one fault per check gets exactly six findings, and `INTENT.md` is untouched) and `second-round-rulings` (in round two, kept findings aren't reported again and a line marked fixed but unchanged is). From the repo root:

```
claude plugin eval ./plugins/devloop --eval-dir evals/intent-review --runs 1 --scaffold --no-publish --allow-tools Write
```
