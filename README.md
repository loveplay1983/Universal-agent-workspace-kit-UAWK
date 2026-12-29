# universal-agent-workspace-kit

这是我为了学习“土豆姐”和一些其他的Skills专家， 以及AI-Agent时做的通用型跨项目、跨 AI 平台Agent-based项目骨架。通过.git/info/exclude` 挂载到任意 Git 项目，无需改动业务仓库的 `.gitignore` 或提交历史，即可同时在 **OpenAI Codex**、**Google Antigravity**、**Claude Code**、**Cursor** 等工具中获得一致的工程纪律、角色分工、确定性安全门禁与多模型交叉审查流程。

## 架构总览

```
flowchart LR
    Kit["母版仓库<br/>universal-agent-workspace-kit"] -->|"attach-kit (.ps1 / .sh)"| Repo["任意业务 Git 项目<br/>(.git/info/exclude 零污染)"]
    Repo --> A["AGENTS.md<br/>顶部 6 行 Project Profile + 红线"]
    Repo --> B[".agents/agents/<br/>implementer / security-auditor / test-verifier"]
    Repo --> C[".agents/skills/<br/>安全扫描 + Skill 规范校验"]
    Repo --> D[".agents/rules/<br/>高危路径按需警示 (Antigravity)"]
    Repo --> E["playbooks/ & prompts/kickoff/<br/>SOP + 6 个开局模板"]
```

## 快速上手（3 步开干）

### 1. 一行命令挂载到目标项目

将本仓库解压/克隆到固定位置（**不要放在业务项目内部**），然后执行：

**Windows (PowerShell)**

```
# 首次挂载
powershell -ExecutionPolicy Bypass -File .\scripts\attach-kit.ps1 -Target "E:\path\to\your-project"

# 母版升级后同步（保留目标项目已定制的 AGENTS.md）
powershell -ExecutionPolicy Bypass -File .\scripts\attach-kit.ps1 -Target "E:\path\to\your-project" -Update

# 一键卸载（保留所有业务代码）
powershell -ExecutionPolicy Bypass -File .\scripts\detach-kit.ps1 -Target "E:\path\to\your-project"
```

**macOS / Linux (Bash)**

```
chmod +x scripts/*.sh

# 首次挂载
./scripts/attach-kit.sh --target "/path/to/your-project"

# 母版升级后同步
./scripts/attach-kit.sh --target "/path/to/your-project" --update

# 一键卸载
./scripts/detach-kit.sh --target "/path/to/your-project"
```

> 若同时使用 Claude Code，可在挂载命令后追加 `-LinkClaudeSkills`（Windows）或 `--link-claude-skills`（macOS/Linux），自动建立 `.claude/skills -> .agents/skills` 软链接。
>
> 
>
> 若目标项目已存在自定义 `AGENTS.md`，脚本**绝不会覆盖**它，而是将母版另存为 `AGENTS.kit.md` 供手动合并。

### 2. 只改根目录 `AGENTS.md` 顶部的 6 行

新项目开干时，**只需要修改 `AGENTS.md` 顶部 `Project Profile` 这 6 行**，其余目录可直接复用：

| 字段                   | 作用                                 | 填写示例                                              |
| ---------------------- | ------------------------------------ | ----------------------------------------------------- |
| `Goal`                 | 一句话定死项目边界，防 AI 乱加功能   | 本地 Python 小工具，扫描 SQL 脚本风险                 |
| `Tech Stack`           | 锁死语言、框架与环境                 | Python 3.12 + Flask + SQLite                          |
| `Primary Test Command` | 所有验收、审查与连败计数都认这条命令 | `pytest -q`（Conda 环境建议写完整 `python.exe` 路径） |
| `Build / Lint Command` | 打包/风格检查命令，没有就填 `N/A`    | `ruff check .` 或 `N/A`                               |
| `Dev Branch`           | AI 干活分支，禁止直改 `main`         | `feat/my-task`                                        |
| `Protected Paths`      | 绝对禁碰的目录或文件                 | `.env*, *.db, data/raw/, venv/`                       |

### 3. 运行确定性自检

```
node .agents/skills/skill-trigger-eval/scripts/validate-skills.mjs
node .agents/skills/sandbox-security-audit/scripts/check-security-invariants.mjs
```

## 6 个开局场景（`prompts/kickoff/`）

日常协作只需**新开对话 + 点名对应模板 + 补充一句话目标**：

| 场景         | 模板文件                                 | 适用时机                                                     |
| ------------ | ---------------------------------------- | ------------------------------------------------------------ |
| 只读摸底     | `prompts/kickoff/audit.md`               | 刚接入已有项目，梳理架构、风险与最小改动清单                 |
| 阶段开发     | `prompts/kickoff/dev-deepseek.md`        | 推进一个小功能/阶段（施工员模式，零新依赖、必跑测试）        |
| 精准修 Bug   | `prompts/kickoff/bugfix.md`              | 先写复现失败测试（Red），再做最小修复（Green）               |
| 断点续跑     | `prompts/kickoff/resume-handoff.md`      | 触发 3 次连败熔断后，根据 `HANDOFF.md` 拍板续跑              |
| 独立交叉审查 | `prompts/kickoff/cross-review-codex.md`  | 换另一家模型严格只读审 `git diff`，输出 `PASS / CHANGES REQUESTED` |
| 修复审查意见 | `prompts/kickoff/fix-review-findings.md` | 按审查清单逐条闭环修复并补齐回归测试                         |

## 平台兼容性

- **OpenAI Codex**（CLI / VS Code 扩展）：原生读取 `AGENTS.md`、`.agents/skills/` 与 `.agents/agents/`；核心安全红线已镜像写进 `AGENTS.md`（补齐 Codex 不按 `globs` 触发 `.agents/rules/` 的差异）。
- **Google Antigravity**（VS Code 扩展 / IDE）：全栈原生支持 `AGENTS.md`、`.agents/rules/`（`trigger: glob`）、`.agents/agents/` 与 `.agents/skills/`。
- **Claude Code / Cursor / GitHub Copilot**：原生读取 `AGENTS.md`、`playbooks/` 与 `prompts/kickoff/`，Skills 可通过软链接共享。

> **规则文件提示**：`.agents/rules/workspace-security.md` 的 `globs` 在 Antigravity 中需保持为**单行逗号分隔字符串**（如 `globs: ".env*, **/*.pem, **/*.key, **/*.bak, **/*.dmp, **/*.sql, scripts/*, src/security/*"`），不要写成多行 YAML 列表。

## 开源协议

本项目采用 [MIT License](https://www.google.com/search?q=.%2FLICENSE)。