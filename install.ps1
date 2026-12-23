# Installs the orchestrator into ~/.claude. Never overwrites a different existing file unless -Force (which keeps a .bak).
param([string]$Target = $(if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $HOME ".claude" }), [switch]$Force)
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
    $text = Get-Shipped $rel
    $dst = Join-Path $Target $rel
    New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null
    if ((Test-Path $dst) -and [IO.File]::ReadAllText($dst) -cne $text) {
        if (-not $Force) { Write-Warning "Skipped (already exists and differs): $rel"; continue }
        Copy-Item $dst "$dst.bak" -Force
    }
    [IO.File]::WriteAllText($dst, $text, $utf8)
    Write-Host "Installed $rel"
}

$rules = (Get-Shipped "orchestration-rules.md").Trim()
$block = "$begin`n$rules`n$end"
if ($oneBlock) {
    $a = $begins[0].Index
    $b = $ends[0].Index
    if ($current.Substring($a, $b + $end.Length - $a).Replace("`r`n", "`n") -ceq $block.Replace("`r`n", "`n")) {
        Write-Host "The orchestrator block in CLAUDE.md is up to date."
    } elseif ($Force) {
        Copy-Item $claude "$claude.bak" -Force
        [IO.File]::WriteAllText($claude, $current.Substring(0, $a) + $block + $current.Substring($b + $end.Length), $utf8)
        Write-Host "Updated the orchestrator block in CLAUDE.md"
    } else {
        Write-Warning "The orchestrator rules in CLAUDE.md are outdated or edited; run again with -Force to update them."
    }
} elseif ($noBlock) {
    if ($current) { Copy-Item $claude "$claude.bak" -Force; $current = $current.TrimEnd() + "`n`n" }
    [IO.File]::WriteAllText($claude, "$current$block`n", $utf8)
    Write-Host "Added the orchestrator block to CLAUDE.md"
} else {
    Write-Warning "CLAUDE.md has broken or duplicate orchestrator markers; left as is."
}

$mode = Join-Path $Target "orchestration-mode"
if (-not (Test-Path $mode)) { [IO.File]::WriteAllText($mode, "on`n", $utf8) }
Write-Host "Done. Start a new Claude Code session."
