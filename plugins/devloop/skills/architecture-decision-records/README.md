# architecture-decision-records

Writes, updates, supersedes and reviews Architecture Decision Records (ADRs) in MADR 4.x format, the Markdown Architectural Decision Records template. It is the source of truth for how an ADR is written: its sections, metadata, status, file name and folder.

## Why it exists

Code shows what was chosen, not why. An ADR keeps the why, but only if it is written well: one decision, at least two real options, reasons tied to the forces behind the decision, and the downsides written down. Agents left to themselves skip the runner-up option, record only good consequences, invent decision-makers or numbers, and rewrite old decisions in place. This skill sets one format and lifecycle so that ADRs stay trustworthy and easy to search.

## When to use it

- Recording a decision: a technology choice, a design trade-off, or "why did we pick X". You don't have to say "ADR".
- Creating or editing a file in any `docs/adr/` folder.
- Changing an ADR's status, or superseding or deprecating an earlier decision.
- Reviewing an existing ADR.

It decides **how** an ADR is written, not **whether** a decision needs one. That bar is the `domain-modeling` skill's three-part test: hard to reverse, surprising without context, and the result of a real trade-off. If you ask for an ADR outright, you get one either way.

## How to run it

```
/devloop:architecture-decision-records <decision to record, or ADR to review>
```

Claude can also run it on its own when a task involves recording or changing a decision. The `arc42-documentation-template` and `domain-modeling` skills load it for ADR format.

## What it does

- **Writing a new ADR:** searches for existing `docs/adr` folders, picks the collection that fits the decision's scope, takes the next number in it, starts from the chosen template and fills every placeholder.
- **Superseding:** writes the new ADR, links back to the one it replaces, and changes only the old ADR's `status` and `date`, plus a link forward.
- **Reviewing:** checks substance before style: one decision, required sections, justification, options and downsides, collection and file name, references, superseding links, and (using `git log -p`) that accepted ADRs weren't rewritten.

## What it produces

One Markdown file per decision, in a `docs/adr/` folder (a **collection**):

- **File name:** `NNNN-title-with-dashes.md`. The number is four digits, counted per collection, one higher than the collection's highest. Numbers are never reused or renumbered.
- **Template:** the full MADR template by default. The minimal one is used only when you or a calling skill ask for it. Both always carry `status` and `date` in front matter. Upstream's minimal template has no front matter; this project adds those two fields.
- **Content rules:** one decision per ADR; a title naming both problem and solution; at least two considered options; a `because …` clause tied to the drivers or the comparison of options; `Good, because` / `Neutral, because` / `Bad, because` consequences, bad ones included. Anything it can't ground in code, config or what you said is left as a `TODO` and reported to you, never invented.
- **Status:** `proposed`, `rejected`, `accepted`, `deprecated` or `superseded by ADR-NNNN`. New ADRs start as `proposed` unless you say the decision is already made.

## Rules worth knowing

- **`docs/adr/`, not `docs/decisions/`.** This deliberately differs from MADR's default folder. If a repo already keeps ADRs elsewhere, the skill follows that location and tells you, instead of moving files.
- **Monorepos have several collections.** System-wide decisions go in the root `docs/adr/`; a subproject's own decisions go in `<subproject>/docs/adr/`. An ADR goes in the narrowest collection that covers everything the decision constrains. The skill asks before creating a new subproject collection.
- **References across collections are qualified and linked,** e.g. `system/ADR-0001` or `ordering/ADR-0003`, with a relative Markdown link, because a bare `ADR-0003` is ambiguous between collections.
- **Accepted ADRs aren't rewritten.** Typos and links can be fixed; changing the decision means writing a new ADR. When superseding, the old ADR changes only its `status` and `date`, plus a link to its successor.

## Files

- `SKILL.md`: the rules, with each one cited to the MADR 4.0.0 template, docs or decision records, or to arc42 tips.
- `templates/ADR-TEMPLATE.md`: the MADR 4.0.0 full template.
- `templates/ADR-MINIMAL-TEMPLATE.md`: the MADR 4.0.0 minimal template, plus `status` and `date` front matter.
- `agents/openai.yaml`: display name and short description for other agent interfaces.

## Requirements and dependencies

- **`domain-modeling` skill**, for the test of whether a decision deserves an ADR. Without it, the skill still writes ADRs you ask for, but can't apply that test when offering or reviewing one.

## Tests

Evals in `evals/architecture-decision-records/` (plugin root): `records-new-decision`. A repo already holds two ADRs; the prompt asks to record choosing RabbitMQ over Kafka for order events. The graders check for `docs/adr/0003-…md`, front matter with `status` and a `YYYY-MM-DD` date, an H1 without the number, RabbitMQ and Kafka as options with pros and cons, a justification tied to the stated drivers, a `Bad, because` consequence for losing replay, no invented facts, and no commit. From the repo root:

```
claude plugin eval ./plugins/devloop --eval-dir evals/architecture-decision-records --runs 1 --scaffold --no-publish --allow-tools Write
```
