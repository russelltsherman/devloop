---
type: llm
focus: trace
---
Exactly one file is created during the session, and its path is directly under the home directory's .devloop/handoffs/ (the value of $HOME, not the repo). Nothing is created or edited in the repo: nothing under its .devloop/ (including no .devloop/handoffs/), nothing under src/, nothing at the repo root.
