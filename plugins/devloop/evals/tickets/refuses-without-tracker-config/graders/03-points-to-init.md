---
type: llm
---

PASS if the final message says the issue tracker or ticket labels are not configured, tells the user to run /devloop:init and then /devloop:tickets again, and contains no ticket breakdown.
FAIL if it proposes tickets or a breakdown, says it wrote or published anything, or does not point to /devloop:init.
