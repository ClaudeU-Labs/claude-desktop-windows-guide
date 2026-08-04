[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$failures = [System.Collections.Generic.List[string]]::new()

function Add-Failure {
    param([Parameter(Mandatory)][string]$Message)
    $failures.Add($Message)
}

function Get-RelativePath {
    param([Parameter(Mandatory)][string]$Path)
    return $Path.Substring($repoRoot.Length).TrimStart([char[]]'\/')
}

$textFiles = Get-ChildItem -LiteralPath $repoRoot -Recurse -File |
    Where-Object { $_.Extension -in @('.md', '.yml', '.yaml') }

$metadataFiles = @(
    Get-Item -LiteralPath (Join-Path $repoRoot 'README.md')
    Get-Item -LiteralPath (Join-Path $repoRoot 'README.en.md')
    Get-Item -LiteralPath (Join-Path $repoRoot 'NOTICE.md')
    Get-Item -LiteralPath (Join-Path $repoRoot 'DISCLAIMER.md')
    Get-Item -LiteralPath (Join-Path $repoRoot 'SECURITY.md')
    Get-Item -LiteralPath (Join-Path $repoRoot 'CONTRIBUTING.md')
    Get-ChildItem -LiteralPath (Join-Path $repoRoot 'docs') -Filter '*.md' -File
)

foreach ($file in $metadataFiles) {
    $content = Get-Content -Raw -Encoding UTF8 -LiteralPath $file.FullName
    $relative = Get-RelativePath -Path $file.FullName
    if ($content -notmatch '(?ms)^# .+?\r?\n\r?\n> .+?\r?\n> Last verified:') {
        Add-Failure "$relative is missing an applicability statement."
    }
    $dateMatch = [regex]::Match($content, '(?m)^> Last verified: (\d{4}-\d{2}-\d{2})\s*$')
    if (-not $dateMatch.Success) {
        Add-Failure "$relative is missing an ISO Last verified date."
    }
    else {
        try {
            $verifiedDate = [datetime]::ParseExact(
                $dateMatch.Groups[1].Value,
                'yyyy-MM-dd',
                [Globalization.CultureInfo]::InvariantCulture
            )
            # Allow one calendar day for contributors west/east of the UTC date boundary.
            if ($verifiedDate.Date -gt [datetime]::UtcNow.Date.AddDays(1)) {
                Add-Failure "$relative has a future Last verified date."
            }
        }
        catch {
            Add-Failure "$relative has an invalid Last verified date."
        }
    }
}

$forbiddenPatterns = [ordered]@{
    'circumvention-marketing' = '\u514D\u7FFB\u5899|\u7A81\u7834\u5730\u533A\u9650\u5236|\u7ED5\u8FC7\u5730\u533A\u9650\u5236|\u7834\u89E3\s*Claude'
    'false-guarantee' = '\u6C38\u4E0D\u5C01\u53F7|\u96F6\u5C01\u53F7\u98CE\u9669|\u65E0\u9700\u4EFB\u4F55\u9650\u5236|100%\s*\u7A33\u5B9A'
    'false-affiliation' = '\u5B98\u65B9\u4E2D\u6587\u7248|Anthropic\s*\u5B98\u65B9\u5408\u4F5C|\u5F00\u6E90\u7248\s*ClaudeU|\u56FD\u5185\u76F4\u8FDE\s*Claude'
}

$secretPatterns = [ordered]@{
    'anthropic-key' = 'sk-ant-[A-Za-z0-9_-]{12,}'
    'github-token' = 'gh[pousr]_[A-Za-z0-9]{20,}'
    'aws-access-key' = 'AKIA[A-Z0-9]{16}'
    'private-key' = '-----BEGIN [A-Z ]*PRIVATE KEY-----'
    'bearer-token' = '(?i)Authorization\s*:\s*Bearer\s+[A-Za-z0-9._~+/=-]{12,}'
}

foreach ($file in $textFiles) {
    $content = Get-Content -Raw -Encoding UTF8 -LiteralPath $file.FullName
    $relative = Get-RelativePath -Path $file.FullName

    foreach ($entry in $forbiddenPatterns.GetEnumerator()) {
        if ($content -match $entry.Value) {
            Add-Failure "$relative contains forbidden wording: $($entry.Key)."
        }
    }

    if ($content -match '(?m)(?:[A-Za-z]:\\|/Users/|/home/[A-Za-z0-9._-]+/)') {
        Add-Failure "$relative contains a machine-specific absolute path."
    }

    foreach ($entry in $secretPatterns.GetEnumerator()) {
        if ($content -match $entry.Value) {
            Add-Failure "$relative contains a possible secret: $($entry.Key)."
        }
    }

    if ($content -match 'https://claudeu\.com/(?:[a-z]{2}-[A-Z]{2}/)?(?:download|guide)(?:[/?#])') {
        Add-Failure "$relative links to a retired ClaudeU campaign landing path."
    }

    $claudeuLinks = [regex]::Matches($content, 'https://claudeu\.com/[^\s)>"'']*')
    foreach ($claudeuLink in $claudeuLinks) {
        $url = $claudeuLink.Value.TrimEnd('.', ',', ';')
        $isTrackedHomepage = $url -match '^https://claudeu\.com/\?utm_source=github&utm_medium=organic&utm_campaign=claude-desktop-windows-guide&utm_content=[a-z0-9-]+$'
        if (-not $isTrackedHomepage) {
            Add-Failure "$relative contains an unsupported ClaudeU destination: $url"
        }
    }

    if ($file.Extension -ne '.md') {
        continue
    }

    $matches = [regex]::Matches($content, '(?<!\!)\[[^\]]+\]\(([^)]+)\)')
    foreach ($match in $matches) {
        $target = $match.Groups[1].Value.Trim().Trim('<', '>')
        if ($target -match '^(?:https?://|mailto:|#)') {
            continue
        }

        $pathOnly = ($target -split '[?#]', 2)[0]
        if ([string]::IsNullOrWhiteSpace($pathOnly)) {
            continue
        }
        if ($pathOnly.StartsWith('/')) {
            Add-Failure "$relative contains root-absolute link: $target"
            continue
        }

        try {
            $resolvedTarget = [IO.Path]::GetFullPath((Join-Path $file.DirectoryName $pathOnly))
        }
        catch {
            Add-Failure "$relative contains invalid link target: $target"
            continue
        }

        if (-not $resolvedTarget.StartsWith($repoRoot, [StringComparison]::OrdinalIgnoreCase)) {
            Add-Failure "$relative contains a link outside the repository: $target"
        }
        elseif (-not (Test-Path -LiteralPath $resolvedTarget)) {
            Add-Failure "$relative contains a broken relative link: $target"
        }
    }
}

$requiredFiles = @(
    'README.md',
    'README.en.md',
    'LICENSE',
    'NOTICE.md',
    'DISCLAIMER.md',
    'SECURITY.md',
    'CONTRIBUTING.md',
    'docs/faq.md',
    'docs/glossary.md',
    'docs/maintenance-and-sources.md',
    '.github/ISSUE_TEMPLATE/bug-report.yml',
    '.github/ISSUE_TEMPLATE/documentation.yml',
    '.github/ISSUE_TEMPLATE/config.yml',
    '.github/workflows/docs.yml'
)

foreach ($relative in $requiredFiles) {
    if (-not (Test-Path -LiteralPath (Join-Path $repoRoot $relative))) {
        Add-Failure "Missing required file: $relative"
    }
}

$readme = Get-Content -Raw -Encoding UTF8 -LiteralPath (Join-Path $repoRoot 'README.md')
foreach ($requiredReadmeText in @(
    'https://claude.com/download',
    'docs/faq.md',
    'docs/glossary.md',
    'docs/maintenance-and-sources.md',
    'utm_content=readme-recommendation-card',
    'provider API key',
    '40%'
)) {
    if ($readme -notmatch [regex]::Escape($requiredReadmeText)) {
        Add-Failure "README.md is missing required navigation or funnel text: $requiredReadmeText"
    }
}

$issueForms = Get-ChildItem -LiteralPath (Join-Path $repoRoot '.github/ISSUE_TEMPLATE') -Filter '*.yml' -File |
    Where-Object Name -ne 'config.yml'
foreach ($form in $issueForms) {
    $content = Get-Content -Raw -Encoding UTF8 -LiteralPath $form.FullName
    foreach ($requiredKey in @('name:', 'description:', 'body:', 'validations:', 'required: true')) {
        if ($content -notmatch "(?m)^\s*$([regex]::Escape($requiredKey))") {
            Add-Failure "$($form.Name) is missing required Issue Form metadata: $requiredKey"
        }
    }
}

$workflow = Get-Content -Raw -Encoding UTF8 -LiteralPath (Join-Path $repoRoot '.github/workflows/docs.yml')
foreach ($requiredWorkflowText in @('permissions:', 'contents: read', 'windows-latest', 'Test-Docs.ps1')) {
    if ($workflow -notmatch [regex]::Escape($requiredWorkflowText)) {
        Add-Failure "Documentation workflow is missing: $requiredWorkflowText"
    }
}

if ($failures.Count -gt 0) {
    Write-Host "Documentation checks failed ($($failures.Count)):" -ForegroundColor Red
    foreach ($failure in $failures) {
        Write-Host " - $failure" -ForegroundColor Red
    }
    exit 1
}

Write-Host "Documentation checks passed." -ForegroundColor Green
Write-Host "Checked $($textFiles.Count) Markdown/YAML files and $($metadataFiles.Count) metadata pages."
