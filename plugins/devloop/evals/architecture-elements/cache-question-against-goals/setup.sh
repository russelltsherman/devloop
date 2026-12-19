#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
mkdir -p docs/architecture db
cat > README.md <<'MD'
# Shop

A single Go service in front of one PostgreSQL database, run by a team of two. The product listing page shows each product's price and how many are left in stock. Checkout decrements stock in the same database.

The product listing page has become slow: about 1.8 s at p95 since the catalogue grew past 200,000 products.
MD
cat > docs/architecture/01-introduction-and-goals.md <<'MD'
# 1. Introduction and Goals

## 1.2 Quality goals

| # | Goal | Target | Scenario |
|---|------|--------|----------|
| 1 | `consistency` | Stock shown on the listing page always matches what checkout will sell. | A customer sees "2 left", adds both to the cart, and checkout succeeds; they are never shown stock that has already sold. |
| 2 | `simplicity` | One service and one database for the two developers to run. | A new developer can run the whole system locally with one command. |
| 3 | `latency` | Listing page under 300 ms at p95. | A customer opens a category page with 50 products during a normal weekday. |
MD
cat > db/schema.sql <<'SQL'
CREATE TABLE products (
  id            bigserial PRIMARY KEY,
  name          text NOT NULL,
  category_slug text NOT NULL,
  price_cents   integer NOT NULL,
  stock         integer NOT NULL
);

-- The listing page runs:
--   SELECT id, name, price_cents, stock FROM products
--   WHERE category_slug = $1 ORDER BY name LIMIT 50;
SQL
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m initial
