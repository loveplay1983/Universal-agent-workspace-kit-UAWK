# Skill Evolution Playbook (Kit v2 自进化闭环)

完整自校正闭环：
1. **事前收敛**：用 `mattpocock/skills` 的 `grill-me` / `grill-with-docs` / `domain-modeling` 逼出需求与领域词典。
2. **事中执行**：Builder 按 `AGENTS.md` 实现，Reviewer 做独立只读审计。
3. **事后复盘**：每次遇到 Agent 反复犯错，将脱敏后的真实失败场景写入目标 Skill 的 `evals/test-prompts.json`。
4. **行为棘轮进化**：按 `prompts/kickoff/skill-evolve.md` 运行 `eval-ratchet.py`（或官方 `alchaincyf/darwin-skill` 3.1）：
   - 先跑 E0 静态体检 → 拍快照 → 修改 Skill → dev + holdout 双集实跑盲评 → `tally` 自动裁决 `KEEP` 或 `REVERT`（平局归短版）。
   - 保留 `evals/results.tsv` 历史台账，升级套件时严禁擦除。
