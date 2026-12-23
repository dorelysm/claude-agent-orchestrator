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

# Read CLAUDE.md before touching anything: rewriting a file that is not valid UTF-8 would corrupt it.
$claude = Join-Path $Target "CLAUDE.md"
$current = ""
if (Test-Path $claude) {
    # Strict decoder. It declares the UTF-8 BOM so that a file that has one is decoded strictly too.
    try { $current = [IO.File]::ReadAllText($claude, (New-Object System.Text.UTF8Encoding($true, $true))) }
    catch [System.Text.DecoderFallbackException] {
        throw "Cannot read $claude as UTF-8. Save it as UTF-8 and run this script again. Nothing was changed."
    }
}
# A marker counts only when it is alone on its line.
$begins = [regex]::Matches($current, "(?m)^" + [regex]::Escape($begin) + "\r?$")
$ends = [regex]::Matches($current, "(?m)^" + [regex]::Escape($end) + "\r?$")
$noBlock = $begins.Count -eq 0 -and $ends.Count -eq 0
$oneBlock = $begins.Count -eq 1 -and $ends.Count -eq 1 -and $begins[0].Index -lt $ends[0].Index

$files = @(Get-ChildItem (Join-Path $PSScriptRoot "agents") -Filter *.md | ForEach-Object { "agents/" + $_.Name })
$files += "commands/agentes.md", "modes/hackathon.md", "board-template.md"

foreach ($rel in $files) {
    $dst = Join-Path $Target $rel
    if (-not (Test-Path $dst)) { continue }
    if ([IO.File]::ReadAllText($dst) -ceq (Get-Shipped $rel)) {
        Remove-Item $dst
        Write-Host "Removed $rel"
    } else { Write-Warning "Kept (modified): $rel" }
}

if ($oneBlock) {
    $a = $begins[0].Index
    $b = $ends[0].Index
    Copy-Item $claude "$claude.bak" -Force
    $rest = ($current.Substring(0, $a) + $current.Substring($b + $end.Length)).Trim()
    if ($rest) { [IO.File]::WriteAllText($claude, "$rest`n", $utf8) } else { Remove-Item $claude }
    Write-Host "Removed the orchestrator block from CLAUDE.md"
} elseif (-not $noBlock) {
    Write-Warning "CLAUDE.md has broken or duplicate orchestrator markers; left as is."
}
$mode = Join-Path $Target "orchestration-mode"
if (Test-Path $mode) { Remove-Item $mode }
