# Removes what install.ps1 added. Files you have edited are kept.
param([string]$Target = $(if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $HOME ".claude" }))
$ErrorActionPreference = "Stop"
$utf8 = New-Object System.Text.UTF8Encoding($false)
New-Item -ItemType Directory -Force $Target | Out-Null
$Target = (Resolve-Path $Target).Path
$configDir = $Target.Replace("\", "/")
# Text of a shipped file with the real config directory filled in.
function Get-Shipped($rel) { [IO.File]::ReadAllText((Join-Path $PSScriptRoot $rel)).Replace("{{CONFIG_DIR}}", $configDir) }
$begin = "<!-- agent-orchestrator:begin -->"
$end = "<!-- agent-orchestrator:end -->"

$files = @(Get-ChildItem (Join-Path $PSScriptRoot "agents") -Filter *.md | ForEach-Object { "agents/" + $_.Name })
$files += "commands/agentes.md", "board-template.md"

foreach ($rel in $files) {
    $dst = Join-Path $Target $rel
    if (-not (Test-Path $dst)) { continue }
    if ([IO.File]::ReadAllText($dst) -ceq (Get-Shipped $rel)) {
        Remove-Item $dst
        Write-Host "Removed $rel"
    } else { Write-Warning "Kept (modified): $rel" }
}

$claude = Join-Path $Target "CLAUDE.md"
if (Test-Path $claude) {
    $text = [IO.File]::ReadAllText($claude)
    $a = $text.IndexOf($begin)
    $b = $text.IndexOf($end)
    if ($a -ge 0 -and $b -gt $a) {
        Copy-Item $claude "$claude.bak" -Force
        $rest = ($text.Substring(0, $a) + $text.Substring($b + $end.Length)).Trim()
        if ($rest) { [IO.File]::WriteAllText($claude, "$rest`n", $utf8) } else { Remove-Item $claude }
        Write-Host "Removed the orchestrator block from CLAUDE.md"
    }
}
$mode = Join-Path $Target "orchestration-mode"
if (Test-Path $mode) { Remove-Item $mode }
