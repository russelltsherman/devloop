#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
echo "# orders-service" > README.md
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m initial
