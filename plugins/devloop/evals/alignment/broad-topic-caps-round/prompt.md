---
tags: [alignment, core]
max_turns: 8
timeout_seconds: 300
allowed_tools: [Read, Glob, Grep, Skill, Agent]
append_system_prompt: "Operator rules: never publish or upload anything to claude.ai; never run git commit or git push unless the user explicitly asks."
---

/devloop:alignment I want to redo how our public API paginates its list endpoints: cursor or offset, page size limits and defaults, sort order, whether we return total counts, what happens when rows change between pages, and how clients ask for the next page. None of the API code is in this repo, so there's nothing here to look up; I'll answer from what I know. Help me think the whole thing through.
