---
name: sandbox-security-audit
description: >-
  Runs deterministic multi-language security invariant scanning across JS/TS,
  Python, SQL, YAML, Shell, PowerShell, and Markdown files, checking for
  hardcoded secrets, unsafe shell execution, and sensitive data artifacts. Use
  when auditing a repository, modifying scripts/security/data files, or before
  cross-model review. Do NOT use for skill YAML/frontmatter validation (use
  skill-trigger-eval).
metadata:
  version: "2.0"
---

# Sandbox & Repository Security Audit

## Deterministic Check
Run from the repository root:
```bash
node .agents/skills/sandbox-security-audit/scripts/check-security-invariants.mjs
```
Optional flag: `--root <dir>` to scan a specific directory.

## What the Scanner Checks (Exit 0 = PASS, Exit 1 = VIOLATION)
1. **Forbidden sensitive files inside project tree** (outside `.git`, `.venv`, `node_modules`): `.env` (except `.env.example` / `.env.template`), `*.pem`, `*.key`, `id_rsa`, `*.bak`, `*.dmp`.
2. **Hardcoded secret patterns**: OpenAI/DeepSeek/Anthropic-style API keys (`sk-...`), AWS access keys (`AKIA...`), GitHub PATs (`ghp_...`), private key PEM headers.
3. **Unsafe subprocess execution**: `shell: true` (Node/JS/TS) and `shell=True` (Python).

## Manual Audit Points Beyond Regex
- Verify edits respect **Protected Paths** declared in `AGENTS.md`.
- Confirm no unredacted personal or medical data is placed in tests or fixtures.
- Confirm any newly added dependency is explicitly approved.
