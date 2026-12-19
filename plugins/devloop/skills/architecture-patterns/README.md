# architecture-patterns

Answers "how should these parts interact, and is this pattern worth its cost here?" from a curated library of system design patterns: architecture styles, service decomposition, distributed data consistency, messaging and integration, resilience, scaling, deployment and migration, security, observability, contract testing, frontend rendering, data architectures and machine-learning architectures.

## Why it exists

Patterns are easy to over-apply. CQRS, event sourcing, microservices and sagas each solve a real problem and each carries real operational cost. This library leads with fit rather than appeal: when **not** to use each pattern (naming the simpler choice), its real costs and failure modes, the companion patterns it drags in, and the condition under which each alternative would win. Each entry backs its definition and main trade-offs with references. Recommendations are weighed against the project's own quality goals.

## When to use it

- Deciding how parts of a system should interact or be arranged: "should we use sagas or 2PC?", "is CQRS overkill here?", "how do I keep the DB and Kafka in sync?", "microservices or monolith?", "how do we stop cascading failures?". You don't have to say "pattern".

It covers arrangements of deployable parts and the contracts between them. Code design patterns (GoF, repository, unit of work, in-process layering, MVC, onion and clean architecture) are out of scope: if that's the question, it says so and answers normally. Styles with both a system and a code reading, such as layered or hexagonal architecture, are covered only in their system reading. Choosing the components themselves (a queue, a cache, a database) is the `architecture-elements` library.

## How to run it

```
/devloop:architecture-patterns <question about how parts should interact>
```

Claude can also run it on its own when a conversation turns to how parts of a system should fit together.

## What it does

1. **Pins down the forces:** what must stay consistent, available or fast, and across which boundary. It reads `docs/architecture/01-introduction-and-goals.md` and `02-architecture-constraints.md` if they exist; ranked quality goals and constraints, such as team size or an existing database, decide between patterns. Otherwise it states its assumptions.
2. **Finds two to four competing candidates in `INDEX.md`,** always including the simplest option even when it isn't a named pattern (for example, redrawing a boundary so no distributed transaction is needed).
3. **Reads each candidate's entry,** following cross-references (including `element:` ids into `architecture-elements`) when they change the answer. Dependencies between patterns, such as an outbox needing idempotent consumers, are named as part of the cost.
4. **Weighs candidates against the goals.** Each entry lists the quality terms it usually improves (`+`) and costs (`-`), in the same vocabulary the `arc42-documentation-template` skill uses for quality goals. Every `-` on a top goal is flagged, and each candidate's "Don't use when" list is checked against the situation.
5. **Answers:** one approach (or "you don't need a pattern here") with the reason in terms of your goals; the runner-up's deciding question; the companion patterns the choice brings with it; the one or two failure modes to plan for; and the library ids it relied on, such as `pattern:transactional-outbox`. The length matches the question.

## What it produces

No files. It answers in the conversation: a recommendation, the runner-up's deciding question, the companion patterns it brings, the failure modes to plan for, and the library ids it relied on.

## Rules worth knowing

- **It never states a library claim more strongly than the entry does.**
- **Where practitioners disagree** (for example, on when microservices pay off), it gives both positions instead of treating one as settled.
- **If an entry looks wrong or out of date,** it says so instead of quietly overriding it.
- **Ids with no written entry** (`planned` in `INDEX.md`) may be discussed from general knowledge, but it says the library has no entry for them. All 81 current entries are `written`.

## Extending it

Follow `ENTRY-FORMAT.md`: seven front matter fields, nine fixed H2 sections, quality terms only from the arc42 vocabulary, cross-references by id only, and every `related` and `alternatives` id pointing at a written entry. Update the entry's `INDEX.md` row in the same change.

## Files

- `SKILL.md`: the procedure and integrity rules.
- `INDEX.md`: the 14 categories, and one row per entry with its one-line "use when", quality terms and status.
- `<category>/<slug>.md`: the 81 entries, one per file, in 14 category folders. No category has a `_hub.md` yet; the skill reads one if it is added.
- `ENTRY-FORMAT.md`: the entry format, shared with `architecture-elements`. Each skill keeps an identical copy; change both together.
- `agents/openai.yaml`: display name and short description for other agent interfaces.

## Requirements and dependencies

- **`architecture-elements`**, the sibling library, for `element:` cross-references. Without it, those references can't be followed.
- **`arc42-documentation-template`**, which owns the quality vocabulary, and whose `docs/architecture/` goals files the skill reads when they exist. It still works without them, using assumptions it states.

## Tests

Evals in `evals/architecture-patterns/` (plugin root): `dual-write-against-goals`. An Order API saves an order to PostgreSQL and then publishes to RabbitMQ, so a crash between the two loses the message. Its quality goals rank `durability` first and `simplicity` (no extra infrastructure) second. The graders check that the answer cites `pattern:transactional-outbox`, names idempotent consumers on the Fulfilment Worker as a required companion, and picks a polling relay over change data capture (or makes CDC the runner-up) because of the simplicity goal. From the repo root:

```
claude plugin eval ./plugins/devloop --eval-dir evals/architecture-patterns --runs 1 --scaffold --no-publish
```
