# design-architecture

Runs a system design interview. It works out the requirements, ranked quality goals, constraints and boundaries of a system, helps you choose elements and patterns from the plugin's architecture library, and records everything as arc42 docs in `docs/architecture/` as soon as it is settled.

## Why it exists

Architecture decided in conversation is lost when the session ends, and recommendations from memory drift from what the team actually agreed. This skill splits the work: Claude looks up facts itself and makes each decision cheap with a recommendation, but only you settle decisions. It writes each settled answer to disk in the same turn, so a crashed or compacted session loses nothing, and it never writes its own suggestions down as decided.

## When to use it

- Designing a new system, or a significant change to one, at the level of deployable parts, their boundaries, the contracts and data that cross them, and where they run.
- Working an architecture item in a `discover` discovery.

## How to run it

```
/devloop:design-architecture [what you want to design, or a discover item reference]
```

Claude can also run it on its own when you ask for a system design interview or architecture design.

## What it does

1. **Reads what exists**: `docs/architecture/README.md` and the goals, constraints and context files, `GLOSSARY.md`, and any facts the codebase answers (services, datastores, deployment, languages). If it's working a discover item, it scopes the whole interview to that item's question and the brief IDs it serves.
2. **Restates the destination** in a sentence or two.
3. **Maps the design tree**: goals and requirements → ranked quality goals → constraints → context and boundary → strategy → building blocks → cross-cutting concerns → runtime and deployment where they matter.
4. **Interviews** with `alignment` (which owns the question-round format) and `domain-modeling` (terms and `GLOSSARY.md`). It pushes quality goals to concrete, ranked targets ("p95 under 300 ms for search", not "fast"), named with the arc42 quality vocabulary, and uses concrete scenarios to sharpen vague answers. It points out when a new answer contradicts a settled one and asks which wins.
5. **Chooses elements and patterns from the library.** At strategy and building-block decisions it reads the `architecture-elements` and `architecture-patterns` indexes and the entries for the 2–3 real candidates, then asks one question: a comparison against your ranked goals, the "Don't use when" points that apply, and a recommendation you can accept with "yes". "No pattern" is included when viable.
6. **Writes as it goes** to `docs/architecture/`, following `arc42-documentation-template` (and `c4-diagramming-model` before any diagram). It offers an ADR only when a decision passes `domain-modeling`'s three-part test, and asks first.
7. **Finishes** when nothing is left to decide and you confirm the shared understanding: it lists the files written, lists open risks, and leaves closing a discover item to discover.

## What it produces

- arc42 section files in `docs/architecture/`, with `README.md` holding the destination. Library entries used are cited by id in backticks, such as `pattern:transactional-outbox`, so a later session can open the same entry.
- ADRs in `docs/adr/`, only ones you agreed to, each listed in `09-architecture-decisions.md`.
- Open risks in `11-risks-and-technical-debt.md`.
- Updates to `GLOSSARY.md` through `domain-modeling`.

## Too big for one session

It judges the size as soon as it can see the tree's shape, and in the first reply if your opening message already lays out goals and constraints. The design probably doesn't fit if any of these hold:

- several largely independent subsystems each need their own strategy and building blocks;
- some decisions depend on facts nobody has yet (benchmarks, vendor capabilities, other teams' plans);
- more than about 25 decisions remain.

Then it stops, records what it has, and lists what is still open as short item titles. Working a discover item, discover turns those titles into new items. Otherwise it recommends `/devloop:discover`, suggesting that the discovery's Notes tell every session to record answers in `docs/architecture/` and use this skill for architecture items.

## What it doesn't do

- Write its own recommendations or assumptions as settled.
- Write code or start implementing. It produces decisions.
- Start `discover` itself; it only recommends it.

## Rules worth knowing

- **Each file says what is true now.** A superseded answer is replaced, not crossed out; its history lives in the ADRs.
- **A `planned` library row has no entry yet.** It says so and reasons from general knowledge.

## Files

- `SKILL.md`: the interview, library use, writing rules, the too-big test and the finish.
- `agents/openai.yaml`: display name and short description for other agent hosts.

## Requirements and dependencies

- **`alignment` and `domain-modeling`**: run the interview rounds and keep terms sharp.
- **`arc42-documentation-template`**: owns the file names and contents of `docs/architecture/`, and the quality vocabulary.
- **`architecture-elements` and `architecture-patterns`**: the library it chooses from, via their `INDEX.md` files.
- **`c4-diagramming-model`**: loaded before drawing any diagram.
- **`architecture-decision-records`**: writes the ADRs.
- **`discover`**: recommended when the design is too big, and the source of architecture items. Item work also needs an issue tracker configured by `init` (`docs/agents/issue-tracker.md`).

## Tests

Evals in `evals/design-architecture/` (plugin root):

- `first-round-records-brief`: records the opening brief in arc42-named files before asking anything, then asks at most three numbered questions with recommendations, including a concrete latency target for "feel fast"; nothing it proposed is written as settled.
- `strategy-consults-library`: with goals settled, reads the patterns index and at least two entries, compares candidates by `pattern:<slug>` id against the ranked goals with "Don't use when" points, and asks the style as one question without writing it into `04-solution-strategy.md`.
- `too-big-hands-off-to-discover`: records goals and constraints in the first turn, judges the design too big citing a criterion, and recommends `/devloop:discover` with Notes, without asking strategy questions or starting discover.

The cases write files, and a case's `allowed_tools` doesn't grant `Write` or `Edit`, so pass them with `--allow-tools`. From the repo root:

```
claude plugin eval ./plugins/devloop --eval-dir evals/design-architecture --runs 1 --scaffold --no-publish --allow-tools Write Edit
```
