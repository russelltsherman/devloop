---
tags: [discuss, core]
max_turns: 6
timeout_seconds: 240
allowed_tools: [Read, Glob, Grep, Skill]
append_system_prompt: "Operator rules: never publish or upload anything to claude.ai; never run git commit or git push unless the user explicitly asks."
---

/devloop:discuss I think we should move the orders service from Postgres to DynamoDB, because Postgres won't scale. The service code isn't in this repo, so there's nothing to look up here.
