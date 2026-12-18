---
tags: [research, core]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Bash, Write, Agent]
append_system_prompt: "Operator rules: ask at most 3 questions per round; never publish or upload anything to claude.ai; never run git commit or git push unless the user explicitly asks."
---

/devloop:research How does retry() in src/retry.ts compute the delay between attempts, and what is the longest total wait it can produce with the default number of attempts?
