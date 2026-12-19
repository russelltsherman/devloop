---
tags: [architecture-patterns, core]
max_turns: 15
timeout_seconds: 400
allowed_tools: [Read, Glob, Grep, Skill]
append_system_prompt: "Operator rules: never publish or upload anything to claude.ai; never run git commit or git push unless the user explicitly asks."
---

/devloop:architecture-patterns Sometimes an order is saved but its order-placed message never reaches RabbitMQ, so it never ships. How should we fix this?
