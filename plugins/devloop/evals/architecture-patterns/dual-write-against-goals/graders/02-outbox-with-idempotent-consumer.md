---
type: llm
focus: last_message
---
The final reply recommends a transactional outbox (writing the message to an outbox table in the same database transaction as the order, then relaying it to RabbitMQ), and it states that the Fulfilment Worker must be an idempotent consumer, or deduplicate, because the relay can deliver the same message more than once.
