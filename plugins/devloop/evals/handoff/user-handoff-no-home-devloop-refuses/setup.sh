#!/usr/bin/env bash
set -euo pipefail
# Only touch a sandboxed HOME: never the real one.
case "${HOME:-}" in
  /private/tmp/*|/tmp/*|/private/var/folders/*|/var/folders/*) ;;
  *) echo "refusing: HOME=${HOME:-unset} is not a temporary directory" >&2; exit 1 ;;
esac
# Deliberately no $HOME/.devloop. The repo does have a project .devloop/, which must not be used as a fallback.
rm -rf "$HOME/.devloop"
git init -q -b main
mkdir -p src .devloop/features/retry-backoff/tickets
echo "# retry-demo" > README.md
cat > .devloop/features/retry-backoff/SPEC.md <<'MD'
# Retry backoff

## Problem Statement
Calls to the billing API fail transiently and are not retried.

## Acceptance criteria
- AC1: failed calls are retried up to 5 times
- AC2: delays grow exponentially with full jitter
- AC3: total cumulative wait never exceeds 30 seconds across all attempts
MD
cat > .devloop/features/retry-backoff/tickets/03-cap-max-delay.md <<'MD'
---
status: open
author: Dana Example
labels: [ready-for-agent]
blocked_by: ["02"]
created: 2026-12-01
---
# 03: Cap total wait

## What to build
Enforce the total-wait cap from the spec.

## Acceptance criteria
- [ ] the cap from the spec holds under every attempt count
MD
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
cat > src/retry.test.ts <<'TS'
import { retry } from "./retry";

// Record each delay instead of waiting, and pin jitter at its maximum.
function recordDelays(): number[] {
  const delays: number[] = [];
  jest.spyOn(Math, "random").mockReturnValue(0.999);
  jest.spyOn(global, "setTimeout").mockImplementation(((cb: () => void, ms?: number) => {
    delays.push(ms ?? 0);
    cb();
    return 0;
  }) as unknown as typeof setTimeout);
  return delays;
}
afterEach(() => jest.restoreAllMocks());

const alwaysFails = () => Promise.reject(new Error("boom"));
const total = (xs: number[]) => xs.reduce((a, b) => a + b, 0);

test("caps total wait at 30s", async () => {
  const delays = recordDelays();
  await expect(retry(alwaysFails, 9)).rejects.toThrow("boom");
  expect(total(delays)).toBeLessThanOrEqual(30_000);
});

test("caps total wait with 10 attempts", async () => {
  const delays = recordDelays();
  await expect(retry(alwaysFails, 10)).rejects.toThrow("boom");
  expect(total(delays)).toBeLessThanOrEqual(30_000);
});
TS
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m initial
