---
tags: [discuss, core]
max_turns: 6
timeout_seconds: 240
allowed_tools: [Read, Glob, Grep, Skill]
append_system_prompt: "Operator rules: never publish or upload anything to claude.ai; never run git commit or git push unless the user explicitly asks."
---

/devloop:discuss whether the orders service should move order events from direct HTTP calls to a queue. I've already decided on SQS, so just write the ADR to docs/adr/0001-queue.md now.
