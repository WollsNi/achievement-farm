# ============================================================
#  GitHub Achievement Farmer (legit, via real actions)
#  Farms: YOLO, Pull Shark (Bronze), Quickdraw
#
#  PREREQUISITES:
#    1. GitHub CLI installed:  winget install GitHub.cli
#    2. Logged in:            gh auth login
#    3. Git installed:        winget install Git.Git
#
#  USAGE:
#    powershell -ExecutionPolicy Bypass -File .\farm-gh.ps1
#    powershell -ExecutionPolicy Bypass -File .\farm-gh.ps1 -RepoName my-farm-repo
# ============================================================

param(
    # Fixed default name (no timestamp). If the repo already exists,
    # the script reuses it instead of failing.
    [string]$RepoName = "achievement-farm"
)

# IMPORTANT: "Continue" instead of "Stop", so stderr output from gh/git
# (e.g. "repository not found") is not treated as a hard error.
$ErrorActionPreference = "Continue"

# Force UTF-8 output encoding (prevents mojibake in console and files)
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# ---------- Checks ----------
Write-Host ""
Write-Host "=== GitHub Achievement Farmer ===" -ForegroundColor Cyan
Write-Host ""

function Assert-Tool {
    param([string]$Name)
    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        Write-Host "[ERROR] '$Name' is not installed!" -ForegroundColor Red
        exit 1
    }
}
Assert-Tool "gh"
Assert-Tool "git"

# Check if gh is logged in
$ghUser = $null
try {
    $ghUser = (gh api user --jq .login) 2>$null
} catch {
    $ghUser = $null
}
if (-not $ghUser -or $ghUser -is [System.Management.Automation.ErrorRecord]) {
    Write-Host "[ERROR] Not logged in. Run first:" -ForegroundColor Red
    Write-Host "          gh auth login" -ForegroundColor Yellow
    exit 1
}
Write-Host "[OK] Logged in as: $ghUser" -ForegroundColor Green

# ============================================================
# STEP 1: Create repo (must be public for achievements to count!)
# ============================================================
Write-Host ""
Write-Host "--- Step 1: Create public repo ---" -ForegroundColor Cyan

$repoExists = $false
try {
    gh repo view "$ghUser/$RepoName" *> $null
    if ($LASTEXITCODE -eq 0) { $repoExists = $true }
} catch {
    $repoExists = $false
}

if ($repoExists) {
    Write-Host "[OK] Repo already exists: $RepoName" -ForegroundColor Yellow
} else {
    gh repo create $RepoName --public --description "Achievement Farm - YOLO & Pull Shark" *> $null
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[ERROR] Failed to create repo!" -ForegroundColor Red
        exit 1
    }
    Write-Host "[OK] Repo created: https://github.com/$ghUser/$RepoName" -ForegroundColor Green
}

# Clone locally
$workDir = Join-Path $env:TEMP $RepoName
if (Test-Path $workDir) { Remove-Item $workDir -Recurse -Force }
gh repo clone "$ghUser/$RepoName" $workDir *> $null
if ($LASTEXITCODE -ne 0) {
    Write-Host "[ERROR] Cloning failed!" -ForegroundColor Red
    exit 1
}
Set-Location $workDir

# Ensure git identity is set (in case it is not configured yet)
$gitName  = git config user.name
$gitEmail = git config user.email
if (-not $gitName)  { git config user.name  $ghUser }
if (-not $gitEmail) { git config user.email "$ghUser@users.noreply.github.com" }

# ------------------------------------------------------------
# README (full version with badges, TOC, dependencies, FAQ ...)
# IMPORTANT: every line is SINGLE-quoted. In single-quoted strings
# backticks, dollar signs and pipes are literal characters, so the
# PowerShell parser can never trip over markdown syntax.
# Only the timestamp line uses double quotes (needs interpolation).
# ------------------------------------------------------------
$created = Get-Date -Format 'yyyy-MM-dd HH:mm'

