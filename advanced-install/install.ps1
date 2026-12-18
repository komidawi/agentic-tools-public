<#
.SYNOPSIS
Installs this repo's rules into ~/.claude/rules (PowerShell version of install.sh).

.DESCRIPTION
Copies this repo's rules to ~/.claude/rules, or $env:CLAUDE_CONFIG_DIR/rules when that is set.
Installed files are listed in .agentic-tools-public.manifest in that folder. Only files in
that list are ever replaced or deleted; any other rule is left alone. A rule removed from
this repo is removed from the rules folder on the next run.

.PARAMETER Pull
Update this checkout first (git pull --ff-only).

.PARAMETER Adopt
Take over rule files that already exist but were not installed by this script.

.EXAMPLE
./install.ps1 -WhatIf
Lists what would be removed, copied and written, and changes nothing.

.EXAMPLE
./install.ps1 -Pull
Updates the checkout, then installs the rules.

.NOTES
Runs on Windows PowerShell 5.1 and PowerShell 7.
#>
#Requires -Version 5.1
[CmdletBinding(SupportsShouldProcess)]
param([switch]$Pull, [switch]$Adopt)

# Stop on any error; fail on unset variables and other strict-mode mistakes.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

# This checkout (the parent of the advanced-install folder holding this script), the target
# rules folder (CLAUDE_CONFIG_DIR overrides ~/.claude) and the manifest.
$repo = Split-Path -Parent $PSScriptRoot
$base = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $HOME '.claude' }
$dest = Join-Path $base 'rules'
$manifest = Join-Path $dest '.agentic-tools-public.manifest'
$rules = Join-Path $repo 'rules'

# Without the repo's rules folder (script copied or moved elsewhere), the run below would delete
# every managed rule and install nothing: stop instead.
if (-not (Test-Path -LiteralPath $rules -PathType Container)) {
    throw "agentic-tools-public: no rules folder at $rules; run this script from advanced-install in a clone"
}

# Optionally update the checkout; a failed pull is reported and the current checkout installed.
# -WhatIf does not reach native commands, so the pull asks ShouldProcess itself.
# A missing git is reported like a failed pull, as install.sh does, instead of stopping the install.
if ($Pull -and $PSCmdlet.ShouldProcess($repo, 'git pull --ff-only')) {
    if (-not (Get-Command -Name git -CommandType Application -ErrorAction SilentlyContinue)) {
        Write-Warning 'agentic-tools-public: git not found, installing current checkout'
    } else {
        & git -C $repo pull --ff-only --quiet
        if ($LASTEXITCODE -ne 0) { Write-Warning 'agentic-tools-public: pull failed, installing current checkout' }
    }
}

# Collect the files installed last time. Ignore any line that is not a plain file name,
# so a bad line cannot delete outside $dest.
$managed = @{}
if (Test-Path -LiteralPath $manifest) {
    Get-Content -LiteralPath $manifest | Where-Object { $_ } | ForEach-Object {
        if ($_ -match '[\\/]' -or $_ -eq '.' -or $_ -eq '..') {
            Write-Warning "agentic-tools-public: ignored manifest line '$_' (not a plain file name)"
            return
        }
        $managed[$_] = $true
    }
}

# Make sure the target folder exists.
New-Item -ItemType Directory -Force -Path $dest | Out-Null

# Delete every file installed last time; the copy below puts back the ones still in the repo.
foreach ($name in $managed.Keys) {
    Remove-Item -LiteralPath (Join-Path $dest $name) -Force -ErrorAction SilentlyContinue
}

# Copy each rule; skip a file we do not own unless -Adopt was given.
# rules/README.md documents the rules for readers; it is not a rule.
$installed = @()
Get-ChildItem -LiteralPath $rules -Filter '*.md' -File |
    Where-Object { $_.Name -ne 'README.md' } | ForEach-Object {
    $target = Join-Path $dest $_.Name
    if ((Test-Path -LiteralPath $target) -and -not $managed.ContainsKey($_.Name) -and -not $Adopt) {
        Write-Warning "agentic-tools-public: skipped $($_.Name) (exists and is not managed; use -Adopt)"
        return
    }
    Copy-Item -LiteralPath $_.FullName -Destination $target
    $installed += $_.Name
}

# Write the new manifest as UTF-8 without BOM and with LF endings, so install.sh reads the same
# names (Set-Content on 5.1 writes CRLF), then swap it in with one rename.
# -WhatIf does not reach .NET calls, so the write asks ShouldProcess itself.
if ($PSCmdlet.ShouldProcess($manifest, 'Write manifest')) {
    $text = -join ($installed | ForEach-Object { "$_`n" })
    $tmp = "$manifest.tmp"
    [System.IO.File]::WriteAllText($tmp, $text, (New-Object System.Text.UTF8Encoding $false))
    Move-Item -LiteralPath $tmp -Destination $manifest -Force
}
