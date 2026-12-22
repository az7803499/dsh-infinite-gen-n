#Requires -Version 5.1
[CmdletBinding()]
param(
    [string]$Repo = 'az7803499/dsh-infinite-gen-n',
    [string]$Ref = 'main',
    [string]$TargetDir = $(if ($env:HERMES_HOME) { $env:HERMES_HOME } else { Join-Path $env:LOCALAPPDATA 'hermes' })
)

$ErrorActionPreference = 'Stop'
$tmp = Join-Path $env:TEMP ("hermes-genn-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tmp -Force | Out-Null
try {
    $zip = Join-Path $tmp 'repo.zip'
    $url = "https://codeload.github.com/$Repo/zip/refs/heads/$Ref"
    Write-Output "download: $url"
    Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
    $extract = Join-Path $tmp 'x'
    Expand-Archive -LiteralPath $zip -DestinationPath $extract -Force

    $install = Get-ChildItem -LiteralPath $extract -Recurse -Filter 'install.ps1' |
        Where-Object { $_.Directory.Name -eq 'hermes' } |
        Select-Object -First 1
    if (-not $install) { throw "hermes/install.ps1 not found in downloaded archive" }

    & powershell -NoProfile -ExecutionPolicy Bypass -File $install.FullName -TargetDir $TargetDir
    if ($LASTEXITCODE -ne 0) { throw "install.ps1 failed with exit code $LASTEXITCODE" }

    $verify = Join-Path $install.DirectoryName 'verify.ps1'
    if (Test-Path -LiteralPath $verify) {
        & powershell -NoProfile -ExecutionPolicy Bypass -File $verify -File (Join-Path $TargetDir 'SOUL.md') -SkillsDir (Join-Path $TargetDir 'skills')
        if ($LASTEXITCODE -ne 0) { throw "verify.ps1 failed with exit code $LASTEXITCODE" }
    }
    Write-Output "hermes installed to: $TargetDir"
}
finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
