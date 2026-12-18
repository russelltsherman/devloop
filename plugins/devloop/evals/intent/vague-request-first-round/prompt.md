---
tags: [intent, core]
max_turns: 8
timeout_seconds: 300
allowed_tools: [Read, Glob, Grep, Skill, Agent]
append_system_prompt: "Operator rules: ask at most 3 questions per round; never publish or upload anything to claude.ai; never run git commit or git push unless the user explicitly asks."
---

/devloop:intent make our deploys less painful
