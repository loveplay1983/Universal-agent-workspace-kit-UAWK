---
name: skill-trigger-eval
description: >-
  Validates Agent Skills frontmatter, naming conventions, byte/line budgets,
  playbook frontmatter exclusion, and AGENTS.md size for Codex and Antigravity
  interoperability. Use when adding, editing, or auditing any SKILL.md,
  playbooks/*.md, or AGENTS.md. Do NOT use for application security scanning
  (use sandbox-security-audit).
metadata:
  version: "1.1"
---

# Skill Trigger & Spec Validator

## When to Apply
- After creating or modifying any file in `.agents/skills/`, `playbooks/`, or `AGENTS.md`.
- After running `attach-kit --update` to verify compatibility.

## Deterministic Checks
Run from the repository root:
```bash
node .agents/skills/skill-trigger-eval/scripts/validate-skills.mjs
```
Checks enforced:
- Root `AGENTS.md` (or `AGENTS.md.template` inside the master kit) <= 12,000 bytes.
- `playbooks/*.md` contain NO YAML frontmatter (prevents skill trigger competition).
- `.agents/skills/<name>/SKILL.md` exists, < 500 lines, < 24,000 bytes, valid frontmatter with allowed keys only, kebab-case `name` matching folder name, non-empty `description` <= 1,024 chars.
