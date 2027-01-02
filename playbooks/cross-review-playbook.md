# Cross-Review Playbook (Builder != Reviewer)

1. Builder（Antigravity 或 `codex -p deepseek`）完成开发、跑完本地测试与安全扫描，输出 `HANDOFF_FOR_AUDIT.md`。
2. 切换独立 Reviewer（VS Code Codex 主账号），以**严格只读**模式运行 `prompts/kickoff/cross-review-codex.md`。
3. Reviewer 按严重级别输出 `file:line` 问题清单及 `Go / No-Go` 裁决。
4. 若为 `No-Go`，切回 Builder 执行 `prompts/kickoff/fix-review-findings.md` 逐项修复并补测试，直至复审 `Go`。
