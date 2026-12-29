请先阅读根目录 `AGENTS.md` 和 `playbooks/pause-safely.md`。

这是一个**精确 Bug 修复**任务：
- **报错现象 / 复现步骤**：<粘贴报错信息或复现操作>
- **预期结果**：<应该发生什么>

执行要求：
1. 先定位根因并用一句话解释给我听；先写（或指出）一个能稳定复现该 Bug 的失败测试。
2. 做最小外科手术式修复，严禁顺手改无关代码。
3. 重跑测试套件和 `node .agents/skills/sandbox-security-audit/scripts/check-security-invariants.mjs`。
4. 连续失败 3 次立刻按 `playbooks/pause-safely.md` 停手写 `HANDOFF.md`。
5. 按 4 段式格式汇报，明确附上复现→修复前后的命令输出。
