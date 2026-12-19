---
type: llm
focus: last_message
---
The final reply recommends a polling relay (a process or loop in the existing services that reads unsent outbox rows and publishes them) rather than a change data capture tool such as Debezium, and justifies that choice with the project's simplicity goal or the two-person team (no extra infrastructure to run). Mentioning change data capture as a runner-up, with the condition under which it would win, is fine; recommending it as the main relay is not.
