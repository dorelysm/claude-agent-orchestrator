# Installs the orchestrator into ~/.claude. Never overwrites a different existing file unless -Force (which keeps a .bak).
param([string]$Target = (Join-Path $HOME ".claude"), [switch]$Force)
$ErrorActionPreference = "Stop"
$utf8 = New-Object System.Text.UTF8Encoding($false)
$begin = "<!-- agent-orchestrator:begin -->"
$end = "<!-- agent-orchestrator:end -->"

$files = @(Get-ChildItem (Join-Path $PSScriptRoot "agents") -Filter *.md | ForEach-Object { "agents/" + $_.Name })
$files += "commands/agentes.md", "board-template.md"

foreach ($rel in $files) {
    $src = Join-Path $PSScriptRoot $rel
    $dst = Join-Path $Target $rel
    New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null
    if ((Test-Path $dst) -and (Get-FileHash $dst).Hash -ne (Get-FileHash $src).Hash) {
        if (-not $Force) { Write-Warning "Skipped (already exists and differs): $rel"; continue }
        Copy-Item $dst "$dst.bak" -Force
    }
    Copy-Item $src $dst -Force
    Write-Host "Installed $rel"
}

$claude = Join-Path $Target "CLAUDE.md"
$current = ""
if (Test-Path $claude) { $current = [IO.File]::ReadAllText($claude) }
if ($current.Contains($begin)) {
    Write-Host "CLAUDE.md already has the orchestrator block; left as is."
} else {
    if ($current) { Copy-Item $claude "$claude.bak" -Force; $current = $current.TrimEnd() + "`n`n" }
    $rules = [IO.File]::ReadAllText((Join-Path $PSScriptRoot "orchestration-rules.md")).Trim()
    [IO.File]::WriteAllText($claude, "$current$begin`n$rules`n$end`n", $utf8)
    Write-Host "Added the orchestrator block to CLAUDE.md"
}

$mode = Join-Path $Target "orchestration-mode"
if (-not (Test-Path $mode)) { [IO.File]::WriteAllText($mode, "on`n", $utf8) }
Write-Host "Done. Start a new Claude Code session."
