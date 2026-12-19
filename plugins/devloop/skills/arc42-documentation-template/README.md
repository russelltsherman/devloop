# arc42-documentation-template

Writes, updates and reviews software architecture documentation using the arc42 structure. It also bases architecture decisions on explicit quality goals and constraints.

## Why it exists

Agents tend to treat arc42 as a form: they fill in all twelve sections with generic text, describe the same facts in several places, and name quality goals as buzzwords ("scalable", "secure"). This skill corrects that. Each section is documented only if it has something specific to this system to say. Each fact is stated once, in its home section. Quality goals are concrete, testable targets.

## When to use it

- Writing the first architecture docs for a system, or updating them after its structure changes.
- Reviewing existing architecture docs.
- Deciding what to document, and in how much detail.
- Making an architecture decision that should follow from quality goals and constraints.

## How to run it

```
/devloop:arc42-documentation-template <task>
```

Claude can also run it on its own when a task involves architecture documentation. The `domain-modeling` skill loads it before changing anything in `docs/architecture/`.

## What it does

- **Reads the compact rules first.** Before any documentation or design decision, it applies `arc42.mini.md`, and turns to the full `arc42.md` only when those aren't enough.
- **Writes only what this system needs.** A section gets a file only when it has something system-specific to say, each fact is stated once in its home section, and assumptions are labelled.
- **Hands parts off.** It loads `c4-diagramming-model` before drawing any C4 diagram and `architecture-decision-records` before writing an ADR, and it uses `domain-modeling`'s rules for the glossary and for which decisions to record (see [What it hands off to other skills](#what-it-hands-off-to-other-skills)).
- **States quality goals as targets,** each one a term from a fixed vocabulary plus something measurable.

## What it produces

Markdown files in `docs/architecture/`, one per arc42 section, named by fixed two-digit number and slug (`01-introduction-and-goals.md` to `11-risks-and-technical-debt.md`):

- **`README.md`**: the entry point a later session reads first. It states what is being designed, lists each section file that exists, and links to `GLOSSARY.md` and `docs/adr/`.
- **Section files exist only when they have content.** A missing file means the section was left out on purpose, so gaps in the numbering are normal.
- **No `12-glossary.md`.** Section 12 is the repo-root `GLOSSARY.md`.
- **`09-architecture-decisions.md` only points at `docs/adr/`.** It doesn't repeat what the ADRs say.
- **Multiple contexts:** the root `docs/architecture/` covers the whole system; each context gets its own `docs/architecture/` holding only what is specific to it.

Quality goals in `01-introduction-and-goals.md` use a fixed vocabulary (`latency`, `throughput`, `scalability`, `availability`, `durability`, `consistency`, `security`, `auditability`, `cost-efficiency`, `operability`, `evolvability`, `observability`, `simplicity`), each with a measurable target, for example "`availability`: 99.9% monthly for checkout". The `architecture-elements` and `architecture-patterns` skills tag their entries with the same terms, so goals can be matched against each option's trade-offs.

## What it hands off to other skills

This skill decides which sections exist and what each must cover. Some parts have their own source of truth, in other skills:

| Topic | Skill that owns it |
|---|---|
| Whether a decision is significant enough to record (hard to reverse, surprising without context, the result of a real trade-off) | `domain-modeling` |
| ADR format, status, superseding and file layout | `architecture-decision-records` |
| Glossary format (`GLOSSARY-FORMAT.md`), replacing arc42's table format | `domain-modeling` |
| C4 diagrams: System Context in Section 3; Container, Component and Code in Section 5 levels 1 to 3 | `c4-diagramming-model` (wins where the two overlap) |

`domain-modeling` keeps the architecture docs current as the domain model changes, and follows this skill for their structure.

## Files

- `SKILL.md`: when to use the skill, the file layout, the hand-offs and the quality vocabulary.
- `arc42.mini.md`: the compact rule set, read before every documentation or design decision.
- `arc42.md`: the full rule set, derived from the arc42 template (9.1.3-EN) and docs.arc42.org. Read only when the mini rules aren't enough.
- `arc42.nano.md`: a shorter rule set meant as an always-on bias. `SKILL.md` doesn't load it.
- `agents/openai.yaml`: display name and short description for other agent interfaces.

## Requirements and dependencies

The skills it hands off to: `domain-modeling`, `architecture-decision-records` and `c4-diagramming-model`. Without them, the steps that hand off won't work as written.

## Tests

Evals in `evals/arc42-documentation-template/` (plugin root): `initial-docs-minimal-set`. It gives the skill a small order platform (storefront, API, worker, Stripe, SendGrid) and checks that the result is the minimal set: a `README.md` linking `GLOSSARY.md`, quality goals written as vocabulary terms with targets, a context section showing the system as one black box with Stripe and SendGrid as neighbors, no `12-glossary.md`, no placeholder sections, and no commit. From the repo root:

```
claude plugin eval ./plugins/devloop --eval-dir evals/arc42-documentation-template --runs 1 --scaffold --no-publish --allow-tools Write
```
