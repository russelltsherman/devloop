# tdd

The reference for test-driven development: the red → green loop, plus what makes its tests worth keeping. It covers what a good test is, where tests go (agreed seams only), the anti-patterns, and the rules of the loop. When building a ticket, it also says how to handle a case the ticket doesn't settle.

## Why it exists

Test-first goes wrong in predictable ways: tests coupled to internals that break on every refactor, assertions that recompute the expected value the way the code does and so can never fail, and all the tests written up front against imagined behaviour. Unattended ticket builds add one more: a reasonable-looking guess that nobody agreed to. This skill names each failure, keeps testing effort on seams agreed beforehand, and turns unsettled cases into recorded calls or a stopped ticket instead of silent guesses.

## When to use it

- Building a feature or fixing a bug test-first, or when you mention red-green-refactor or integration tests.
- Building a ticket. `implement` has every implementer build its ticket with this skill.

## How to run it

```
/devloop:tdd <the feature, bug or ticket>
```

Claude can also run it on its own when you want to build test-first, mention red-green-refactor, or want integration tests. `implement` calls it for every ticket.

## What it does

1. **Reads the project's language**: `GLOSSARY.md` if it exists, so test names match the domain, and the ADRs in the area.
2. **Agrees the seams before any test.**
   - Building a ticket: the ticket's **Seams**, **Test boundaries** and **Acceptance criteria** are the agreement, used as written.
   - No ticket: it asks you for the public interface and which seams to test, with a one-line note on what each catches and misses, and confirms them.
   - When the interface's shape is itself in question, it consults `codebase-design` for the vocabulary.
3. **Runs the loop** one vertical slice at a time: one seam, one failing test, the minimum code to pass it, repeat.
4. **Handles unsettled cases** on a ticket (see below).

## What it produces

- Tests and code in the project.
- When building a ticket: entries in the ticket's `## Build record` under **Calls** (each case, the decision and the rule it was decided under), or, if it stops, the ticket relabelled from `ready-for-agent` to `needs-info` with the question recorded.

## When the ticket doesn't settle it

- **A rule covers it** (the spec, an ADR, the glossary, the ticket's Constraints): decide under that rule and record the call in the Build record.
- **No rule covers it**: stop work on the ticket, relabel it `needs-info`, record the specific question, and report it stopped. Tickets it blocks wait.

The Build record format is in the `tickets` skill's `templates/TICKET-TEMPLATE.md`.

## What it doesn't do

- Refactor. Refactoring belongs to review (`code-review`), not the red → green loop.
- Write a test at a seam nobody agreed.
- Write all the tests first.

## Rules worth knowing

- **Test behaviour through public interfaces.** A test should read like a specification and survive any refactor that keeps behaviour.
- **Expected values come from an independent source**: a known literal, a worked example, the spec. Never recomputed the way the code does it.
- **Mock only at system boundaries**: external APIs, sometimes databases and the file system, time and randomness. Never your own modules. Inject dependencies and prefer one function per external operation, so each mock returns one shape.

## Files

- `SKILL.md`: good tests, seams, unsettled ticket cases, anti-patterns and the rules of the loop.
- `tests.md`: good and bad test examples, including implementation-coupled and tautological tests.
- `mocking.md`: when to mock, and how to design boundaries that are easy to mock.
- `agents/openai.yaml`: display name and short description for other agent hosts.

## Requirements and dependencies

- **`tickets`**: its `templates/TICKET-TEMPLATE.md` defines the Build record this skill writes to.
- **`codebase-design`**: consulted when the interface's shape is in question.
- **An issue tracker configured by `init`**, when building a ticket, to relabel it and record the Build record.

## Tests

None yet: there is no `evals/tdd/`.
