# universal-agent-workspace-kit (Scheme A)

Reusable, zero-pollution AI Agent engineering kit for **Codex CLI / VS Code extension**, **Google Antigravity**, and any `AGENTS.md` + `agentskills.io`-compatible tool.

Instead of nesting your repository inside a `project/` wrapper, Scheme A attaches the kit directly to your project root and registers all injected files inside local **`.git/info/exclude`** (also compatible with `git worktree`) — leaving your business Git history and `.gitignore` completely untouched.

## Quick Start (3 Steps)

### 1. Attach to any project (first time)
Windows (PowerShell):
```powershell
.\scripts\attach-kit.ps1 -Target "E:\path\to\your-project"
```
macOS / Linux:
```bash
./scripts/attach-kit.sh --target "/path/to/your-project"
```
Optional flags:
- `-Update` / `--update`: refresh `.agents/`, `playbooks/`, `prompts/` from this master kit **without overwriting your edited `AGENTS.md`**.
- `-LinkClaudeSkills` / `--link-claude-skills`: also create/refresh a `.claude/skills` link pointing to `.agents/skills` for Claude Code / FCC interoperability.

### 2. Fill 6 lines in `AGENTS.md`
Open `<your-project>/AGENTS.md` and edit the `Project Profile` block (goal, tech stack, test command, build command, dev branch, protected paths).

### 3. Verify the kit
```bash
node .agents/skills/skill-trigger-eval/scripts/validate-skills.mjs
node .agents/skills/sandbox-security-audit/scripts/check-security-invariants.mjs
```

## Existing Repo With Its Own `AGENTS.md`?
The attach script **never overwrites** an existing non-kit `AGENTS.md`. It saves the template as `AGENTS.kit.md` and prints a reminder so you can decide whether to merge rules manually.

## Non-Git Folder (Not `git init` Yet)?
The attach script copies the kit files normally, skips writing `.git/info/exclude`, and prints a warning. After running `git init` later, re-run `attach-kit` with `-Update` / `--update` to add the local exclude block idempotently.

## Detach Cleanly
Windows: `.\scripts\detach-kit.ps1 -Target "E:\path\to\your-project"`
macOS / Linux: `./scripts/detach-kit.sh --target "/path/to/your-project"`

## Optional Legacy Skill
`optional-skills/tool-protocol-parser/` is NOT attached by default (modern Codex / Antigravity / FCC use native tool calling). Copy it into `.agents/skills/` only if working with a text-only model needing `SEARCH/REPLACE` patch parsing.
