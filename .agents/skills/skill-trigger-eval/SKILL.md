---
name: skill-trigger-eval
description: Validates AGENTS.md size cap, playbook frontmatter hygiene, and SKILL.md compliance with agentskills.io, darwin-skill 3.1 multi-line metadata, and mattpocock/skills disable-model-invocation plus Codex agents/openai.yaml parity.
---
# Skill Trigger & Spec Validator (Kit v2)

修改 `AGENTS.md`、任何 `SKILL.md`、或挂载/升级外部官方 Skill 后运行：

```bash
node .agents/skills/skill-trigger-eval/scripts/validate-skills.mjs
```

### Kit v2 修复与增强项
- 放行标准 `agentskills.io` 字段 + `disable-model-invocation`（兼容 `mattpocock/skills` 手动触发技能）。
- 完整支持多行缩进 `metadata:` 子块（兼容 `alchaincyf/darwin-skill` 3.1）。
- 检查 `disable-model-invocation: true` 时是否配套 `agents/openai.yaml`（提示 Codex 显式调用兼容）。
- 校验 `AGENTS.md` / `AGENTS.md.template` <= 12,000 字节、`SKILL.md` <= 500 行、`playbooks/*.md` 无 YAML Frontmatter。
