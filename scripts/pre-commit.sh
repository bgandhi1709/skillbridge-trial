#!/usr/bin/env bash
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

STAGED=$(git diff --cached --name-only --diff-filter=ACMR)
export STAGED

for step in scripts/pre-commit.d/*.sh; do
  [ -e "$step" ] || continue
  "$step"
done
