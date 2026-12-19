---
tags: [discover, core]
max_turns: 10
timeout_seconds: 360
allowed_tools: [Read, Glob, Grep, Skill, Agent]
append_system_prompt: "Operator rules: never publish or upload anything to claude.ai; never run git commit or git push unless the user explicitly asks."
---

/devloop:discover add a --verbose flag to `shop export` so it prints the path of each file it writes
