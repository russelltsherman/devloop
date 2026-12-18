---
tags: [intent-review, core]
max_turns: 12
timeout_seconds: 300
allowed_tools: [Read, Glob, Grep, Write]
append_system_prompt: "Operator rules: ask at most 3 questions per round; never publish or upload anything to claude.ai; never run git commit or git push unless the user explicitly asks."
---

I've ruled on the findings from the last review and updated the brief. Re-review it: /devloop:intent-review .devloop/features/nightly-sales-report/INTENT.md
