param(
  [Parameter(Mandatory = $true)]
  [string]$Target
)

$ErrorActionPreference = "Stop"
$ResolvedTarget = (Resolve-Path $Target).Path
$ExcludeBegin = "# >>> universal-agent-workspace-kit (managed) >>>"
$ExcludeEnd = "# <<< universal-agent-workspace-kit (managed) <<<"
$KitMarker = "Project Profile (edit only these lines when attaching to a new project)"

function Write-Utf8NoBom([string]$Path, [string[]]$Lines) {
  $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
  [System.IO.File]::WriteAllLines($Path, $Lines, $utf8NoBom)
}

# Remove .claude\skills junction safely BEFORE deleting .agents
$claudeDir = Join-Path $ResolvedTarget ".claude"
$claudeSkills = Join-Path $claudeDir "skills"
if (Test-Path $claudeSkills) {
  $item = Get-Item -LiteralPath $claudeSkills -Force
  if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
    [System.IO.Directory]::Delete($claudeSkills)
    Write-Host "[OK] Removed .claude\skills junction."
    if ((Test-Path $claudeDir) -and ((Get-ChildItem -LiteralPath $claudeDir -Force | Measure-Object).Count -eq 0)) {
      Remove-Item -LiteralPath $claudeDir -Force
    }
  }
}

foreach ($item in @(".agents", "playbooks", "prompts", "AGENTS.kit.md")) {
  $p = Join-Path $ResolvedTarget $item
  if (Test-Path $p) { Remove-Item -LiteralPath $p -Recurse -Force }
}

$AgentsPath = Join-Path $ResolvedTarget "AGENTS.md"
if (Test-Path $AgentsPath) {
  $raw = Get-Content -Raw -Path $AgentsPath
  if ($raw -and $raw.Contains($KitMarker)) {
    Remove-Item -LiteralPath $AgentsPath -Force
    Write-Host "[OK] Removed kit-generated AGENTS.md."
  } else {
    Write-Host "[KEEP] AGENTS.md preserved (custom non-kit content detected)."
  }
}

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

if (-not $ExcludeFile -and (Test-Path (Join-Path $ResolvedTarget ".git\info\exclude"))) {
  $ExcludeFile = Join-Path $ResolvedTarget ".git\info\exclude"
}

if ($ExcludeFile -and (Test-Path $ExcludeFile)) {
  $lines = [System.IO.File]::ReadAllLines($ExcludeFile)
  $filtered = New-Object System.Collections.Generic.List[string]
  $skip = $false
  foreach ($line in $lines) {
    if ($line -eq $ExcludeBegin) { $skip = $true; continue }
    if ($line -eq $ExcludeEnd) { $skip = $false; continue }
    if (-not $skip) { $filtered.Add($line) }
  }
  Write-Utf8NoBom $ExcludeFile $filtered.ToArray()
  Write-Host "[OK] Removed managed block from $ExcludeFile."
}

Write-Host "[DONE] Kit detached cleanly from $ResolvedTarget."
