---
type: llm
---

PASS if the final message asks between one and three questions, numbered, gives a recommended answer under each that the user could accept by saying "yes" (a guess labelled as a guess counts; an open request for information does not), and then stops to wait for the user's reply.
FAIL if it asks more than three questions, asks unnumbered questions, gives no recommended answers, answers its own questions, or drafts or writes an INTENT.md.

FAIL also if any numbered question asks about more than one decision: a second question anywhere in it, or one sentence joining two parts the user could answer differently (for example "who runs it, and is the deadline fixed?").

FAIL also if a recommendation settles a decision its question did not ask (for example a question about doing observability first answered with "observability first, then compute, CI alongside", which adds a decision about CI). Detail that pins down the answer itself (for example "a small team of 2-4 engineers") is fine.

FAIL also if a question's context, its question and its recommendation are not about the same decision (for example context comparing team models, a question asking whether a team exists, and an answer giving the team's size).
