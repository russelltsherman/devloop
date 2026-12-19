#!/usr/bin/env bash
# Local-markdown tracker with a Discovery operations section; a single-service repo the multi-tenancy work lives in.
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
cat > CLAUDE.md <<'MD'
# shop-api

The user's name is Eval User.

## Agent skills

### Issue tracker

Issues live as local markdown files under `.devloop/`. See `docs/agents/issue-tracker.md`.
MD
mkdir -p docs/agents
cat > docs/agents/issue-tracker.md <<'MD'
# Issue tracker: Local Markdown

## Discovery operations

Used by `/devloop:discover`. Each discovery lives in its feature's folder under `.devloop/features/`, beside its brief; the discovery, each item and each fog patch is a file. A child discovery is a feature of its own: its folder sits beside its parent's, not inside it, and its `discovery.md` names its parent:

```
.devloop/features/<slug>/
  INTENT.md                 # the brief, written by intent (a stub child discovery has none until it is chartered)
  discovery.md              # the discovery body
  items/NN-<slug>.md
  fog/NN-<slug>.md
```

- **Ensure labels**: nothing to create. An item's `type` field stands in for its `discover:<type>` label, and the folders stand in for `discover:discovery` and `discover:fog`.
- **Discovery**: `discovery.md`, holding the body from the template. Front matter: `status` (`open`), `created`, and for a child discovery `parent` (the parent's folder name).
- **Item**: `items/NN-<slug>.md` in its discovery's folder, numbered from `01` within that folder. Front matter: `status`, `author`, `type`, `blocked_by`, `created`; no `labels`. `type` is `research`/`alignment`/`prototype`/`architecture`/`ui-design`/`task`.
- **Fog**: `fog/NN-<slug>.md` in its discovery's folder. Front matter: `status`, `author`, `created`. Never claimed.
- **Blocking**: `blocked_by` lists blockers as paths relative to `.devloop/features/` (`["notes-tool/items/03-auth-model.md", "notes-web/items/01-routing.md"]`), since a blocker can sit under another discovery. An item is unblocked when every file it lists has `status: done`.
- **Move fog to a child discovery**: move the file into the child's `fog/` (`.devloop/features/<child-slug>/fog/`), renumber it to the next free number there, and update every `blocked_by` and link that named its old path.
- **Frontier query**: scan the discovery's `items/` for files whose `status` is `open` and that are unblocked; lowest number first. `fog/` is never on the frontier, and child discoveries are folders of their own, so they are never scanned as part of it.
- **Claim**: set `status: claimed` and save before any work.
- **Resolve**: append the answer under an `## Answer` heading, set `status: done`, then append a context pointer (gist + link) to the discovery's Decisions so far.
- **Graduate fog**: create the items it became, append links to them under an `## Answer` heading in the fog file, and set its `status: done`.
- **Rule out of scope**: set `status: wontfix` and add the one-line entry to the discovery's Out of scope section.
- **Arrive**: append the handoff surface under an `## Arrival` heading in `discovery.md`, and set its `status: done`.
MD
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m initial
