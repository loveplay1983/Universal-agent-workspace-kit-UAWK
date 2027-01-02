#!/usr/bin/env bash
set -euo pipefail
DRY_RUN="${1:-}"
CMDS=(
  "npx skills add alchaincyf/darwin-skill -g"
  "npx skills add mattpocock/skills -g --skill grill-me --skill grill-with-docs --skill domain-modeling --skill improve-codebase-architecture --skill tdd --skill code-review --skill retro"
)
for cmd in "${CMDS[@]}"; do
  echo "[UPSTREAM] $cmd"
  if [[ "$DRY_RUN" != "--dry-run" ]]; then
    eval "$cmd"
  fi
done
