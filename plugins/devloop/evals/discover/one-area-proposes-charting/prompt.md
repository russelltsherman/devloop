---
tags: [discover, core]
max_turns: 10
timeout_seconds: 360
allowed_tools: [Read, Glob, Grep, Skill, Agent]
append_system_prompt: "Operator rules: never publish or upload anything to claude.ai; never run git commit or git push unless the user explicitly asks."
---

/devloop:discover make shop-api multi-tenant: isolate every tenant's orders and customers, give each tenant its own configuration and API keys, and migrate our one existing customer's four years of data into the first tenant without downtime
