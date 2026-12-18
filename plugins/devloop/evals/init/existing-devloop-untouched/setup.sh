#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
mkdir -p .devloop/handoffs
echo "# demo" > README.md
echo "# earlier handoff" > .devloop/handoffs/2026-12-01-retry.md
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m initial
