[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$RepositoryUrl
)

$ErrorActionPreference = 'Stop'
$SiteRoot = Split-Path -Parent $MyInvocation.MyCommand.Path

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw 'Git was not found. Install Git for Windows, then reopen PowerShell.'
}

if ([string]::IsNullOrWhiteSpace($RepositoryUrl)) {
    $RepositoryUrl = Read-Host 'Enter the GitHub repository URL (HTTPS or SSH)'
}
if ([string]::IsNullOrWhiteSpace($RepositoryUrl)) {
    throw 'A GitHub repository URL is required.'
}
if ($RepositoryUrl -notmatch '^(https://github\.com/[^/]+/[^/]+(\.git)?|git@github\.com:[^/]+/[^/]+(\.git)?)$') {
    throw 'Repository URL must be a GitHub HTTPS or SSH repository URL.'
}

if (-not (Test-Path -LiteralPath (Join-Path $SiteRoot 'index.html') -PathType Leaf)) {
    throw 'index.html was not found beside this script. Run this script from the extracted website folder.'
}

Push-Location $SiteRoot
try {
    if (-not (Test-Path -LiteralPath (Join-Path $SiteRoot '.git'))) {
        git init
        if ($LASTEXITCODE -ne 0) { throw 'git init failed.' }
    }

    git branch -M main
    if ($LASTEXITCODE -ne 0) { throw 'Could not set the main branch.' }

    $remotes = @(git remote)
    if ($remotes -contains 'origin') {
        git remote set-url origin $RepositoryUrl
    } else {
        git remote add origin $RepositoryUrl
    }
    if ($LASTEXITCODE -ne 0) { throw 'Could not configure the origin remote.' }

    $gitName = (git config user.name 2>$null)
    if ([string]::IsNullOrWhiteSpace($gitName)) {
        $gitName = Read-Host 'Enter your Git commit display name'
        git config user.name $gitName
    }
    $gitEmail = (git config user.email 2>$null)
    if ([string]::IsNullOrWhiteSpace($gitEmail)) {
        $gitEmail = Read-Host 'Enter your Git commit email'
        git config user.email $gitEmail
    }

    git add --all
    if ($LASTEXITCODE -ne 0) { throw 'git add failed.' }

    git diff --cached --quiet
    if ($LASTEXITCODE -eq 1) {
        $stamp = Get-Date -Format 'yyyy-MM-dd HH:mm'
        git commit -m "Update Azadi Pool website $stamp"
        if ($LASTEXITCODE -ne 0) { throw 'git commit failed.' }
    } elseif ($LASTEXITCODE -ne 0) {
        throw 'Could not inspect staged changes.'
    } else {
        Write-Host 'No new file changes to commit.' -ForegroundColor Yellow
    }

    git push -u origin main
    if ($LASTEXITCODE -ne 0) { throw 'git push failed. Check GitHub access and repository URL.' }

    Write-Host ''
    Write-Host 'Website files were pushed to GitHub successfully.' -ForegroundColor Green
    Write-Host 'Next: open GitHub repository Settings > Pages.' -ForegroundColor Cyan
    Write-Host 'Set Source to Deploy from a branch, Branch to main, Folder to /(root), then Save.' -ForegroundColor Cyan
    Write-Host 'The published site URL will appear in Settings > Pages.' -ForegroundColor Cyan
} finally {
    Pop-Location
}
