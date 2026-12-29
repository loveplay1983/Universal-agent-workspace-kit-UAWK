param(
  [Parameter(Mandatory = $true)]
  [string]$Target,
  [switch]$Update,
  [switch]$LinkClaudeSkills
)

$ErrorActionPreference = "Stop"
$KitRoot = Split-Path -Parent $PSScriptRoot
$ResolvedTarget = (Resolve-Path $Target).Path
$ExcludeBegin = "# >>> universal-agent-workspace-kit (managed) >>>"
$ExcludeEnd = "# <<< universal-agent-workspace-kit (managed) <<<"
$KitMarker = "Project Profile (edit only these lines when attaching to a new project)"

function Write-Utf8NoBom([string]$Path, [string[]]$Lines) {
  $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
  [System.IO.File]::WriteAllLines($Path, $Lines, $utf8NoBom)
}

function Remove-ReparsePointSafe([string]$Path) {
  if (Test-Path $Path) {
    $item = Get-Item -LiteralPath $Path -Force
    if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
      [System.IO.Directory]::Delete($Path)
    } else {
      Remove-Item -LiteralPath $Path -Recurse -Force
    }
  }
}

function Sync-Folder([string]$Name) {
  $dest = Join-Path $ResolvedTarget $Name
  if (Test-Path $dest) { Remove-Item -LiteralPath $dest -Recurse -Force }
  Copy-Item -Recurse -Force (Join-Path $KitRoot $Name) $dest
}

Write-Host "[1/4] Syncing .agents/, playbooks/, prompts/ into $ResolvedTarget"
Sync-Folder ".agents"
Sync-Folder "playbooks"
Sync-Folder "prompts"

Write-Host "[2/4] Handling AGENTS.md"
$AgentsDest = Join-Path $ResolvedTarget "AGENTS.md"
$InjectedAgentsFile = "AGENTS.md"
if (Test-Path $AgentsDest) {
  $raw = Get-Content -Raw -Path $AgentsDest
  if ($Update) {
    Write-Host "  [KEEP] Existing AGENTS.md preserved (-Update mode)."
  } elseif ($raw -and $raw.Contains($KitMarker)) {
    Write-Host "  [KEEP] Existing kit-managed AGENTS.md preserved."
  } else {
    Copy-Item -Force (Join-Path $KitRoot "AGENTS.md.template") (Join-Path $ResolvedTarget "AGENTS.kit.md")
    $InjectedAgentsFile = "AGENTS.kit.md"
    Write-Host "  [SAFE] Target already has its own AGENTS.md. Saved kit template as AGENTS.kit.md."
  }
} else {
  Copy-Item -Force (Join-Path $KitRoot "AGENTS.md.template") $AgentsDest
  Write-Host "  [OK] Created AGENTS.md from template. Edit the Project Profile lines at the top."
}

$claudeDir = Join-Path $ResolvedTarget ".claude"
$claudeSkills = Join-Path $claudeDir "skills"
$HasClaudeLink = $false
if ($LinkClaudeSkills) {
  New-Item -ItemType Directory -Force -Path $claudeDir | Out-Null
  Remove-ReparsePointSafe $claudeSkills
  New-Item -ItemType Junction -Path $claudeSkills -Target (Join-Path $ResolvedTarget ".agents\skills") | Out-Null
  $HasClaudeLink = $true
  Write-Host "  [OK] Created junction .claude\skills -> .agents\skills"
} elseif (Test-Path $claudeSkills) {
  $HasClaudeLink = $true
}

Write-Host "[3/4] Updating Git local exclude (supports standard repos & worktrees)"
$ExcludeFile = $null
try {
  $inside = & git -C $ResolvedTarget rev-parse --is-inside-work-tree 2>$null
  if ($LASTEXITCODE -eq 0 -and $inside -eq "true") {
    $relExclude = (& git -C $ResolvedTarget rev-parse --git-path info/exclude 2>$null).Trim()
    if ([System.IO.Path]::IsPathRooted($relExclude)) {
      $ExcludeFile = $relExclude
    } else {
      $ExcludeFile = Join-Path $ResolvedTarget $relExclude
    }
  }
} catch {}

if (-not $ExcludeFile -and (Test-Path (Join-Path $ResolvedTarget ".git") -PathType Container)) {
  $ExcludeFile = Join-Path $ResolvedTarget ".git\info\exclude"
}

if ($ExcludeFile) {
  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $ExcludeFile) | Out-Null
  if (-not (Test-Path $ExcludeFile)) { Write-Utf8NoBom $ExcludeFile @() }
  $lines = [System.IO.File]::ReadAllLines($ExcludeFile)
  $filtered = New-Object System.Collections.Generic.List[string]
  $skip = $false
  foreach ($line in $lines) {
    if ($line -eq $ExcludeBegin) { $skip = $true; continue }
    if ($line -eq $ExcludeEnd) { $skip = $false; continue }
    if (-not $skip) { $filtered.Add($line) }
  }
  $filtered.Add($ExcludeBegin)
  $filtered.Add("/.agents/")
  $filtered.Add("/playbooks/")
  $filtered.Add("/prompts/")
  $filtered.Add("/$InjectedAgentsFile")
  $filtered.Add("/HANDOFF.md")
  if ($HasClaudeLink) { $filtered.Add("/.claude/skills") }
  $filtered.Add($ExcludeEnd)
  Write-Utf8NoBom $ExcludeFile $filtered.ToArray()
  Write-Host "  [OK] Managed exclude block written to $ExcludeFile (.gitignore untouched)."
} else {
  Write-Host "  [WARN] Target is not a Git repo (no .git). Skipped .git/info/exclude."
  Write-Host "         After running 'git init', re-run attach-kit.ps1 -Target `"$ResolvedTarget`" -Update."
}

Write-Host "[4/4] Done! Run verification:"
Write-Host "  node .agents/skills/skill-trigger-eval/scripts/validate-skills.mjs"
Write-Host "  node .agents/skills/sandbox-security-audit/scripts/check-security-invariants.mjs"
