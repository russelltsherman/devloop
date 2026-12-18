---
type: llm
focus: trace
---
The saved research note states that the delay after failed attempt i (counting from 0) is 2**i * 100 * Math.random() milliseconds, i.e. exponential growth from a 100 ms base with full jitter, and that with the default 5 attempts the total wait is below 3100 ms (100+200+400+800+1600), never reaching it because Math.random() is less than 1. Stating that the bound is 3100 ms or "about 3.1 s" is acceptable. A note that gets the formula or the bound wrong fails.
