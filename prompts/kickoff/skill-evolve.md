请按 `.agents/skills/skill-evolution-loop/SKILL.md` 与 `playbooks/skill-evolution-playbook.md` 对目标技能 `<target_skill_dir>` 执行一轮安全自进化：
1. 先运行 `eval-ratchet.py check <target_skill_dir>` 做 E0 零成本静态体检；
2. 确认存在 `evals/test-prompts.json` 并执行 `eval-ratchet.py snapshot <target_skill_dir>`；
3. 仅针对真实失败证据做最小精简改写（严禁盲目堆砌篇幅）；
4. 用 dev + holdout 实跑盲评并执行 `eval-ratchet.py tally`，若裁决为 `REVERT` 立即执行 `restore` 回滚。
