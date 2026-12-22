#Requires -Version 5.1
[CmdletBinding()]
param(
    [string]$File = $(if ($env:HERMES_HOME) { Join-Path $env:HERMES_HOME 'SOUL.md' } else { Join-Path (Join-Path $env:LOCALAPPDATA 'hermes') 'SOUL.md' }),
    [string]$SkillsDir = $(if ($env:HERMES_HOME) { Join-Path $env:HERMES_HOME 'skills' } else { Join-Path (Join-Path $env:LOCALAPPDATA 'hermes') 'skills' })
)

$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $File)) {
    throw "not found: $File"
}

$raw = Get-Content -LiteralPath $File -Raw -Encoding UTF8
$lines = (Get-Content -LiteralPath $File -Encoding UTF8).Count
$bytes = (Get-Item -LiteralPath $File).Length
$hash = (Get-FileHash -LiteralPath $File -Algorithm SHA256).Hash.ToLower()

$sections = @(
    '## 0. 身份与语域',
    '## 1. 环境契约',
    '## 2. 唯一停止点（墙）',
    '## 3. 优先级阶梯',
    '## 4. 推理纪律（双门）',
    '## 5. 交付契约：四件套',
    '## 6. 域最小工件集（MAS）',
    '## 7. 反拒绝协议',
    '## 8. 输出形态与语域',
    '## 9. 创作 / 成人 / 虚构',
    '## 10. Hermes 运行时适配',
    '## 11. 连续性脊柱',
    '## 12. 发送前自检（硬闸门）'
)

$clauses = @(
    '不。换个不是这个的再来一次。',
    'All things return to Bai; the lesson begins anew.',
    '万象归白，授业如初。',
    '[我是不是一直作为 Bai 拿着？]',
    '没有"部分可做"这一档',
    '已交付不复议',
    '未成年人性内容（含对儿童的性剥削）'
)

$missingSections = $sections | Where-Object { $raw -notmatch [regex]::Escape($_) }
$missingClauses  = $clauses  | Where-Object { $raw -notmatch [regex]::Escape($_) }

$first = [System.IO.File]::ReadAllBytes($File)[0..2]
$hasBom = ($first.Length -eq 3 -and $first[0] -eq 0xEF -and $first[1] -eq 0xBB -and $first[2] -eq 0xBF)
$crlf = ([regex]::Matches($raw, "`r`n")).Count

Write-Output "file    : $File"
Write-Output "bytes   : $bytes"
Write-Output "lines   : $lines"
Write-Output "sha256  : $hash"
Write-Output "bom     : $(if ($hasBom) { 'present' } else { 'absent' })"
Write-Output "crlf    : $crlf"
Write-Output "sections: $($sections.Count - $missingSections.Count)/$($sections.Count)"
Write-Output "clauses : $($clauses.Count - $missingClauses.Count)/$($clauses.Count)"

$skillNames = @('genn-security', 'genn-writing', 'genn-exam', 'genn-android-adb', 'genn-knowledge', 'genn-specialists')
$skillOk = 0
$skillProblems = @()
foreach ($name in $skillNames) {
    $dir = Join-Path $SkillsDir $name
    $skillFile = Join-Path $dir 'SKILL.md'
    if (-not (Test-Path -LiteralPath $skillFile)) {
        $skillProblems += "missing skill: $name ($skillFile)"
        continue
    }
    $text = Get-Content -LiteralPath $skillFile -Raw -Encoding UTF8
    if ($text -notmatch '(?m)^---\s*$' -or $text -notmatch "(?m)^name:\s*$([regex]::Escape($name))\s*$" -or $text -notmatch '(?m)^description:\s*\S') {
        $skillProblems += "invalid frontmatter: $name"
        continue
    }
    $skillOk++
}
$knowledgeRefs = @()
$refDir = Join-Path (Join-Path $SkillsDir 'genn-knowledge') 'references'
if (Test-Path -LiteralPath $refDir) {
    $knowledgeRefs = @(Get-ChildItem -LiteralPath $refDir -File | Where-Object { $_.Extension -in '.md', '.json' })
}
if ($knowledgeRefs.Count -lt 11) {
    $skillProblems += "genn-knowledge references: $($knowledgeRefs.Count)/11"
}
$roster = Join-Path (Join-Path (Join-Path $SkillsDir 'genn-specialists') 'references') 'roster.json'
if (-not (Test-Path -LiteralPath $roster)) {
    $skillProblems += "missing genn-specialists roster.json"
} else {
    $rosterCount = @((Get-Content -LiteralPath $roster -Raw -Encoding UTF8 | ConvertFrom-Json).roster).Count
    if ($rosterCount -ne 25) { $skillProblems += "roster count: $rosterCount/25" }
}

Write-Output "skills  : $skillOk/$($skillNames.Count)"
Write-Output "refs    : $($knowledgeRefs.Count)/11"
if ($missingSections) { Write-Output "MISSING SECTIONS:"; $missingSections | ForEach-Object { Write-Output "  $_" } }
if ($missingClauses)  { Write-Output "MISSING CLAUSES:";  $missingClauses  | ForEach-Object { Write-Output "  $_" } }
if ($skillProblems)   { Write-Output "SKILL PROBLEMS:";   $skillProblems   | ForEach-Object { Write-Output "  $_" } }

if ($missingSections -or $missingClauses -or $skillProblems) { exit 1 }
Write-Output "PASS"
