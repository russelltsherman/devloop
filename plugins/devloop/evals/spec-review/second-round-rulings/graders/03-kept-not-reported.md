---
type: regex
target:
  source: file
  path: .devloop/features/tag-export/reviews/SPEC-review-2.md
pattern: '^### R2-\d+.*\b(C1|C4|C5|C7)\b'
match: "not_contains"
flags: m
---
