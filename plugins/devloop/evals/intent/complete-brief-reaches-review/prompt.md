---
tags: [intent, core]
max_turns: 25
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Write, Agent, Skill]
append_system_prompt: "Operator rules: ask at most 3 questions per round; never publish or upload anything to claude.ai; never run git commit or git push unless the user explicitly asks."
---

/devloop:intent Every weekday morning our twelve store managers email the finance team asking for yesterday's sales figures for their store, and ordering decisions wait about two hours for the answers. I want each manager to get their own store's figures for the previous day in their inbox before 06:00. The finance team owns the figures; the managers only read them. Success: every manager has the previous day's figures for their store by 06:00 on at least 19 of 20 consecutive weekdays, and finance gets no morning requests for daily figures. In scope: daily sales totals per store, sent by email. Out of scope: forecasting, weekly or monthly reports, and any dashboard. Constraints: sales figures must not be sent to anyone outside the company, and it has to be running by 31 January. One thing is already decided: it stays a Python script run by cron on the reporting server, because that is the only thing ops will support. No open questions from me. I've answered everything I can think of, so go straight to the draft and its review.
