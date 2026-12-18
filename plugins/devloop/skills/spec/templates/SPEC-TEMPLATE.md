# Spec format

The spec skill writes one spec per feature to `SPEC.md`. Fill every section of this template.

<spec-template>

## Problem Statement

The problem that the user is facing, from the user's perspective.

## Solution

The solution to the problem, from the user's perspective.

## User Stories

A LONG, numbered list of user stories. Each user story should be in the format of:

1. As an <actor>, I want a <feature>, so that <benefit>

<user-story-example>
1. As a mobile bank customer, I want to see balance on my accounts, so that I can make better informed decisions about my spending
</user-story-example>

This list of user stories should be extremely extensive and cover all aspects of the feature.

## Implementation Decisions

A list of implementation decisions that were made. This can include:

- The modules that will be built/modified
- The interfaces of those modules that will be modified
- Technical clarifications from the developer
- Architectural decisions
- Schema changes
- API contracts
- Specific interactions

Do NOT include specific file paths or code snippets. They may end up being outdated very quickly.

Exception: if a prototype produced a snippet that encodes a decision more precisely than prose can (state machine, reducer, schema, type shape), inline it within the relevant decision and note briefly that it came from a prototype. Trim to the decision-rich parts, not a working demo, just the important bits.

## Conventions

The cross-cutting rules every ticket cut from this spec relies on, written once here so no ticket has to decide them. State each exactly, with an example where text is involved:

- The message and error format: the stream each kind goes to, the exact shape of a message, the exit status or status code for each class of failure.
- Precedence: which error wins when several apply at once.
- How paths, identifiers and underlying OS or library errors appear in messages.
- Input handling shared across the feature: what counts as valid input, how invalid encodings and flag-like arguments are treated.
- Rules that code review checks instead of tests, such as "no network access", so tickets don't try to test them.

When a rule comes from an ADR or the glossary, link it rather than restating it. Write "None" for a bullet that has nothing in this feature.

## Testing Decisions

A list of testing decisions that were made. Include:

- A description of what makes a good test (only test external behavior, not implementation details)
- Which modules will be tested
- Prior art for the tests (i.e. similar types of tests in the codebase)
- The test mechanics tickets share: fixtures and their literal values, how time is controlled and whether time bounds are inclusive, how to check that nothing was written or changed

## Out of Scope

A description of the things that are out of scope for this spec.

## Further Notes

Any further notes about the feature: context and background. Every behaviour the feature commits to belongs in the sections above, decided.

</spec-template>
