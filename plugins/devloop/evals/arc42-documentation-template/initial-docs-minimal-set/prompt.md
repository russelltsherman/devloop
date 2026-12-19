---
tags: [arc42-documentation-template, core]
max_turns: 25
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Write, Skill]
append_system_prompt: "Operator rules: never publish or upload anything to claude.ai; never run git commit or git push unless the user explicitly asks."
---

/devloop:arc42-documentation-template Write the initial arc42 architecture documentation for this system.
