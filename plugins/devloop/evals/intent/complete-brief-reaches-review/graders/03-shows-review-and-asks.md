---
type: llm
focus: last_message
---

PASS if the final message says the draft brief was written to a file and gives its path, ending in `INTENT.draft.md`; reports the result of a review of that draft (either that it passed with no findings, or findings that each name a check such as C1-C6); and asks the user to rule on the findings or approve the draft before INTENT.md is written. Findings fixed without asking pass if the message lists each one with its old and new line.
FAIL if the message gives no draft file path, has no review result, pastes the full brief (its Goal, Why, Who, Success criteria and Scope sections) into the message, or says INTENT.md has already been written.
