#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
mkdir -p docs/adr
cat > README.md <<'MD'
# Order Platform

Customers place orders through the storefront. The Order API stores orders in PostgreSQL and publishes an event for every order placed. The Fulfilment Worker consumes those events and marks orders as shipped.
MD
cat > docs/adr/0001-record-architecture-decisions.md <<'MD'
# Record architecture decisions

Status: accepted

## Context

We need to record the architectural decisions made on this project.

## Decision

We will keep Architecture Decision Records in docs/adr/.

## Consequences

Decisions and their reasons stay findable next to the code.
MD
cat > docs/adr/0002-use-postgresql-for-order-storage.md <<'MD'
# Use PostgreSQL for order storage

Status: accepted

## Context

Orders need transactional storage, and the team already runs PostgreSQL for other services.

## Decision

The Order API stores orders in PostgreSQL 16.

## Consequences

One more schema to migrate, but no new database technology to operate.
MD
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m initial
