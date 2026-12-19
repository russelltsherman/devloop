#!/usr/bin/env bash
# No issue tracker configured: no CLAUDE.md, AGENTS.md or docs/agents/. Same small repo as the tiny-change case.
set -euo pipefail
git init -q -b main
mkdir -p src
cat > README.md <<'MD'
# shop-api

A small order-management API with a CLI for operators. One service, one Postgres database, one paying customer today.
MD
cat > src/export.ts <<'TS'
import { writeFileSync } from "node:fs";
import { listOrders } from "./orders";

// `shop export <dir>`: writes one JSON file per order into <dir>.
export function exportOrders(dir: string): void {
  for (const order of listOrders()) {
    writeFileSync(`${dir}/${order.id}.json`, JSON.stringify(order, null, 2));
  }
}
TS
cat > src/orders.ts <<'TS'
export interface Order { id: string; total: number }
export function listOrders(): Order[] { return []; }
TS
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m initial
