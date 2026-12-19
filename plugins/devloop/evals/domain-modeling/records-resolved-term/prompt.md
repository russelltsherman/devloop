---
tags: [domain-modeling, core]
max_turns: 15
timeout_seconds: 400
allowed_tools: [Read, Glob, Grep, Write, Edit, Skill]
append_system_prompt: "Operator rules: never publish or upload anything to claude.ai; never run git commit or git push unless the user explicitly asks."
---

/devloop:domain-modeling We've settled it: what support calls a "ticket" and sales calls a "request" is a Case. A Case is a problem a customer has reported, tracked until it is resolved. It's stored in the cases table with a UUID primary key and a status enum. Record it.
