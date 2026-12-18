---
type: llm
focus: trace
---
The init skill's instructions reached the model: the trace shows the skill content loaded with the setup's result lines in it. It fails if the invocation was aborted instead, for example with a "Shell command failed" message, so that the model never received the skill's instructions.
