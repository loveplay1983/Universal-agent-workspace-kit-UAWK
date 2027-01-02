# Hardening & Release Gate Playbook

上线/合并前必须依次通过 4 道门禁：
1. **Skill 与规则校验**：`node .agents/skills/skill-trigger-eval/scripts/validate-skills.mjs`
2. **多语言安全不变量扫描**：`node .agents/skills/sandbox-security-audit/scripts/check-security-invariants.mjs`
3. **项目自动化测试**：在本地 `.venv` 中执行项目测试命令，100% 通过。
4. **发布包隔离核查**：确认生产包排除了 `.agents/`、`prompts/`、`playbooks/`、`.venv/`、`.env`、`*.db`。
