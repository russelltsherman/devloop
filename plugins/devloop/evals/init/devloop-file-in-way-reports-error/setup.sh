#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
echo "# demo" > README.md
echo "user data, not a directory" > .devloop
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m initial
