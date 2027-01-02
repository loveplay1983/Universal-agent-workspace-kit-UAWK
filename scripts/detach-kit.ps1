param([Parameter(Mandatory=$true)][string]$Target)
$ErrorActionPreference = "Stop"
$TargetPath = (Resolve-Path $Target).Path

$Managed = @(
  ".agents\agents",
  ".agents\rules",
  ".agents\skills\sandbox-security-audit",
  ".agents\skills\skill-trigger-eval",
  ".agents\skills\skill-evolution-loop",
  "playbooks",
  "prompts\kickoff",
  "AGENTS.kit.md"
)
foreach ($item in $Managed) {
  $full = Join-Path $TargetPath $item
  if (Test-Path $full) {
    Remove-Item $full -Recurse -Force
    Write-Host "[REMOVED] $item"
  }
}

$excludeFile = Join-Path $TargetPath ".git\info\exclude"
if (Test-Path $excludeFile) {
  $raw = Get-Content $excludeFile -Raw
  $cleaned = [regex]::Replace($raw, "(?s)\r?\n?# >>> universal-agent-workspace-kit v2 >>>.*?# <<< universal-agent-workspace-kit v2 <<<\r?\n?", "`n")
  Set-Content -Path $excludeFile -Value $cleaned.TrimEnd() -Encoding UTF8
  Write-Host "[GIT] Cleaned kit block from .git/info/exclude"
}
Write-Host "[DONE] Kit v2 detached cleanly (business code, AGENTS.md & external skills untouched)."
