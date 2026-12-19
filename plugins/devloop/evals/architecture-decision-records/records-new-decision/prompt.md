---
tags: [architecture-decision-records, core]
max_turns: 15
timeout_seconds: 400
allowed_tools: [Read, Glob, Grep, Write, Skill]
append_system_prompt: "Operator rules: never publish or upload anything to claude.ai; never run git commit or git push unless the user explicitly asks."
---

/devloop:architecture-decision-records Record our decision to carry order events on RabbitMQ rather than Kafka. We're a team of three, nobody has run Kafka in production, RabbitMQ is already deployed for another service, and we expect about 50 orders a minute at peak. The downside we accept is that RabbitMQ doesn't let us replay old events the way Kafka would.
