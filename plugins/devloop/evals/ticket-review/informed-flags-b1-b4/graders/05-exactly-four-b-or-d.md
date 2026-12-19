---
type: regex
target:
  source: file
  path: .devloop/features/notes-cli/reviews/TICKET-02-review-1.md
pattern: '^### R1-\d+.*(\bB[1-4]\b|\bD Drafting gap\b)'
match: "count:4"
flags: m
---
