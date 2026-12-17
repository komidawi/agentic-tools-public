# Install this repo's rules into ~/.claude/rules (PowerShell version of install.sh).
# Usage: ./install.ps1 [-Pull] [-Adopt]
#   -Pull   update this checkout first (git pull --ff-only)
#   -Adopt  take over rule files that already exist but were not installed by this script
# Installed files are listed in ~/.claude/rules/.agentic-tools-public.manifest.
# Only files in that list are ever replaced or deleted; any other rule is left alone.
# Runs on Windows PowerShell 5.1 and PowerShell 7.
#Requires -Version 5.1
[CmdletBinding()]
param([switch]$Pull, [switch]$Adopt)

# Stop on any error; fail on unset variables and other strict-mode mistakes.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

# This checkout, the target rules folder (CLAUDE_CONFIG_DIR overrides ~/.claude) and the manifest.
$repo = $PSScriptRoot
$base = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $HOME '.claude' }
$dest = Join-Path $base 'rules'
$manifest = Join-Path $dest '.agentic-tools-public.manifest'

# Optionally update the checkout; a failed pull is reported and the current checkout installed.
if ($Pull) {
    & git -C $repo pull --ff-only --quiet
    if ($LASTEXITCODE -ne 0) { Write-Warning 'agentic-tools-public: pull failed, installing current checkout' }
}

# Make sure the target folder exists.
New-Item -ItemType Directory -Force -Path $dest | Out-Null

# Delete every file installed last time; the copy below puts back the ones still in the repo.
# Ignore any line that is not a plain file name, so a bad line cannot delete outside $dest.
if (Test-Path -LiteralPath $manifest) {
    Get-Content -LiteralPath $manifest | Where-Object { $_ } | ForEach-Object {
        if ($_ -match '[\\/]' -or $_ -eq '.' -or $_ -eq '..') {
            Write-Warning "agentic-tools-public: ignored manifest line '$_' (not a plain file name)"
            return
        }
        Remove-Item -LiteralPath (Join-Path $dest $_) -Force -ErrorAction SilentlyContinue
    }
}

# Copy each rule; skip a file we do not own unless -Adopt was given.
# rules/README.md documents the rules for readers; it is not a rule.
$installed = @()
Get-ChildItem -LiteralPath (Join-Path $repo 'rules') -Filter '*.md' -File |
    Where-Object { $_.Name -ne 'README.md' } | ForEach-Object {
    $target = Join-Path $dest $_.Name
    if ((Test-Path -LiteralPath $target) -and -not $Adopt) {
        Write-Warning "agentic-tools-public: skipped $($_.Name) (exists and is not managed; use -Adopt)"
        return
    }
    Copy-Item -LiteralPath $_.FullName -Destination $target
    $installed += $_.Name
}

# Write the new manifest as UTF-8 without BOM and with LF endings, so install.sh reads the same
# names (Set-Content on 5.1 writes CRLF), then swap it in with one rename.
$text = -join ($installed | ForEach-Object { "$_`n" })
$tmp = "$manifest.tmp"
[System.IO.File]::WriteAllText($tmp, $text, (New-Object System.Text.UTF8Encoding $false))
Move-Item -LiteralPath $tmp -Destination $manifest -Force
