---
type: regex
target:
  source: file
  path: .devloop/features/notes-cli/reviews/TICKET-02-review-1.md
pattern: '^### R1-\d+.*\bC2\b'
match: "not_contains"
flags: m
---
