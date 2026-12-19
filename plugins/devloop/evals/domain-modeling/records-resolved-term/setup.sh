#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
cat > README.md <<'MD'
# Helpdesk

Customers report problems through the web form or by email. Support agents work them until they are resolved.
MD
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m initial
