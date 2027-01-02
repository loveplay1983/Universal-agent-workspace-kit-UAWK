# Universal Agent Workspace Kit v2（自进化融合升级版）

基于 `universal-agent-workspace-kit` v1 深度审计升级，融合以下官方标准与工程实践：
- **格式标准**：[Agent Skills Specification (agentskills.io)](https://agentskills.io/specification)
- **工程哲学**：[Lauren Tan pstack (cursor/plugins/pstack)](https://github.com/cursor/plugins/tree/main/pstack)
- **官方自进化上游**：[alchaincyf/darwin-skill](https://github.com/alchaincyf/darwin-skill)（v3.1.0，MIT）
- **官方工作流精选上游**：[mattpocock/skills](https://github.com/mattpocock/skills)（MIT，仅白名单精选 7 个高频技能，避开 39 vs 27 盲装陷阱）

## 较 v1 的 5 项核心升级与 Bug 修复
1. **修复 `attach-kit.ps1` / `.sh` 擦除陷阱**：不再清空目标项目整个 `.agents/` 目录，改为托管路径增量同步，完整保护外部官方 Skill、`results.tsv` 历史台账、既有 `AGENTS.md` 与项目专属 `prompts/`。
2. **修复 `validate-skills.mjs` 硬拦截冲突**：放行 `disable-model-invocation`（兼容 `mattpocock/skills`）与多行 `metadata:`（兼容 `darwin-skill 3.1`），并检查 Codex `agents/openai.yaml` 配套声明。
3. **内置零依赖自进化棘轮（`.agents/skills/skill-evolution-loop/`）**：纯 Python 3 标准库实现 `eval-ratchet.py`（`check` E0 体检、`init-eval`、`snapshot`/`restore`、`tally` 防噪平局归短版裁决 + `results.tsv` 记录）。
4. **新增官方双仓一键白名单订阅脚本**：`scripts/install-official-upstreams.ps1` / `.sh`，告别个人 Fork 滞后维护。
5. **剔除原版归档误打包的 `.git/` 冗余**：压缩包轻量化且零残留历史。

## 快速上手（Windows PowerShell）
```powershell
# 1. 首次挂载或增量升级到任意项目（零污染业务 Git）
powershell -ExecutionPolicy Bypass -File .\scripts\attach-kit.ps1 -Target "E:\tmp\test\rehab-app" -Update

# 2. 校验 Skill 规范与安全不变量
node .\scripts\..\.agents\skills\skill-trigger-eval\scripts\validate-skills.mjs "E:\tmp\test\rehab-app"
node .\scripts\..\.agents\skills\sandbox-security-audit\scripts\check-security-invariants.mjs "E:\tmp\test\rehab-app"

# 3. 按需全局安装官方双仓精选技能（先加 -DryRun 预览）
powershell -ExecutionPolicy Bypass -File .\scripts\install-official-upstreams.ps1 -DryRun
```
