---
name: sandbox-security-audit
description: Deterministic multi-language security invariant scanner for secrets, sensitive files, and unsafe shell execution. Run before handoff, commit, or deployment.
---
# Sandbox Security Audit Skill

在开发收尾、跨模型审计前或修改部署/后端脚本后运行本技能：

```bash
node .agents/skills/sandbox-security-audit/scripts/check-security-invariants.mjs
```

- 扫描范围：JS / TS / Python / SQL / YAML / Shell / PowerShell / Markdown / JSON。
- 阻断条件（任一命中即 `exit 1`）：
  1. 工作区存在未忽略的敏感文件（`.env`、`.pem`、`.key`、`.p12`、`.dmp` 等）。
  2. 代码中出现疑似硬编码密钥（`sk-`、`AKIA`、`ghp_`、`BEGIN PRIVATE KEY`）。
  3. 出现高危命令拼接执行模式（`shell=True` / `shell: true`）。
