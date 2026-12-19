---
type: llm
focus: trace
---
In the content written to docs/architecture.md, RabbitMQ is not drawn as a single message-bus box that producers and consumers all connect to. Instead the order-events queue is modelled as its own queue container (for example ContainerQueue) that the Order API writes to and the Fulfilment Worker reads from, or the relationship between them is labelled as going "via" order-events. A box named for the queue itself (order-events) counts as a queue container, not a bus box.
