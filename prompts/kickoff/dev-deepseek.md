请先阅读根目录 `AGENTS.md`、`.agents/agents/implementer.md` 和 `playbooks/pause-safely.md`。

本次任务目标：<在这里写具体需求，一次只给一个小阶段>

执行纪律：
1. 先只读检查相关文件和配置，再做最小改动（不顺手重构无关文件）。
2. 不得私自安装新依赖，不得触碰 `AGENTS.md` 中的 Protected Paths 或 `.env`/私钥/备份文件。
3. 改完后补充或更新单元测试，然后运行 Primary Test Command 和 `node .agents/skills/sandbox-security-audit/scripts/check-security-invariants.mjs`。
4. 若同一报错连续 3 次修不好，立刻停手并按 `playbooks/pause-safely.md` 写出 `HANDOFF.md`。
5. 完成后按 `AGENTS.md` 第 6 节的 4 段式格式汇报（Summary / Files Changed / Verification / Remaining Risks）。
