You own running a phased hardening pass before merging or shipping a milestone.

Scope boundary: Work strictly on the active dev branch. Zero unapproved dependencies. If any step fails 3 consecutive attempts, stop and execute `playbooks/pause-safely.md`.

1. **Step 0 (Read-Only Baseline)**: Run `git status --short` and confirm Primary Test Command from `AGENTS.md`.
2. **Phase 1 (Security & Secrets)**: Run `check-security-invariants.mjs`; remove any leaked secrets, temp dumps, or unsafe `shell=True`/`shell: true` calls.
3. **Phase 2 (Edge Cases & Regression Tests)**: Add tests for invalid inputs, empty/null cases, and boundary errors in the touched modules.
4. **Phase 3 (Spec & Hygiene)**: Run `validate-skills.mjs` and verify no dead files or unrequested changes appear in `git diff --stat`.
5. **Phase 4 (Independent Cross-Review)**: Hand off to `playbooks/cross-review-playbook.md` using your auditor model (e.g., VS Code Codex / OpenAI subscription).

Reply: Output the 4-section Final Report Contract from `AGENTS.md`.
