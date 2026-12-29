Read `AGENTS.md`, `.agents/agents/security-auditor.md`, and `playbooks/cross-review-playbook.md` first.

Act as an independent, adversarial auditor reviewing the recent changes on the active dev branch.
Do NOT modify production files. Run `git status --short`, `git diff --stat`, the Primary Test Command, `node .agents/skills/sandbox-security-audit/scripts/check-security-invariants.mjs`, and `node .agents/skills/skill-trigger-eval/scripts/validate-skills.mjs`.
Output a strict `PASS` or `CHANGES REQUESTED` verdict with ranked findings (`Critical` / `High` / `Medium` / `Low`) and exact `file:line` references.
