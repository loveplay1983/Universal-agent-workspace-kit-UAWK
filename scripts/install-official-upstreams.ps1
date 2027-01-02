<#
.SYNOPSIS
  锁定官方上游精确安装 alchaincyf/darwin-skill 与精选 mattpocock/skills（避开 39 vs 27 全量盲装陷阱）
#>
param([switch]$DryRun)
$ErrorActionPreference = "Stop"

$Commands = @(
  "npx skills add alchaincyf/darwin-skill -g",
  "npx skills add mattpocock/skills -g --skill grill-me --skill grill-with-docs --skill domain-modeling --skill improve-codebase-architecture --skill tdd --skill code-review --skill retro"
)

foreach ($cmd in $Commands) {
  Write-Host "[UPSTREAM] $cmd"
  if (-not $DryRun) {
    Invoke-Expression $cmd
  }
}
