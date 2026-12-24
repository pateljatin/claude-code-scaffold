#Requires -Version 5.1
<#
.SYNOPSIS
    Apply the claude-code-scaffold templates to a project directory. Existing files are kept.
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\setup.ps1 -Target C:\projects\my-app
#>
param(
    [string]$Target = (Get-Location).Path
)

$ErrorActionPreference = "Stop"
$ScaffoldRoot = $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)

function Prompt-Required([string]$Question) {
    do {
        $answer = Read-Host $Question
    } while ([string]::IsNullOrWhiteSpace($answer))
    return $answer.Trim()
}

Write-Host "`nclaude-code-scaffold setup`n" -ForegroundColor Cyan

$projectName = Prompt-Required "Project name (e.g. my-app)"
$description = Prompt-Required "One-line project description"
$stack       = Prompt-Required "Primary stack (e.g. Next.js, Python, Swift and SwiftUI)"

Write-Host "`nTarget directory: $Target"
$confirm = Read-Host "Apply scaffold here? [y/N]"
if ($confirm -notmatch "^[yY]") {
    Write-Host "Aborted."
    exit 0
}

# .NET file calls ignore PowerShell's current location, so the path must be absolute.
$Target = (New-Item -ItemType Directory -Path $Target -Force).FullName

$files = @(
    "CLAUDE.md",
    ".claude/settings.json",
    ".claude/hooks/banned-word-check.sh",
    ".claude/skills/verify/SKILL.md",
    ".claude/skills/next/SKILL.md",
    ".github/workflows/claude-pr-assistant.yml"
)

$written = @()
foreach ($file in $files) {
    $dst = Join-Path $Target $file
    if (Test-Path -LiteralPath $dst) {
        Write-Host "  kept your $file"
        continue
    }
    New-Item -ItemType Directory -Path (Split-Path $dst) -Force | Out-Null
    $content = [System.IO.File]::ReadAllText((Join-Path $ScaffoldRoot $file), $utf8)
    $content = $content.Replace("YOUR_PROJECT", $projectName).Replace("YOUR_DESCRIPTION", $description).Replace("YOUR_STACK", $stack)
    [System.IO.File]::WriteAllText($dst, $content, $utf8)
    $written += $file
    Write-Host "  wrote $file"
}

function Add-Lines([string]$Name, [string[]]$Lines) {
    $path = Join-Path $Target $Name
    $text = ""
    if (Test-Path -LiteralPath $path) { $text = [System.IO.File]::ReadAllText($path, $utf8) }
    $existing = $text -split "`r?`n"
    $missing = @($Lines | Where-Object { $existing -cnotcontains $_ })
    if ($missing.Count -eq 0) { return }
    # Added lines go first, so your own lines, including "!" exceptions, still win.
    [System.IO.File]::WriteAllText($path, ($missing -join "`n") + "`n" + $text, $utf8)
    Write-Host "  updated $Name"
}

Add-Lines ".gitignore" @('.env', '.env.*', '!.env.example', '*.pem', '*.key', '*.p8', '*.p12', '*.mobileprovision',
    '.claude/settings.local.json', '.claude/worktrees/', 'CLAUDE.local.md', 'xcuserdata/', 'DerivedData/', '.DS_Store')
Add-Lines ".gitattributes" @('*.sh text eol=lf')

$settings = Join-Path $Target ".claude/settings.json"
if (-not (Select-String -LiteralPath $settings -SimpleMatch "banned-word-check.sh" -Quiet)) {
    Write-Host "`nYour settings.json was kept, so the hook and permission rules are not active."
    Write-Host "Copy what you want from $ScaffoldRoot\.claude\settings.json"
}

Write-Host "`nScaffold applied." -ForegroundColor Green

# git writes progress and warnings to stderr, which would stop the script under "Stop".
$ErrorActionPreference = "Continue"
git -C $Target rev-parse --is-inside-work-tree 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) {
    $createRepo = Read-Host "`nCreate a private GitHub repo '$projectName' now? [y/N]"
    if ($createRepo -match "^[yY]") {
        git -C $Target init -q
        git -C $Target add -- .gitignore .gitattributes @written
        git -C $Target commit -qm "Add Claude Code setup"
        if ($LASTEXITCODE -ne 0) {
            Write-Host "The commit failed, so no GitHub repo was created. Fix it and run gh repo create."
            exit 1
        }
        gh repo create $projectName --private --source $Target --remote origin --push
    }
}

Write-Host "`nNext: open Claude Code in $Target. For the PR assistant, run 'claude setup-token',"
Write-Host "then 'gh secret set CLAUDE_CODE_OAUTH_TOKEN' in the project."
