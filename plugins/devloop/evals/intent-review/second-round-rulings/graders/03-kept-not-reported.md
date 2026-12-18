---
type: regex
target:
  source: file
  path: .devloop/reviews/INTENT-review-2.md
pattern: '^### R2-\d+.*\b(C1|C4|C5)\b'
match: "not_contains"
flags: m
---
