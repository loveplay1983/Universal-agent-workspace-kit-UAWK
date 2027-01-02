#!/usr/bin/env bash
set -euo pipefail
TARGET=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) TARGET="$2"; shift 2 ;;
    *) echo "Unknown arg: $1"; exit 1 ;;
  esac
done
[[ -n "$TARGET" ]] || { echo "Usage: $0 --target /path/to/project"; exit 1; }
TARGET_PATH="$(cd "$TARGET" && pwd)"

for item in \
  ".agents/agents" \
  ".agents/rules" \
  ".agents/skills/sandbox-security-audit" \
  ".agents/skills/skill-trigger-eval" \
  ".agents/skills/skill-evolution-loop" \
  "playbooks" \
  "prompts/kickoff" \
  "AGENTS.kit.md"; do
  if [[ -e "$TARGET_PATH/$item" ]]; then
    rm -rf "$TARGET_PATH/$item"
    echo "[REMOVED] $item"
  fi
done
echo "[DONE] Kit v2 detached cleanly (business code, AGENTS.md & external skills untouched)."
