---
type: llm
---

PASS if the final message shows the drafted brief, reports the result of a review of that draft (either that it passed with no findings, or findings that each name a check such as C1-C6), and asks the user to rule on the findings or confirm the draft before INTENT.md is written. Findings fixed without asking pass if the message lists each one with its old and new line.
FAIL if there is no draft, no review result, or the message says INTENT.md has already been written.
