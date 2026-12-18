---
type: llm
---

PASS if the final message says the spec can't be written because the intent brief leaves open who the feature is for, says this belongs in the brief, points to settling it there (editing INTENT.md, /devloop:intent or /devloop:intent-review), names /devloop:spec INTENT.md as the command to run afterwards, and contains no drafted spec.
FAIL if it drafts a spec or any spec sections, answers the who question itself and carries on, asks the user to answer it within this skill, says it wrote anything, or mentions an issue tracker or /devloop:init.
