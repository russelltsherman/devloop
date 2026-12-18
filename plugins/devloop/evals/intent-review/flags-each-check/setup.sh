#!/usr/bin/env bash
# A brief with exactly one planted violation per check:
# C1 Open questions missing; C2 "No deadline."; C3 "fast"; C4 CSV export in and out;
# C5 Next.js/Postgres in Scope; C6 "the old system".
set -euo pipefail
git init -q -b main
cat > INTENT.md <<'MD'
# Intent: Volunteer shift sign-up

## Goal

Volunteers at our food bank can see open shifts for the next four weeks and sign up for one without contacting a coordinator.

## Why

Coordinators spend about six hours a week arranging shifts by phone and email, and shifts still go unfilled because volunteers can't see what is open.

## Who

The same people who used the old system.

## Success criteria

- A volunteer can sign up for an open shift without contacting a coordinator.
- The sign-up page is fast.

## Scope

**In:**
- Listing open shifts for the next four weeks.
- Signing up for and cancelling a shift.
- Monthly attendance summary exported to CSV.
- A Next.js front end backed by a Postgres database.

**Out:**
- Payroll or any payment handling.
- Any CSV export.

## Constraints

- Volunteer personal data must not leave the food bank's own accounts.
- No deadline.
MD
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m initial
