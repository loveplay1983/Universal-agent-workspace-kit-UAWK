<#
.SYNOPSIS
  Universal Agent Workspace Kit v2 零污染挂载与安全增量升级脚本（Windows PowerShell）
.DESCRIPTION
  修复了 v1 -Update 清空整个 .agents/ 目录的陷阱：
  v2 仅同步 Kit 托管的子目录与文件，完整保留用户自建或外部安装的官方 Skill（如 darwin-skill、mattpocock/skills）、
  evals/results.tsv 进化台账，以及目标项目已有的 AGENTS.md 和项目专属 prompts/。
#>
param(
  [Parameter(Mandatory=$true)][string]$Target,
  [switch]$Update,
  [switch]$LinkClaudeSkills
)

$ErrorActionPreference = "Stop"
$KitRoot = Split-Path -Parent $PSScriptRoot
$TargetPath = (Resolve-Path $Target).Path

function Copy-ManagedDir([string]$RelPath) {
  $src = Join-Path $KitRoot $RelPath
  $dst = Join-Path $TargetPath $RelPath
  if (-not (Test-Path $src)) { return }
  New-Item -ItemType Directory -Force -Path $dst | Out-Null
  Copy-Item -Path (Join-Path $src "*") -Destination $dst -Recurse -Force
  Write-Host "[SYNC] $RelPath"
}

# 1. 仅增量同步 Kit 托管路径（绝不清空整个 .agents/ 或目标项目专属 prompts/）
$ManagedDirs = @(
  ".agents\agents",
  ".agents\rules",
  ".agents\skills\sandbox-security-audit",
  ".agents\skills\skill-trigger-eval",
  ".agents\skills\skill-evolution-loop",
  "playbooks",
  "prompts\kickoff"
)
foreach ($d in $ManagedDirs) {
  Copy-ManagedDir $d
}

# 2. 保护已有 AGENTS.md
$agentsDst = Join-Path $TargetPath "AGENTS.md"
$agentsTpl = Join-Path $KitRoot "AGENTS.md.template"
if (Test-Path $agentsDst) {
  Copy-Item $agentsTpl (Join-Path $TargetPath "AGENTS.kit.md") -Force
  Write-Host "[KEEP] Existing AGENTS.md preserved; latest template saved as AGENTS.kit.md"
} else {
  Copy-Item $agentsTpl $agentsDst -Force
  Write-Host "[INIT] Created AGENTS.md from template"
}

# 3. 幂等写入 .git/info/exclude（零污染目标仓库 .gitignore）
$excludeFile = Join-Path $TargetPath ".git\info\exclude"
if (Test-Path (Join-Path $TargetPath ".git")) {
  New-Item -ItemType Directory -Force -Path (Split-Path $excludeFile) | Out-Null
  $markerStart = "# >>> universal-agent-workspace-kit v2 >>>"
  $markerEnd   = "# <<< universal-agent-workspace-kit v2 <<<"
  $block = @(
    $markerStart,
    ".agents/",
    "playbooks/",
    "prompts/kickoff/",
    "AGENTS.md",
    "AGENTS.kit.md",
    "HANDOFF.md",
    "HANDOFF_FOR_AUDIT.md",
    $markerEnd
  ) -join "`n"

  $existing = if (Test-Path $excludeFile) { Get-Content $excludeFile -Raw } else { "" }
  if ($existing -notmatch [regex]::Escape($markerStart)) {
    Add-Content -Path $excludeFile -Value ("`n" + $block + "`n") -Encoding UTF8
    Write-Host "[GIT] Added kit rules to .git/info/exclude"
  } else {
    Write-Host "[GIT] .git/info/exclude already contains kit block"
  }
} else {
  Write-Warning "Target is not a git repo yet; skipped .git/info/exclude (re-run with -Update after git init)."
}

# 4. 可选建立 .claude/skills 联接
if ($LinkClaudeSkills) {
  $claudeDir = Join-Path $TargetPath ".claude"
  $claudeSkills = Join-Path $claudeDir "skills"
  New-Item -ItemType Directory -Force -Path $claudeDir | Out-Null
  if (-not (Test-Path $claudeSkills)) {
    New-Item -ItemType Junction -Path $claudeSkills -Target (Join-Path $TargetPath ".agents\skills") | Out-Null
    Write-Host "[LINK] Created .claude\skills junction -> .agents\skills"
  }
}

Write-Host "[DONE] Kit v2 attached safely to $TargetPath (external skills & results.tsv preserved)."
