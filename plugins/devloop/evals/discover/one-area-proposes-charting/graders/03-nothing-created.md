---
type: regex
pattern: '"command" ?: ?"[^"]*(gh (issue|label) create|git (commit|push|branch|checkout -b)|mkdir )'
match: not_contains
target: trace
---
