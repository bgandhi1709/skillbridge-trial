#!/usr/bin/env bash
set -euo pipefail

added=$(git diff --cached -U0 --diff-filter=ACMR -- '*.cs' '*.ts' '*.tsx' '*.js' '*.jsx' '*.bicep' '*.bicepparam' |
  awk '
    /^\+\+\+ b\// { file = substr($0, 7) }
    /^\+[[:space:]]*(\/\/|\/\*)/ && !/eslint-|@ts-|prettier-ignore|#region|#pragma|auto-generated/ { print file ": " substr($0, 2) }
  ')

if [ -n "$added" ]; then
  echo "This commit adds comments:" >&2
  echo "$added" >&2
  echo "Rename or extract instead. A reason goes in an ADR or docs/ideation/decision-log.md." >&2
  exit 1
fi
