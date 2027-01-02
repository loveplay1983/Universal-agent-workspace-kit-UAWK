# 通用自治推进指令模板（纯文本 7 段骨架）

使用前替换尖括号中的路径与测试命令即可直接发给 Antigravity 或 `codex -p deepseek`：

/goal 持续自主推进以下全部阶段，直到所有验收标准一次性达标后再停止并提示我进行 Codex 审计。执行过程中不要停下来向我确认常规实现细节，遇到测试或语法报错请自行定位修复并复测。

工作目录硬锁定（严禁越界）：
1. 本次任务唯一允许读写的工作目录为 <项目绝对路径>。
2. 下文所有相对路径均严格指该目录下的路径。
3. 严禁读取、修改或删除 Workspace 内的任何其他项目目录。

必读上下文：
1. 根目录 AGENTS.md
2. .agents/ 下所有适用规则与 Skills
3. 本次任务需求文档或 prompts/ 下的具体工单

硬性禁止清单：
1. 严禁修改 AGENTS.md、.agents/、playbooks/。
2. Python 项目一律显式使用本地 .venv（严禁使用 conda、mamba 或全局 pip、pytest）。
3. 严禁在前台长期挂起常驻服务阻塞终端。
4. 熔断规则：同一报错连续修复超过 3 次仍未通过，立即停止并输出 HANDOFF.md。

验收与交接：
- 运行项目测试命令、validate-skills.mjs 与 check-security-invariants.mjs，必须 100% 通过。
- 生成 HANDOFF_FOR_AUDIT.md，列出改动文件、真实测试输出与待确认项，并提示我切换 VS Code Codex 主账号执行只读审计。
