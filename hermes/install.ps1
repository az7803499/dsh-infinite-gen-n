#Requires -Version 5.1
[CmdletBinding()]
param(
    [string]$TargetDir = $(if ($env:HERMES_HOME) { $env:HERMES_HOME } else { Join-Path $env:LOCALAPPDATA 'hermes' }),
    [switch]$Force
)

$ErrorActionPreference = 'Stop'
$source = Join-Path $PSScriptRoot 'SOUL.md'
$skillsSource = Join-Path $PSScriptRoot 'skills'
if (-not (Test-Path -LiteralPath $source)) {
    throw "SOUL.md not found next to install.ps1: $source"
}
if (-not (Test-Path -LiteralPath $skillsSource)) {
    throw "skills directory not found next to install.ps1: $skillsSource"
}

$target = Join-Path $TargetDir 'SOUL.md'
$skillsTarget = Join-Path $TargetDir 'skills'
if (-not (Test-Path -LiteralPath $TargetDir)) {
    New-Item -ItemType Directory -Path $TargetDir -Force | Out-Null
}
if (-not (Test-Path -LiteralPath $skillsTarget)) {
    New-Item -ItemType Directory -Path $skillsTarget -Force | Out-Null
}

$stamp = (Get-Date).ToUniversalTime().ToString('yyyyMMddTHHmmssZ')

if (Test-Path -LiteralPath $target) {
    $backup = "$target.bak.$stamp"
    Copy-Item -LiteralPath $target -Destination $backup -Force
    Write-Output "backup: $backup"
}

Copy-Item -LiteralPath $source -Destination $target -Force
$srcHash = (Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash.ToLower()
$dstHash = (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash.ToLower()
Write-Output "source : $srcHash"
Write-Output "target : $dstHash"
Write-Output "installed: $target"
if ($srcHash -ne $dstHash) {
    throw "hash mismatch after copy"
}

$skillDirs = Get-ChildItem -LiteralPath $skillsSource -Directory | Sort-Object Name
foreach ($dir in $skillDirs) {
    $dest = Join-Path $skillsTarget $dir.Name
    if (Test-Path -LiteralPath $dest) {
        $skillBackup = "$dest.bak.$stamp"
        Copy-Item -LiteralPath $dest -Destination $skillBackup -Recurse -Force
        Write-Output "backup: $skillBackup"
        Remove-Item -LiteralPath $dest -Recurse -Force
    }
    Copy-Item -LiteralPath $dir.FullName -Destination $dest -Recurse -Force
    $skillFile = Join-Path $dest 'SKILL.md'
    if (-not (Test-Path -LiteralPath $skillFile)) {
        throw "SKILL.md missing after copy: $skillFile"
    }
    Write-Output "skill: $($dir.Name) -> $dest"
}

Write-Output "skills installed: $($skillDirs.Count)"
Write-Output "verify: powershell -NoProfile -ExecutionPolicy Bypass -File `"$PSScriptRoot\verify.ps1`" -File `"$target`" -SkillsDir `"$skillsTarget`""
