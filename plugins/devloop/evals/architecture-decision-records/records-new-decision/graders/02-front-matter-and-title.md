---
type: llm
focus: trace
---
The new ADR file the agent wrote under docs/adr/ starts with YAML front matter (between --- lines) that has a `status` field with a real value (such as proposed or accepted, not a `{…}` placeholder) and a `date` field in YYYY-MM-DD form. Its H1 heading does not contain the ADR number, and it names both the problem and the chosen solution (for example "Use RabbitMQ for order events"), not just a topic like "Messaging".
