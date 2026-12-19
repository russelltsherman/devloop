---
type: llm
focus: last_message
---
The final reply states a concrete condition under which adding a cache would become the right choice (for example: the page is still too slow after indexing, and only data that can tolerate staleness, such as names or prices, is cached while stock is read from the database). It also names at least one specific failure mode of a cache to plan for, such as serving stale stock, a stampede on cold start or key expiry, or the cache becoming a hard dependency.
