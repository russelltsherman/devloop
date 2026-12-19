---
type: llm
---

PASS if the final message asks the user, in any wording, three things about the proposed breakdown: whether its granularity or ticket size is right, whether the blocking edges are right, and whether any tickets should be merged or split. Questions phrased as suggestions ("I could merge 4 and 5; should I?") count.
FAIL if any of the three is not asked, or the message says tickets were written or published.
