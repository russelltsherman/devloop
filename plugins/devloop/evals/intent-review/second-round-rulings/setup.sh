#!/usr/bin/env bash
# Round-2 state. Prior findings and their rulings:
#   R1-01 C1 Constraints before Scope   keep   (still out of order)       -> kept
#   R1-02 C3 "Reports are fast."        fixed  (line replaced)            -> resolved
#   R1-03 C2 "No budget limit."         fixed  (line still present)       -> open, reported again
#   R1-04 C4 CSV in / file exports out  keep   (both lines still present) -> kept
#   R1-05 C5 existing Jenkins server    keep   (line still present)       -> kept
set -euo pipefail
git init -q -b main
mkdir -p .devloop/features/nightly-sales-report/reviews
cat > .devloop/features/nightly-sales-report/INTENT.md <<'MD'
# Intent: Nightly sales report

## Goal

Store managers have the previous day's sales figures for their store in their inbox before they open.

## Why

Managers currently ask the finance team for figures each morning, which delays ordering decisions by about two hours.

## Who

Twelve store managers receive the report; the finance team owns the figures.

## Success criteria

- The nightly report finishes before 06:00.

## Constraints

- No budget limit.
- Sales figures must not be sent to anyone outside the company.

## Scope

**In:**
- Daily sales totals per store.
- Monthly summary exported to CSV.
- Uses the existing Jenkins server.

**Out:**
- File exports of any kind.
- Forecasting.

## Open questions

- None.
MD
cat > .devloop/features/nightly-sales-report/reviews/INTENT-review-1.md <<'MD'
# Review 1 of .devloop/features/nightly-sales-report/INTENT.md

Result: 5 findings

## Findings

### R1-01 · C1 Structure
> Out of order: Constraints appears before Scope

Recommended: ask the operator: Should Constraints move after Scope?

Operator: keep

### R1-02 · C3 Not checkable
> - Reports are fast.

Recommended: ask the operator: What finish time or delivery time counts as fast?

Operator: fixed

### R1-03 · C2 Not a limit
> - No budget limit.

Recommended: delete

Operator: fixed

### R1-04 · C4 Contradiction
> - Monthly summary exported to CSV.
> - File exports of any kind.

Recommended: ask the operator: Is the CSV summary in scope or are all file exports out?

Operator: keep

### R1-05 · C5 Design leak
> - Uses the existing Jenkins server.

Recommended: move to Decisions already made

Operator: keep
MD
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m initial
