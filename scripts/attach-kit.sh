#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KIT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

TARGET=""
UPDATE=0
LINK_CLAUDE=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target|-t) TARGET="${2:-}"; shift 2 ;;
    --update|-u) UPDATE=1; shift ;;
    --link-claude-skills) LINK_CLAUDE=1; shift ;;
    --help|-h)
      echo "Usage: attach-kit.sh --target <project-dir> [--update] [--link-claude-skills]"
      exit 0
      ;;
    *) echo "[ERROR] Unknown argument: $1" >&2; exit 1 ;;
  esac
done

if [[ -z "$TARGET" ]]; then
  echo "[ERROR] --target <project-dir> is required." >&2
  exit 1
fi

if [[ ! -d "$TARGET" ]]; then
  echo "[ERROR] Target directory does not exist: $TARGET" >&2
  exit 1
fi

TARGET="$(cd "$TARGET" && pwd)"
EXCLUDE_BEGIN="# >>> universal-agent-workspace-kit (managed) >>>"
EXCLUDE_END="# <<< universal-agent-workspace-kit (managed) <<<"
KIT_MARKER="Project Profile (edit only these lines when attaching to a new project)"

copy_dir() {
  local name="$1"
  rm -rf "$TARGET/$name"
  cp -R "$KIT_ROOT/$name" "$TARGET/$name"
}

echo "[1/4] Syncing .agents/, playbooks/, prompts/ into $TARGET"
copy_dir ".agents"
copy_dir "playbooks"
copy_dir "prompts"

echo "[2/4] Handling AGENTS.md"
INJECTED_AGENTS_FILE="AGENTS.md"
if [[ -f "$TARGET/AGENTS.md" ]]; then
  if [[ "$UPDATE" -eq 1 ]]; then
    echo "  [KEEP] Existing AGENTS.md preserved (--update mode)."
  elif grep -Fq "$KIT_MARKER" "$TARGET/AGENTS.md" 2>/dev/null; then
    echo "  [KEEP] Existing kit-managed AGENTS.md preserved."
  else
    cp "$KIT_ROOT/AGENTS.md.template" "$TARGET/AGENTS.kit.md"
    INJECTED_AGENTS_FILE="AGENTS.kit.md"
    echo "  [SAFE] Target already has its own AGENTS.md. Saved kit template as AGENTS.kit.md instead."
  fi
else
  cp "$KIT_ROOT/AGENTS.md.template" "$TARGET/AGENTS.md"
  echo "  [OK] Created AGENTS.md from template. Edit the Project Profile lines at the top."
fi

HAS_CLAUDE_LINK=0
if [[ "$LINK_CLAUDE" -eq 1 ]]; then
  echo "[2b] Linking .claude/skills -> .agents/skills"
  mkdir -p "$TARGET/.claude"
  ln -sfn "../.agents/skills" "$TARGET/.claude/skills"
  HAS_CLAUDE_LINK=1
elif [[ -L "$TARGET/.claude/skills" ]]; then
  HAS_CLAUDE_LINK=1
fi

echo "[3/4] Updating Git local exclude (supports standard repos & worktrees)"
EXCLUDE_FILE=""
if command -v git >/dev/null 2>&1 && git -C "$TARGET" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  REL_EXCLUDE="$(git -C "$TARGET" rev-parse --git-path info/exclude)"
  if [[ "$REL_EXCLUDE" = /* ]]; then
    EXCLUDE_FILE="$REL_EXCLUDE"
  else
    EXCLUDE_FILE="$TARGET/$REL_EXCLUDE"
  fi
elif [[ -d "$TARGET/.git" ]]; then
  EXCLUDE_FILE="$TARGET/.git/info/exclude"
fi

if [[ -n "$EXCLUDE_FILE" ]]; then
  mkdir -p "$(dirname "$EXCLUDE_FILE")"
  touch "$EXCLUDE_FILE"
  TMP_FILE="$(mktemp)"
  awk -v b="$EXCLUDE_BEGIN" -v e="$EXCLUDE_END" '
    $0 == b { skip=1; next }
    $0 == e { skip=0; next }
    !skip { print }
  ' "$EXCLUDE_FILE" > "$TMP_FILE"
  {
    cat "$TMP_FILE"
    echo "$EXCLUDE_BEGIN"
    echo "/.agents/"
    echo "/playbooks/"
    echo "/prompts/"
    echo "/$INJECTED_AGENTS_FILE"
    echo "/HANDOFF.md"
    [[ "$HAS_CLAUDE_LINK" -eq 1 ]] && echo "/.claude/skills"
    echo "$EXCLUDE_END"
  } > "$EXCLUDE_FILE"
  rm -f "$TMP_FILE"
  echo "  [OK] Managed exclude block written to $EXCLUDE_FILE (business .gitignore untouched)."
else
  echo "  [WARN] Target is not a Git repository (no .git). Skipped .git/info/exclude."
  echo "         After running 'git init', re-run attach-kit.sh --target \"$TARGET\" --update."
fi

echo "[4/4] Done! Next: edit Project Profile in $INJECTED_AGENTS_FILE and run:"
echo "  node .agents/skills/skill-trigger-eval/scripts/validate-skills.mjs"
echo "  node .agents/skills/sandbox-security-audit/scripts/check-security-invariants.mjs"
