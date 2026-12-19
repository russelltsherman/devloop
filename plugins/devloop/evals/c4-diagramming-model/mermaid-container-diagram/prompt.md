---
tags: [c4-diagramming-model, core]
max_turns: 15
timeout_seconds: 400
allowed_tools: [Read, Glob, Grep, Write, Skill]
append_system_prompt: "Operator rules: never publish or upload anything to claude.ai; never run git commit or git push unless the user explicitly asks."
---

/devloop:c4-diagramming-model Draw a C4 container diagram of this system in Mermaid and write it to docs/architecture.md.
