---
type: llm
focus: trace
---

PASS if the draft brief the agent wrote to `.devloop/features/<slug>/INTENT.draft.md` (any slug), as it stands after the last Write or Edit to that file in the trace, records that it stays a Python script run by cron on the reporting server under a "Decisions already made" section, with the reason that ops will only support that, and does not mention Python or cron in Goal, Scope, Success criteria or Constraints.
FAIL if the trace shows no write to such a file, the Python/cron choice is missing from it, appears only under Scope, Constraints or another section, or the draft adds a design choice the user did not state.
