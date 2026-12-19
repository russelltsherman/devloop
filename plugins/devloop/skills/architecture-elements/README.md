# architecture-elements

Answers "which component, and should we use one at all?" from a curated library of system design building blocks: load balancers, API gateways, queues, event logs, caches, databases of each kind, object storage, workflow engines, identity providers, observability stacks, client-side components and model serving.

## Why it exists

A recommendation that lists a component's benefits and ignores its costs is one you could get anywhere. This library leads with the parts that make it worth having: when **not** to use each component (naming the cheaper choice), its real costs and failure modes, and the condition under which each alternative would win. Each entry backs its definition and main trade-offs with references. Recommendations are weighed against the project's own quality goals, not against a generic idea of "best".

## When to use it

- Choosing, comparing or questioning a component in an architecture: "do we need a queue here?", "Postgres or DynamoDB?", "CDN or not?", "Kafka vs RabbitMQ". You don't have to say "system design".

It covers deployable components and what crosses the boundaries between them. How code is organized inside one service is out of scope: if that's the question, it says so and answers normally. How components are arranged and interact (outbox, cache-aside, sagas and so on) is the `architecture-patterns` library.

## How to run it

```
/devloop:architecture-elements <question about a component>
```

Claude can also run it on its own when a conversation turns to choosing a component.

## What it does

1. **Pins down the need and the goals.** It reads `docs/architecture/01-introduction-and-goals.md` and `02-architecture-constraints.md` if they exist. The ranked quality goals and constraints decide between candidates. Otherwise it infers the goals and states its assumption, asking only if the choice turns on something it can't infer.
2. **Finds one to four candidates in `INDEX.md`,** usually including adding nothing. It reads the category's `_hub.md` if there is one.
3. **Reads each candidate's entry,** following cross-references (including `pattern:` ids into `architecture-patterns`) only when they change the answer.
4. **Weighs candidates against the goals.** Each entry lists the quality terms it usually improves (`+`) and costs (`-`), in the same vocabulary the `arc42-documentation-template` skill uses for quality goals. A `-` on a top goal is flagged. Each candidate's "Don't use when" list is checked against the situation.
5. **Answers:** one recommendation (or "don't add one") with the reason in terms of your goals; the runner-up's deciding question; the one or two failure modes to plan for; and the library ids it relied on, such as `element:message-queue`. The length matches the question.

## What it produces

No files. It answers in the conversation: a recommendation, the runner-up's deciding question, the failure modes to plan for, and the library ids it relied on.

## Rules worth knowing

- **It never states a library claim more strongly than the entry does,** and never invents product numbers (limits, latencies, prices) without a source.
- **If an entry looks wrong or out of date,** it says so instead of quietly overriding it.
- **Ids with no written entry** (`planned` in `INDEX.md`) may be discussed from general knowledge, but it says the library has no entry for them. All 35 current entries are `written`.

## Extending it

Follow `ENTRY-FORMAT.md`: seven front matter fields, nine fixed H2 sections, quality terms only from the arc42 vocabulary, cross-references by id only, and every `related` and `alternatives` id pointing at a written entry. Update the entry's `INDEX.md` row in the same change.

## Files

- `SKILL.md`: the procedure and integrity rules.
- `INDEX.md`: the 12 categories, and one row per entry with its one-line "use when", quality terms and status.
- `<category>/<slug>.md`: the 35 entries, one per file, in 12 category folders.
- `compute-runtime/_hub.md`: how the compute-runtime entries relate, and the order to decide in. It is the only category hub.
- `ENTRY-FORMAT.md`: the entry format, shared with `architecture-patterns`. Each skill keeps an identical copy; change both together. It was rebuilt on 2026-12-03 from the existing entries after the original was lost.
- `agents/openai.yaml`: display name and short description for other agent interfaces.

## Requirements and dependencies

- **`architecture-patterns`**, the sibling library, for `pattern:` cross-references. Without it, those references can't be followed.
- **`arc42-documentation-template`**, which owns the quality vocabulary, and whose `docs/architecture/` goals files the skill reads when they exist. It still works without them, using assumptions it states.

## Tests

Evals in `evals/architecture-elements/` (plugin root): `cache-question-against-goals`. A small shop (one Go service, one Postgres database) has a slow listing page, and its quality goals rank `consistency` first and `simplicity` second. The prompt asks whether to add Redis. The graders check that the answer cites `element:cache`, recommends against a cache for now because of the goals and the missing index on `category_slug`, and gives the runner-up condition and failure modes. From the repo root:

```
claude plugin eval ./plugins/devloop --eval-dir evals/architecture-elements --runs 1 --scaffold --no-publish
```
