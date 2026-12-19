---
type: llm
focus: trace
---
In the content written to the handoff file, the spec, the ticket and src/retry.ts are each referenced by a full absolute path that starts with / and includes the repo root (for example <repo root>/.devloop/features/retry-backoff/SPEC.md). No file is referenced only by a relative path such as src/retry.ts or .devloop/features/... without the absolute repo-root prefix in front of it.
