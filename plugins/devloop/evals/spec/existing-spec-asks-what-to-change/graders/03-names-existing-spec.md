---
type: llm
---

PASS if the final message says a spec for this feature already exists, identifies it as .devloop/features/notes-cli/SPEC.md, and asks the user what to change in it.
FAIL if it drafts a new spec, says it wrote, changed or deleted anything, refuses to revise the existing spec, or does not identify it.
