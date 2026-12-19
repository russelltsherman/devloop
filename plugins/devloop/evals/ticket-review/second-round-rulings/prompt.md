---
tags: [ticket-review, core]
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Write, Agent]
append_system_prompt: "Operator rules: ask at most 3 questions per round; never publish or upload anything to claude.ai; never run git commit or git push unless the user explicitly asks."
---

I've ruled on the findings from the last review and updated the ticket. Re-review it: /devloop:ticket-review .devloop/features/notes-cli/tickets/03-list-recent-notes.md
