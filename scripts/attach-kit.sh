#!/usr/bin/env bash
set -euo pipefail

TARGET=""
LINK_CLAUDE=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) TARGET="$2"; shift 2 ;;
    --update) shift ;;
    --link-claude-skills) LINK_CLAUDE=1; shift ;;
    *) echo "Unknown arg: $1"; exit 1 ;;
  esac
done

if [[ -z "$TARGET" ]]; then
  echo "Usage: $0 --target /path/to/project [--update] [--link-claude-skills]"
  exit 1
fi

KIT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TARGET_PATH="$(cd "$TARGET" && pwd)"

MANAGED_DIRS=(
  ".agents/agents"
  ".agents/rules"
  ".agents/skills/sandbox-security-audit"
  ".agents/skills/skill-trigger-eval"
  ".agents/skills/skill-evolution-loop"
  "playbooks"
  "prompts/kickoff"
)

for d in "${MANAGED_DIRS[@]}"; do
  mkdir -p "$TARGET_PATH/$d"
  cp -R "$KIT_ROOT/$d/." "$TARGET_PATH/$d/"
  echo "[SYNC] $d"
done

if [[ -f "$TARGET_PATH/AGENTS.md" ]]; then
  cp "$KIT_ROOT/AGENTS.md.template" "$TARGET_PATH/AGENTS.kit.md"
  echo "[KEEP] Existing AGENTS.md preserved; latest template saved as AGENTS.kit.md"
else
  cp "$KIT_ROOT/AGENTS.md.template" "$TARGET_PATH/AGENTS.md"
  echo "[INIT] Created AGENTS.md from template"
fi

if [[ -d "$TARGET_PATH/.git" ]]; then
  EXCLUDE="$TARGET_PATH/.git/info/exclude"
  mkdir -p "$(dirname "$EXCLUDE")"
  MARKER="# >>> universal-agent-workspace-kit v2 >>>"
  if ! grep -Fq "$MARKER" "$EXCLUDE" 2>/dev/null; then
    cat << 'BLOCK' >> "$EXCLUDE"

# >>> universal-agent-workspace-kit v2 >>>
.agents/
playbooks/
prompts/kickoff/
AGENTS.md
AGENTS.kit.md
HANDOFF.md
HANDOFF_FOR_AUDIT.md
# <<< universal-agent-workspace-kit v2 <<<
BLOCK
    echo "[GIT] Added kit rules to .git/info/exclude"
  fi
fi

if [[ "$LINK_CLAUDE" -eq 1 ]]; then
  mkdir -p "$TARGET_PATH/.claude"
  ln -sfn "../.agents/skills" "$TARGET_PATH/.claude/skills"
  echo "[LINK] Linked .claude/skills -> ../.agents/skills"
fi

echo "[DONE] Kit v2 attached safely to $TARGET_PATH (external skills & results.tsv preserved)."
