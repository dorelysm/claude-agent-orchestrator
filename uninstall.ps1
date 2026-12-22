# Removes what install.ps1 added. Files you have edited are kept.
param([string]$Target = (Join-Path $HOME ".claude"))
$ErrorActionPreference = "Stop"
$utf8 = New-Object System.Text.UTF8Encoding($false)
$begin = "<!-- agent-orchestrator:begin -->"
$end = "<!-- agent-orchestrator:end -->"

$files = @(Get-ChildItem (Join-Path $PSScriptRoot "agents") -Filter *.md | ForEach-Object { "agents/" + $_.Name })
$files += "commands/agentes.md", "board-template.md"

foreach ($rel in $files) {
    $dst = Join-Path $Target $rel
    if (-not (Test-Path $dst)) { continue }
    if ((Get-FileHash $dst).Hash -eq (Get-FileHash (Join-Path $PSScriptRoot $rel)).Hash) {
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
