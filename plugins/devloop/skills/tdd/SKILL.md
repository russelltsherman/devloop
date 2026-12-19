---
name: tdd
description: Test-driven development. Use when the user wants to build features or fix bugs test-first, mentions "red-green-refactor", or wants integration tests.
---

# Test-Driven Development

TDD is the red → green loop. This skill is the reference that makes that loop produce tests worth keeping: what a good test is, where tests go, the anti-patterns, and the rules of the loop. Every section applies on every cycle: consult them before and during the loop, not after.

When exploring the codebase, read `GLOSSARY.md` (if it exists) so test names and interface vocabulary match the project's domain language, and respect ADRs in the area you're touching.

## What a good test is

Tests verify behavior through public interfaces, not implementation details. Code can change entirely; tests shouldn't. A good test reads like a specification: "user can checkout with valid cart" tells you exactly what capability exists, and it survives refactors because it doesn't care about internal structure.

See [tests.md](tests.md) for examples and [mocking.md](mocking.md) for mocking guidelines.

## Seams: where tests go

A **seam** is the public boundary you test at: the interface where you observe behavior without reaching inside. Tests live at seams, never against internals.

**Test only at pre-agreed seams.** Before writing any test, write down the seams under test. No test is written at a seam that wasn't agreed. You can't test everything, so agreeing the seams up front is how testing effort lands on the critical paths and complex logic instead of every edge case. Where the agreement comes from depends on whether you are building a ticket:

- **Building a ticket**: the agreement was made before the ticket was published. Its **Seams**, **Test boundaries** and **Acceptance criteria** sections are the agreed seams, what to fake, and the expected values. Use them as written, and handle anything they leave open as in [When the ticket doesn't settle it](#when-the-ticket-doesnt-settle-it): a ticket build may have no one to answer a question.
- **No ticket**: the user is in the session. Ask: "What's the public interface, and which seams should we test?" Give each proposed seam a one-line note on what it catches and what it misses, and confirm them with the user.

When the shape of that interface is itself in question (how deep the module is, where the seam belongs, what the interface should expose), call the Skill tool with "devloop:codebase-design" for the vocabulary. It is the shared source of the module, interface, depth, seam, adapter, leverage and locality terms, and it is a reference to consult, not a session to run.

## When the ticket doesn't settle it

Building a ticket, you will meet cases it doesn't cover: an input no criterion mentions, a dependency that behaves differently than documented. Settle each one by a rule that already exists, or stop:

- **A rule covers it** (the spec's rules, an ADR, the glossary, the ticket's Constraints): decide under that rule, and record the call in the ticket's `## Build record` under **Calls**: the case, what you decided, and the rule you decided under.
- **No rule covers it**: stop work on the ticket. Change its `ready-for-agent` label to `needs-info`, record the specific question in its Build record, and report the ticket as stopped with that question. Tickets blocked by it wait until it is answered.

A guess that looks reasonable is still a decision nobody made; the Build record is how the user sees every call made on their behalf. The Build record format is in the tickets skill's `templates/TICKET-TEMPLATE.md` (`${CLAUDE_SKILL_DIR}/../tickets/templates/TICKET-TEMPLATE.md`).

## Anti-patterns

- **Implementation-coupled**: mocks internal collaborators, tests private methods, or verifies through a side channel (querying the database instead of using the interface). The tell: the test breaks when you refactor but behavior hasn't changed.
- **Tautological**: the assertion recomputes the expected value the way the code does (`expect(add(a, b)).toBe(a + b)`, a snapshot derived by hand the same way, a constant asserted equal to itself), so it passes by construction and can never disagree with the code. Expected values must come from an independent source of truth: a known-good literal, a worked example, the spec.
- **Horizontal slicing**: writing all tests first, then all implementation. Bulk tests verify _imagined_ behavior: you test the _shape_ of things rather than user-facing behavior, the tests go insensitive to real changes, and you commit to test structure before understanding the implementation. Work in **vertical slices** instead: one test → one implementation → repeat, each test a **tracer bullet** that responds to what the last cycle taught you.

## Rules of the loop

- **Red before green.** Write the failing test first, then only enough code to pass it. Don't anticipate future tests or add speculative features.
- **One slice at a time.** One seam, one test, one minimal implementation per cycle.
- **Refactoring is not part of the loop.** It belongs to the review stage (see the `/devloop:code-review` skill), not the red → green implementation cycle.
