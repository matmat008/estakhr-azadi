[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$SitePath
)

$ErrorActionPreference = 'Stop'
$SourceRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$RequiredSourceFiles = @(
    'index.html', 'classes.html', 'coach.html', 'admin.html', 'admin-news.html',
    'payment-test.html', 'registration-result.html',
    'assets\css\base.css', 'assets\css\home.css', 'assets\css\admin.css',
    'assets\css\dashboard.css', 'assets\css\classes.css', 'assets\css\coach.css', 'assets\css\payment.css', 'assets\css\mobile.css',
    'assets\js\store.js', 'assets\js\home.js', 'assets\js\coach.js',
    'assets\js\classes.js', 'assets\js\dashboard.js', 'assets\js\payment-test.js',
    'assets\images\pool-background.webp', 'assets\logo.png'
)

foreach ($relativeFile in $RequiredSourceFiles) {
    $sourceFile = Join-Path $SourceRoot $relativeFile
    if (-not (Test-Path -LiteralPath $sourceFile -PathType Leaf)) {
        throw "Required update file is missing: $relativeFile"
    }
}

if (-not (Test-Path -LiteralPath $SitePath -PathType Container)) {
    throw "Website folder does not exist: $SitePath"
}

$TargetRoot = (Resolve-Path -LiteralPath $SitePath).Path
$SourceFullPath = (Resolve-Path -LiteralPath $SourceRoot).Path
if ([string]::Equals($TargetRoot, $SourceFullPath, [System.StringComparison]::OrdinalIgnoreCase)) {
    throw 'The target folder cannot be the extracted update package folder.'
}

$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$targetName = Split-Path -Path $TargetRoot -Leaf
$targetParent = Split-Path -Path $TargetRoot -Parent
$BackupRoot = Join-Path $targetParent ("{0}-backup-{1}" -f $targetName, $timestamp)
New-Item -ItemType Directory -Path $BackupRoot -Force | Out-Null

$ExcludedNames = @('POWERSHELL-UPDATE.txt', 'README.txt')
$ItemsToCopy = @(Get-ChildItem -LiteralPath $SourceRoot -Force | Where-Object { [Array]::IndexOf($ExcludedNames, $_.Name) -lt 0 })
foreach ($item in $ItemsToCopy) {
    $existingTarget = Join-Path $TargetRoot $item.Name
    if (Test-Path -LiteralPath $existingTarget) {
        Copy-Item -LiteralPath $existingTarget -Destination $BackupRoot -Recurse -Force
    }
}
foreach ($item in $ItemsToCopy) {
    Copy-Item -LiteralPath $item.FullName -Destination $TargetRoot -Recurse -Force
}

Write-Host ''
Write-Host 'Azadi Pool website update completed successfully.' -ForegroundColor Green
Write-Host ("Website folder: {0}" -f $TargetRoot)
Write-Host ("Backup folder:  {0}" -f $BackupRoot)
Write-Host ''
Write-Host 'Local website files have been updated.' -ForegroundColor Cyan
Write-Host 'Publish the updated folder using your hosting workflow.' -ForegroundColor Yellow
Write-Host 'This script does not upload files to a hosting provider.' -ForegroundColor Yellow
