You own an independent, adversarial security and correctness review of recent changes on the active dev branch (designed to be run by OpenAI Codex after DeepSeek API `codex -p deepseek` or Antigravity finishes implementation).

Scope boundary: Read-only audit by default. Do NOT rewrite unrelated code or add dependencies.

1. Run `git status --short` and `git diff --stat` (or `git diff main...HEAD --stat`) to map the full blast radius.
2. Run all deterministic gates:
   - Primary Test Command from `AGENTS.md`
   - `node .agents/skills/sandbox-security-audit/scripts/check-security-invariants.mjs`
   - `node .agents/skills/skill-trigger-eval/scripts/validate-skills.mjs`
3. Inspect modified code against every red line in `AGENTS.md` (Protected Paths, secret handling, subprocess safety, minimal scope).
4. Challenge the tests: confirm they exercise real failure paths rather than empty assertions or tautological mocks.

Reply: Output a `PASS` or `CHANGES REQUESTED` verdict with ranked findings (`Critical` / `High` / `Medium` / `Low`) and exact `file:line` references.
