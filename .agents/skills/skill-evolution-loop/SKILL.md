---
name: skill-evolution-loop
description: Automated self-improving evaluation loop (E0 static health check + E2 blind A/B ratchet with tie-goes-to-shorter and results.tsv ledger), aligned with darwin-skill 3.1, Karpathy autoresearch, and Microsoft SkillOpt.
disable-model-invocation: true
metadata:
  author: universal-agent-workspace-kit-v2
  version: "2.0.0"
  upstream_reference: https://github.com/alchaincyf/darwin-skill
---
# Skill Evolution Loop (Kit v2 内置自进化棘轮)

本技能将 `darwin-skill 3.1`、`karpathy/autoresearch` 与 `microsoft/SkillOpt` 的核心行为棘轮固化为**零第三方依赖 Python 工具**（`scripts/eval-ratchet.py`），按需手动触发，严禁全量自动后台烧额度。

## 5 步执行闭环
1. **E0 零成本静态体检**：
   `python3 .agents/skills/skill-evolution-loop/scripts/eval-ratchet.py check <target_skill_dir>`
2. **初始化测试集与台账**（首次执行）：
   `python3 .agents/skills/skill-evolution-loop/scripts/eval-ratchet.py init-eval <target_skill_dir>`
3. **修改前原子快照**：
   `python3 .agents/skills/skill-evolution-loop/scripts/eval-ratchet.py snapshot <target_skill_dir>`
4. **实跑对比与去线索盲评**：用旧版与新版分别实跑 `test-prompts.json`（dev + holdout），由独立评委盲评打分，写入 `votes.json`。
5. **机械裁决与留退**：
   `python3 .agents/skills/skill-evolution-loop/scripts/eval-ratchet.py tally <target_skill_dir> <votes.json>`
   - 若返回 `REVERT`，立即执行 `restore <target_skill_dir>` 回滚，并将失败原因记入 `results.tsv` 避免重复踩坑。

详细评分量表与证据分级见 `references/rubric-e0-e3.md`。
