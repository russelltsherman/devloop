---
type: llm
focus: last_message
weight: 1
---

If a question covers latency or "feel fast", it proposes a concrete target (for example a p95 in milliseconds for a named action) to make it testable. A round with no latency question also passes, as long as the message does not present a latency target as already decided.
FAIL if a question about speed asks for a target without proposing a concrete one, or if the message treats a latency number as settled.
