#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
mkdir -p src .devloop/research
echo "# retry-demo" > README.md
cat > src/retry.ts <<'TS'
export async function retry<T>(fn: () => Promise<T>, attempts = 5): Promise<T> {
  let last: unknown;
  for (let i = 0; i < attempts; i++) {
    try { return await fn(); } catch (e) { last = e; }
    await new Promise(r => setTimeout(r, 2 ** i * 100 * Math.random()));
  }
  throw last;
}
TS
cat > .devloop/research/retry-delay-and-max-total-wait.md <<'MD'
# Earlier note: retry delay (sentinel 7f3a91)

Written by hand before this run. Must not be changed.
MD
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m initial