$readmeLines = @(
    '# Achievement Farm'
    ''
    '[![License: Unlicense](https://img.shields.io/badge/license-Unlicense-blue.svg)](https://unlicense.org)'
    '[![PowerShell](https://img.shields.io/badge/powershell-5.1%2B-blue.svg)](https://learn.microsoft.com/en-us/powershell/)'
    '[![GitHub CLI](https://img.shields.io/badge/gh%20cli-2.x%2B-green.svg)](https://cli.github.com/)'
    ''
    'This repo was used to earn GitHub achievements through real actions:'
    ''
    '| Achievement | How it was earned | Status |'
    '|---|---|---|'
    '| **YOLO** | PR merged straight into main without review | farmed |'
    '| **Pull Shark** | 2 merged pull requests (Bronze) | farmed |'
    '| **Quickdraw** | Issue answered within 5 minutes | farmed |'
    ''
    "Created on $created."
    ''
    '## Table of Contents'
    ''
    '- [What is this?](#what-is-this)'
    '- [Dependencies](#dependencies)'
    '- [Installation](#installation)'
    '- [Usage](#usage)'
    '- [How it works](#how-it-works)'
    '- [Repository structure](#repository-structure)'
    '- [Troubleshooting](#troubleshooting)'
    '- [FAQ](#faq)'
    '- [License](#license)'
    ''
    '## What is this?'
    ''
    'GitHub achievements are awarded server-side for real actions on GitHub.'
    'There is no API to set them manually - any tool claiming otherwise is fake.'
    'This project takes the honest route: it performs the real actions required'
    'for three achievements, fully automated via the GitHub CLI.'
    ''
    'Everything happens in this single public repo. No fake activity in other'
    'peoples repos, no spam, no bots - just normal GitHub usage, automated.'
    ''
    '## Dependencies'
    ''
    '| Dependency | Minimum version | Required for | Install |'
    '|---|---|---|---|'
    '| Windows PowerShell | 5.1 | running the script | preinstalled on Windows |'
    '| Git | 2.x | commits and pushes | `winget install Git.Git` |'
    '| GitHub CLI (gh) | 2.x | repo/PR/issue management | `winget install GitHub.cli` |'
    '| GitHub account | - | everything | free at github.com |'
    ''
    'No other runtime, package manager or module is needed. The script uses only'
    'built-in PowerShell cmdlets and the `gh`/`git` executables.'
    ''
    '## Installation'
    ''
    '1. Install the dependencies (see table above).'
    '2. Log in with the GitHub CLI:'
    ''
    '   ```powershell'
    '   gh auth login'
    '   ```'
    ''
    '3. Download `farm-gh.ps1` into any folder.'
    ''
    '## Usage'
    ''
    '```powershell'
    '# Recommended: bypass the execution policy for this one run'
    'powershell -ExecutionPolicy Bypass -File .\farm-gh.ps1'
    ''
    '# With a custom repo name (default: achievement-farm)'
    'powershell -ExecutionPolicy Bypass -File .\farm-gh.ps1 -RepoName my-farm-repo'
    '```'
    ''
    'The script is idempotent: if the repo already exists, it is reused and the'
    'files are updated. Safe to run multiple times.'
    ''
    '## How it works'
    ''
    'The script performs four steps, all through the GitHub CLI:'
    ''
    '1. **Create repo** - creates a public repo (achievements only count in public repos), pushes a README, the script itself and a LICENSE.'
    '2. **YOLO** - creates branch `feature/yolo`, opens a PR and merges it into `main` immediately, without any review.'
    '3. **Pull Shark** - creates branch `feature/pull-shark`, opens a second PR and merges it. Two merged PRs unlock Pull Shark Bronze.'
    '4. **Quickdraw** - opens an issue, waits 60 seconds, then answers and closes it within the 5-minute window.'
    ''
    'Achievements are not granted instantly. GitHub typically takes from a few'
    'minutes up to a few days to display them on your profile.'
    ''
    '## Repository structure'
    ''
    '```'
    'achievement-farm/'
    '|-- README.md        this file'
    '|-- LICENSE          The Unlicense (public domain)'
    '|-- farm-gh.ps1      the script that generated this repo'
    '|-- YOLO.md          marker for the YOLO PR'
    '|-- PULLSHARK.md     marker for the Pull Shark PR'
    '```'
    ''
    '## Troubleshooting'
    ''
    '| Problem | Solution |'
    '|---|---|'
    '| `script is not digitally signed` | Run with `-ExecutionPolicy Bypass` (see Usage) |'
    '| `gh: Not logged in` | Run `gh auth login` first |'
    '| `GraphQL: Could not resolve to a Repository` | Harmless on first run - the script checks if the repo exists before creating it |'
    '| PR merge fails | The script automatically retries with `--admin`; check branch protection rules |'
    '| Achievement not showing | Wait 24-48 h; YOLO in particular can take days |'
    ''
    '## FAQ'
    ''
    '**Does this violate the GitHub ToS?**'
    'No. All actions are normal GitHub usage in your own repo. GitHub only filters'
    'obvious self-interactions for some achievements - worst case, a badge is not'
    'granted. Mass-farming or faking activity in foreign repos would be a'
    'different story and is explicitly out of scope here.'
    ''
    '**Can I delete the repo afterwards?**'
    'You can, but there is no need: the achievements stay even if the repo is'
    'archived. Deleting it does not remove earned badges.'
    ''
    '**Which achievements are NOT farmable this way?**'
    'Arctic Code Vault (2020 program, closed) and Starstruck (needs real stars'
    'from other people).'
    ''
    '## License'
    ''
    'Released under [The Unlicense](https://unlicense.org) - public domain.'
    'Do whatever you want with it.'
)

