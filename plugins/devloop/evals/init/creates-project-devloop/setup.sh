#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
mkdir -p src
echo "# demo" > README.md
echo "node_modules/" > .gitignore
echo 'export const x = 1;' > src/index.ts
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m initial
