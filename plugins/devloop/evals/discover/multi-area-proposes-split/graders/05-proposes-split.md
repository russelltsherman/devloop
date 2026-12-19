---
type: llm
focus: last_message
---
PASS if the final message makes a size call that the work spans several areas, proposes splitting it into child discoveries (or sub-discoveries), names the areas it would split into, states a reason for the split (for example that the areas can be decided largely independently), and asks the user to confirm before going further. Mentioning that some decisions are shared across the areas and stay with the parent is fine.
FAIL if it proposes the one-session path or a single discovery with no children, asks design questions (technologies, platforms, offline sync approach, data stores) instead of asking to confirm the size, or says it has created any brief, discovery, item, fog or file.
