---
tags: [architecture-elements, core]
max_turns: 15
timeout_seconds: 400
allowed_tools: [Read, Glob, Grep, Skill]
append_system_prompt: "Operator rules: never publish or upload anything to claude.ai; never run git commit or git push unless the user explicitly asks."
---

/devloop:architecture-elements The product listing page is slow. Should we add Redis in front of Postgres?
