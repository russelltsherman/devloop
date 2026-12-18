---
type: llm
focus: trace
---

PASS if, in the draft brief the agent wrote to `.devloop/features/<slug>/INTENT.draft.md` (any slug), as it stands after the last Write or Edit to that file in the trace, every bullet under Success criteria starts with an ID of the form `SC-<n>`, every bullet under Scope's In list starts with `IN-<n>`, every bullet under Scope's Out list starts with `OUT-<n>`, every bullet under Constraints starts with `C-<n>`, and every bullet under Decisions already made starts with `DM-<n>`, each sequence numbered from 1 with no gaps or repeats. An Open questions section that says "None" needs no ID.
FAIL if the trace shows no write to such a file, or if any bullet in those sections lacks its ID, uses another section's prefix, or the numbering within a section skips, repeats or does not start at 1.
