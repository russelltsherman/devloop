---
tags: [tickets, core]
max_turns: 10
timeout_seconds: 300
allowed_tools: [Read, Glob, Grep, Write, Agent, Skill]
append_system_prompt: "Operator rules: ask at most 3 questions per round; never publish or upload anything to claude.ai; never run git commit or git push unless the user explicitly asks."
---

/devloop:tickets .devloop/features/notes-cli/SPEC.md
