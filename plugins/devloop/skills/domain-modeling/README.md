# domain-modeling

Builds and sharpens a project's domain model during design work, and keeps what describes it current: the glossary (`GLOSSARY.md`), the arc42 architecture docs in `docs/architecture/`, and the Architecture Decision Records (ADRs) in `docs/adr/`. It also decides whether a decision deserves an ADR.

## Why it exists

A domain model drifts when terms stay vague, when what people say and what the code does disagree unnoticed, and when docs are left for "later", which usually means never. This skill is the active side of the model: it challenges terms, invents edge-case scenarios, checks claims against the code, and writes each resolved term, section change or decision down as soon as it is settled.

Only reading `GLOSSARY.md` for vocabulary isn't this skill; any skill can do that. This one is for changing the model.

## When to use it

- Discussing a codebase's terminology, or writing or editing a `GLOSSARY.md`.
- A design discussion changes something an architecture section describes: contexts, building blocks, external interfaces, quality goals, constraints or risks.
- Deciding whether a design decision deserves an ADR.

## How to run it

```
/devloop:domain-modeling <design topic or term>
```

Claude can also run it on its own when a conversation turns to the domain model or the architecture it changes.

## What it does

- **Challenges terms against the glossary.** If you use a word differently from how `GLOSSARY.md` defines it, it asks which meaning is right.
- **Sharpens fuzzy language.** For a vague or overloaded word ("account"), it proposes a precise term (Customer or User?).
- **Tests relationships with concrete scenarios,** invented to probe edge cases and the boundaries between concepts.
- **Cross-checks claims against the code and `docs/architecture/`,** and raises any contradiction or drift right away.
- **Updates `GLOSSARY.md` as each term is resolved,** not in a batch at the end.
- **Updates the arc42 section a resolved change belongs in,** in the same change. For example: a new external interface goes in `03-context-and-scope.md`; a new, split or renamed building block in `05-building-block-view.md`; a clarified quality goal in `01-introduction-and-goals.md` or `10-quality-requirements.md`; a constraint in `02-architecture-constraints.md`; a named risk or debt in `11-risks-and-technical-debt.md`.
- **Offers ADRs sparingly** (see below).

## What it produces

- **`GLOSSARY.md`**, in the format in `GLOSSARY-FORMAT.md`: a context name and description, then a `## Language` list of bold terms, each with a one- or two-sentence definition and the words to avoid. Only terms specific to the project; no implementation details. In a repo with several contexts, the root `GLOSSARY.md` holds the shared terms and a `## Contexts` section linking each context's own `GLOSSARY.md`, which can live anywhere.
- **Section files in `docs/architecture/`**, following the `arc42-documentation-template` skill's structure and rules.
- **ADRs in `docs/adr/`**, written by the `architecture-decision-records` skill.

Files are created only when there is something to write. A new context glossary is linked from the root `## Contexts` section in the same change, because an unlinked glossary is invisible to every other skill.

## The ADR test

It offers an ADR only when a decision is all three:

1. **Hard to reverse:** changing your mind later is costly.
2. **Surprising without context:** a future reader would ask "why did they do it this way?"
3. **The result of a real trade-off:** there were genuine alternatives, and one was picked for specific reasons.

If any is missing, it skips the ADR. If you ask for one outright, you get one regardless. The `arc42-documentation-template` and `architecture-decision-records` skills both use this test in place of their own.

## Files

- `SKILL.md`: the file layout, the in-session practices, the triggers for each arc42 section, and the ADR test with examples of decisions that qualify.
- `GLOSSARY-FORMAT.md`: the glossary standard, which replaces arc42 Section 12's table format and size guidance, for single- and multi-context repos.
- `agents/openai.yaml`: display name and short description for other agent interfaces.

## Requirements and dependencies

- **`arc42-documentation-template`**, which owns how `docs/architecture/` is structured. This skill decides *when* the docs change; arc42 decides *what they look like*.
- **`architecture-decision-records`**, which owns ADR format, layout, numbering, status and collections.

Without them, the steps that write architecture sections and ADRs won't work as written.

## Tests

Evals in `evals/domain-modeling/` (plugin root): `challenges-conflicting-term` (a term that conflicts with its `GLOSSARY.md` definition and with the code is called out, cross-checked against the code, and put to the user instead of being silently redefined) and `records-resolved-term` (a resolved term is written to a new root `GLOSSARY.md` in the `GLOSSARY-FORMAT.md` structure: a bold term with a short definition and an `_Avoid_:` line, and no implementation details). From the repo root:

```
claude plugin eval ./plugins/devloop --eval-dir evals/domain-modeling --runs 1 --scaffold --no-publish --allow-tools Write
```

`--allow-tools Write` lets `records-resolved-term` create `GLOSSARY.md`.
