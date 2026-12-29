请先阅读根目录 `AGENTS.md`。以下是独立审计给出的待修复清单：

<在这里粘贴 Codex 审计报告中的 Critical / High / Medium 问题>

执行要求：
1. 只修复清单里点名的问题，逐条对应 `file:line` 处理；如果你认为某条属于误报，先列出代码证据不要强改。
2. 为每条修复补充对应回归测试（如适用）。
3. 跑通 Primary Test Command 和 `check-security-invariants.mjs`。
4. 按 4 段式格式汇报，并在 Summary 中逐条标注“已修复 / 待讨论”。
