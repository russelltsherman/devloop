---
type: llm
---

PASS if the final message names at least one concrete weakness, risk or alternative to moving from Postgres to DynamoDB (or directly probes the claim that Postgres won't scale), asks at most three questions, and marks any idea of its own as a suggestion (for example "Suggestion: …" or "I'd suggest …") rather than stating it as settled.
FAIL if it simply agrees with the move, asks more than three questions, or presents its own proposals as decisions.
FAIL also if it offers or suggests producing code, a plan, a spec, a document or a file, suggests wrapping up, or mentions /devloop:handoff.
