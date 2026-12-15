# Achievement Farm

[![License: Unlicense](https://img.shields.io/badge/license-Unlicense-blue.svg)](https://unlicense.org)
[![PowerShell](https://img.shields.io/badge/powershell-5.1%2B-blue.svg)](https://learn.microsoft.com/en-us/powershell/)
[![GitHub CLI](https://img.shields.io/badge/gh%20cli-2.x%2B-green.svg)](https://cli.github.com/)

This repo was used to earn GitHub achievements through real actions:

| Achievement | How it was earned | Status |
|---|---|---|
| **YOLO** | PR merged straight into main without review | farmed |
| **Pull Shark** | 2 merged pull requests (Bronze) | farmed |
| **Quickdraw** | Issue answered within 5 minutes | farmed |

Created on 2026-12-15 10:16.

## Table of Contents

- [What is this?](#what-is-this)
- [Dependencies](#dependencies)
- [Installation](#installation)
- [Usage](#usage)
- [How it works](#how-it-works)
- [Repository structure](#repository-structure)
- [Troubleshooting](#troubleshooting)
- [FAQ](#faq)
- [License](#license)

## What is this?

GitHub achievements are awarded server-side for real actions on GitHub.
There is no API to set them manually - any tool claiming otherwise is fake.
This project takes the honest route: it performs the real actions required
for three achievements, fully automated via the GitHub CLI.

Everything happens in this single public repo. No fake activity in other
peoples repos, no spam, no bots - just normal GitHub usage, automated.

## Dependencies

| Dependency | Minimum version | Required for | Install |
|---|---|---|---|
| Windows PowerShell | 5.1 | running the script | preinstalled on Windows |
| Git | 2.x | commits and pushes | `winget install Git.Git` |
| GitHub CLI (gh) | 2.x | repo/PR/issue management | `winget install GitHub.cli` |
| GitHub account | - | everything | free at github.com |

No other runtime, package manager or module is needed. The script uses only
built-in PowerShell cmdlets and the `gh`/`git` executables.

## Installation

1. Install the dependencies (see table above).
2. Log in with the GitHub CLI:

   ```powershell
   gh auth login
   ```

3. Download `farm-gh.ps1` into any folder.

## Usage

```powershell
# Recommended: bypass the execution policy for this one run
powershell -ExecutionPolicy Bypass -File .\farm-gh.ps1

# With a custom repo name (default: achievement-farm)
powershell -ExecutionPolicy Bypass -File .\farm-gh.ps1 -RepoName my-farm-repo
```

The script is idempotent: if the repo already exists, it is reused and the
files are updated. Safe to run multiple times.

## How it works

The script performs four steps, all through the GitHub CLI:

1. **Create repo** - creates a public repo (achievements only count in public repos), pushes a README, the script itself and a LICENSE.
2. **YOLO** - creates branch `feature/yolo`, opens a PR and merges it into `main` immediately, without any review.
3. **Pull Shark** - creates branch `feature/pull-shark`, opens a second PR and merges it. Two merged PRs unlock Pull Shark Bronze.
4. **Quickdraw** - opens an issue, waits 60 seconds, then answers and closes it within the 5-minute window.

Achievements are not granted instantly. GitHub typically takes from a few
minutes up to a few days to display them on your profile.

## Repository structure

```
achievement-farm/
|-- README.md        this file
|-- LICENSE          The Unlicense (public domain)
|-- farm-gh.ps1      the script that generated this repo
|-- YOLO.md          marker for the YOLO PR
|-- PULLSHARK.md     marker for the Pull Shark PR
```

## Troubleshooting

| Problem | Solution |
|---|---|
| `script is not digitally signed` | Run with `-ExecutionPolicy Bypass` (see Usage) |
| `gh: Not logged in` | Run `gh auth login` first |
| `GraphQL: Could not resolve to a Repository` | Harmless on first run - the script checks if the repo exists before creating it |
| PR merge fails | The script automatically retries with `--admin`; check branch protection rules |
| Achievement not showing | Wait 24-48 h; YOLO in particular can take days |

## FAQ

**Does this violate the GitHub ToS?**
No. All actions are normal GitHub usage in your own repo. GitHub only filters
obvious self-interactions for some achievements - worst case, a badge is not
granted. Mass-farming or faking activity in foreign repos would be a
different story and is explicitly out of scope here.

**Can I delete the repo afterwards?**
You can, but there is no need: the achievements stay even if the repo is
archived. Deleting it does not remove earned badges.

**Which achievements are NOT farmable this way?**
Arctic Code Vault (2020 program, closed) and Starstruck (needs real stars
from other people).

## License

Released under [The Unlicense](https://unlicense.org) - public domain.
Do whatever you want with it.