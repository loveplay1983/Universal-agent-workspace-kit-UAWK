---
trigger: glob
globs: "**/{.env*,.pem,.key,.bak,.dmp,.sql,scripts/**,src/security/**,deploy/**}"
---
# 高危路径安全警示（Workspace Security Rule）

当前正在接触敏感或高危文件，必须严格执行以下红线：
1. 禁止写入真实 API Key、数据库密码、私钥或任何真实用户/患者数据。
2. 任何自动化脚本不得使用 `shell=True` / `shell: true` 执行拼接命令。
3. 生产打包或部署脚本必须显式排除 `.env`、`*.db`、`.venv/`、`.agents/`、`prompts/`、`playbooks/`。
4. 修改完成后必须运行 `node .agents/skills/sandbox-security-audit/scripts/check-security-invariants.mjs`。