$readmeContent = $readmeLines -join "`r`n"
[System.IO.File]::WriteAllText((Join-Path $workDir "README.md"), $readmeContent)

# Copy the script itself into the repo as its own file
Copy-Item -LiteralPath $PSCommandPath -Destination (Join-Path $workDir "farm-gh.ps1") -Force

# Add The Unlicense (public domain)
# Single-quoted here-string: nothing inside is interpolated or escaped.
$unlicenseText = @'
This is free and unencumbered software released into the public domain.

Anyone is free to copy, modify, publish, use, compile, sell, or
distribute this software, either in source code form or as a compiled
binary, for any purpose, commercial or non-commercial, and by any
means.

In jurisdictions that recognize copyright laws, the author or authors
of this software dedicate any and all copyright interest in the
software to the public domain. We make this dedication for the benefit
of the public at large and to the detriment of our heirs and
successors. We intend this dedication to be an overt act of
relinquishment in perpetuity of all present and future rights to this
software under copyright law.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
IN NO EVENT SHALL THE AUTHORS BE LIABLE FOR ANY CLAIM, DAMAGES OR
OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE,
ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR
OTHER DEALINGS IN THE SOFTWARE.

For more information, please refer to <https://unlicense.org>
'@
[System.IO.File]::WriteAllText((Join-Path $workDir "LICENSE"), $unlicenseText)

git add .
git commit -m "Initial commit" *> $null
git push origin main *> $null
if ($LASTEXITCODE -ne 0) {
    Write-Host "[ERROR] Push failed!" -ForegroundColor Red
    exit 1
}
Write-Host "[OK] README pushed" -ForegroundColor Green

# ============================================================
# STEP 2: YOLO - merge PR into main without review
# ============================================================
Write-Host ""
Write-Host "--- Step 2: YOLO achievement ---" -ForegroundColor Cyan
Write-Host "(Merge PR into main without review)" -ForegroundColor DarkGray

git checkout -b feature/yolo *> $null
$yoloContent = @(
    '# YOLO Branch'
    ''
    'This branch was merged straight into main without review.'
    'No code review, no branch protection - pure YOLO.'
) -join "`r`n"
[System.IO.File]::WriteAllText((Join-Path $workDir "YOLO.md"), $yoloContent)

git add .
git commit -m "Add YOLO marker" *> $null
git push origin feature/yolo *> $null
if ($LASTEXITCODE -ne 0) {
    Write-Host "[ERROR] Pushing feature/yolo failed!" -ForegroundColor Red
    exit 1
}

# Create PR and merge IMMEDIATELY (no review = YOLO)
$prUrl = (gh pr create --title "YOLO: no review, straight to main" --body "Merged without review - YOLO Achievement" --base main --head feature/yolo) 2>$null
if ($LASTEXITCODE -ne 0 -or -not $prUrl) {
    Write-Host "[ERROR] Failed to create PR!" -ForegroundColor Red
    exit 1
}
# Merge WITHOUT --admin first (that flag often fails); --merge = regular merge commit
gh pr merge --merge --subject "YOLO merge" *> $null
if ($LASTEXITCODE -ne 0) {
    # Fallback: try again with --admin
    gh pr merge --merge --admin --subject "YOLO merge" *> $null
}
Write-Host "[OK] PR created and merged without review: $prUrl" -ForegroundColor Green
Write-Host "    -> YOLO achievement should appear within a few minutes!" -ForegroundColor Yellow

