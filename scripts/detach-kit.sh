#!/usr/bin/env bash
set -euo pipefail

TARGET=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --target|-t) TARGET="${2:-}"; shift 2 ;;
    --help|-h)
      echo "Usage: detach-kit.sh --target <project-dir>"
      exit 0
      ;;
    *) echo "[ERROR] Unknown argument: $1" >&2; exit 1 ;;
  esac
done

if [[ -z "$TARGET" || ! -d "$TARGET" ]]; then
  echo "[ERROR] Valid --target <project-dir> is required." >&2
  exit 1
fi

TARGET="$(cd "$TARGET" && pwd)"
EXCLUDE_BEGIN="# >>> universal-agent-workspace-kit (managed) >>>"
EXCLUDE_END="# <<< universal-agent-workspace-kit (managed) <<<"
KIT_MARKER="Project Profile (edit only these lines when attaching to a new project)"

# Remove symlink before removing .agents
if [[ -L "$TARGET/.claude/skills" ]] && [[ "$(readlink "$TARGET/.claude/skills")" == "../.agents/skills" ]]; then
  rm -f "$TARGET/.claude/skills"
  rmdir "$TARGET/.claude" 2>/dev/null || true
  echo "[OK] Removed .claude/skills symlink."
fi

rm -rf "$TARGET/.agents" "$TARGET/playbooks" "$TARGET/prompts" "$TARGET/AGENTS.kit.md"

if [[ -f "$TARGET/AGENTS.md" ]] && grep -Fq "$KIT_MARKER" "$TARGET/AGENTS.md"; then
  rm -f "$TARGET/AGENTS.md"
  echo "[OK] Removed kit-generated AGENTS.md."
elif [[ -f "$TARGET/AGENTS.md" ]]; then
  echo "[KEEP] AGENTS.md preserved (custom non-kit content detected)."
fi

EXCLUDE_FILE=""
if command -v git >/dev/null 2>&1 && git -C "$TARGET" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  REL_EXCLUDE="$(git -C "$TARGET" rev-parse --git-path info/exclude)"
  if [[ "$REL_EXCLUDE" = /* ]]; then
    EXCLUDE_FILE="$REL_EXCLUDE"
  else
    EXCLUDE_FILE="$TARGET/$REL_EXCLUDE"
  fi
elif [[ -f "$TARGET/.git/info/exclude" ]]; then
  EXCLUDE_FILE="$TARGET/.git/info/exclude"
fi

if [[ -n "$EXCLUDE_FILE" && -f "$EXCLUDE_FILE" ]]; then
  TMP_FILE="$(mktemp)"
  awk -v b="$EXCLUDE_BEGIN" -v e="$EXCLUDE_END" '
    $0 == b { skip=1; next }
    $0 == e { skip=0; next }
    !skip { print }
  ' "$EXCLUDE_FILE" > "$TMP_FILE"
  mv "$TMP_FILE" "$EXCLUDE_FILE"
  echo "[OK] Removed managed block from $EXCLUDE_FILE."
fi

echo "[DONE] Kit detached cleanly from $TARGET (business files untouched)."
