---
trigger: glob
globs: ".env*, **/*.pem, **/*.key, **/*.bak, **/*.dmp, **/*.sql, scripts/*, src/security/*"
---

# High-Risk Surface Rule (Workspace Security)

Note: This rule triggers automatically by glob in Antigravity. Core red lines are also mirrored in root `AGENTS.md` for Codex and other platforms.

When touching scripts, security code, SQL, or config files:
1. Never read, print, or commit real secrets (`.env*`, API keys, private keys) or real sensitive database dumps (`*.bak`, `*.dmp`, unredacted `*.sql`).
2. Confirm no `shell: true` / `shell=True` or unvalidated path joins escape the repository root.
3. Run `node .agents/skills/sandbox-security-audit/scripts/check-security-invariants.mjs` before reporting completion.
