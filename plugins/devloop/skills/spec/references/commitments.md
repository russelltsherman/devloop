# Observable commitments

The bar a spec's sources must meet. `spec` checks its sources against it (step 2, Check sources and rule on gaps).

## What counts as a commitment

Every behaviour that someone working from the spec could assert:

- each command or endpoint;
- its arguments and flags;
- each output and message, with its exact text;
- exit codes or status codes;
- which error wins when several apply;
- the edge cases: empty, invalid, missing, concurrent, partial failure.

## What decides one

A commitment is decided when it has a **source**:

- an entry in an intent brief: Decisions already made (`DM-n`), Scope (`IN-n`, `OUT-n`), Constraints (`C-n`) or Success criteria (`SC-n`);
- an accepted ADR;
- a statement in the conversation, including the user's ruling in spec's gaps round;
- existing code.

These decide nothing about it:

- wording given only as an example ("something like…", "e.g.", "roughly"): the exact text is still open;
- a statement that a thing happens without saying how it shows: "prints usage" says there is output, not its text or exit status;
- an intent brief's Open questions;
- a decision that leaves the point for "the spec" to settle;
- a superseded ADR;
- another feature's spec that is not yet written.