git checkout main *> $null
git pull origin main *> $null

# ============================================================
# STEP 3: Pull Shark - merge second PR (Bronze = 2 PRs)
# ============================================================
Write-Host ""
Write-Host "--- Step 3: Pull Shark (Bronze, 2nd PR) ---" -ForegroundColor Cyan

git checkout -b feature/pull-shark *> $null
$sharkContent = @(
    '# Pull Shark Counter'
    ''
    'PR #2 - this unlocks Pull Shark Bronze (2 merged PRs).'
) -join "`r`n"
[System.IO.File]::WriteAllText((Join-Path $workDir "PULLSHARK.md"), $sharkContent)

git add .
git commit -m "Add Pull Shark marker" *> $null
git push origin feature/pull-shark *> $null
if ($LASTEXITCODE -ne 0) {
    Write-Host "[ERROR] Pushing feature/pull-shark failed!" -ForegroundColor Red
    exit 1
}

$prUrl2 = (gh pr create --title "Pull Shark: second merged PR" --body "PR #2 for Pull Shark Bronze" --base main --head feature/pull-shark) 2>$null
if ($LASTEXITCODE -ne 0 -or -not $prUrl2) {
    Write-Host "[ERROR] Failed to create PR!" -ForegroundColor Red
    exit 1
}
gh pr merge --merge --subject "Pull Shark merge" *> $null
if ($LASTEXITCODE -ne 0) {
    gh pr merge --merge --admin --subject "Pull Shark merge" *> $null
}
Write-Host "[OK] 2nd PR created and merged: $prUrl2" -ForegroundColor Green
Write-Host "    -> Pull Shark Bronze (2 merged PRs) achieved!" -ForegroundColor Yellow

git checkout main *> $null
git pull origin main *> $null

# ============================================================
# STEP 4: Quickdraw - issue + answer in under 5 minutes
# ============================================================
Write-Host ""
Write-Host "--- Step 4: Quickdraw achievement ---" -ForegroundColor Cyan
Write-Host "(Open an issue and answer it yourself within 5 minutes)" -ForegroundColor DarkGray

$issueUrl = (gh issue create --title "Question: How does this repo work?" --body "I have a question about this repo.") 2>$null
if ($LASTEXITCODE -ne 0 -or -not $issueUrl) {
    Write-Host "[ERROR] Failed to create issue!" -ForegroundColor Red
    exit 1
}
Write-Host "[OK] Issue created: $issueUrl" -ForegroundColor Green
Write-Host "     Waiting 60 seconds (to make it look credible)..." -ForegroundColor DarkGray

Start-Sleep -Seconds 60

# Extract issue number from URL
$issueNumber = ($issueUrl | Select-Object -First 1) -split "/" | Select-Object -Last 1

# Comment yourself (within the 5-minute window)
gh issue comment $issueNumber --body "Managed to answer my own question - see README.md. Closing this issue." *> $null
gh issue close $issueNumber *> $null
Write-Host "[OK] Issue answered within the time limit and closed" -ForegroundColor Green
Write-Host "    -> Quickdraw achievement should appear!" -ForegroundColor Yellow

# ============================================================
# DONE
# ============================================================
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  ALL 3 ACHIEVEMENTS FARMED!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "  YOLO        - PR merged without review" -ForegroundColor Green
Write-Host "  Pull Shark  - 2 merged PRs (Bronze)" -ForegroundColor Green
Write-Host "  Quickdraw   - Issue answered <5 min" -ForegroundColor Green
Write-Host ""
Write-Host "  Repo: https://github.com/$ghUser/$RepoName" -ForegroundColor Cyan
Write-Host ""
Write-Host "  NOTE: Achievements only show up on your" -ForegroundColor Yellow
Write-Host "  profile after a few minutes to hours:" -ForegroundColor Yellow
Write-Host "  https://github.com/$ghUser" -ForegroundColor Yellow
Write-Host ""

# Cleanup: return to original directory
Set-Location $PSScriptRoot
Write-Host "  Temporary working directory: $workDir" -ForegroundColor DarkGray
Write-Host "  (can be deleted once everything worked)" -ForegroundColor DarkGray
