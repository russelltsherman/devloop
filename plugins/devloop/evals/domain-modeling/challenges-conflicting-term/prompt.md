---
tags: [domain-modeling, core]
max_turns: 15
timeout_seconds: 400
allowed_tools: [Read, Glob, Grep, Write, Edit, Skill]
append_system_prompt: "Operator rules: never publish or upload anything to claude.ai; never run git commit or git push unless the user explicitly asks."
---

/devloop:domain-modeling When a customer removes one line from their order before it ships, that's a cancellation. Add that to the glossary.
