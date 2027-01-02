[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'

function Write-Info([string]$Message) { Write-Host "[INFO] $Message" -ForegroundColor Cyan }
function Write-Ok([string]$Message) { Write-Host "[OK]   $Message" -ForegroundColor Green }
function Write-Warn([string]$Message) { Write-Host "[WARN] $Message" -ForegroundColor Yellow }
function Get-ProjectRelativePath([string]$Path) {
    $root = [System.IO.Path]::GetFullPath($projectRoot).TrimEnd('\', '/') + [System.IO.Path]::DirectorySeparatorChar
    $full = [System.IO.Path]::GetFullPath($Path)
    return $full.Substring($root.Length)
}

$projectRoot = (Get-Location).Path
$pubspecPath = Join-Path $projectRoot 'pubspec.yaml'
$appPath = Join-Path $projectRoot 'lib\app\app.dart'

if (-not (Test-Path -LiteralPath $pubspecPath)) {
    throw 'pubspec.yaml tidak ditemukan. Jalankan script dari root project Flutter.'
}
if (-not (Test-Path -LiteralPath $appPath)) {
    throw 'lib\app\app.dart tidak ditemukan. Jalankan script dari root project myfinance.'
}

$pubspec = [System.IO.File]::ReadAllText($pubspecPath)
if ($pubspec -notmatch '(?m)^\s{2}material_ui\s*:') {
    throw 'Dependency material_ui tidak ditemukan sebagai dependency langsung di pubspec.yaml. Tidak ada file yang diubah.'
}

$sourceRoots = @('lib', 'test', 'integration_test') |
    ForEach-Object { Join-Path $projectRoot $_ } |
    Where-Object { Test-Path -LiteralPath $_ }

$dartFiles = @(
    foreach ($root in $sourceRoots) {
        Get-ChildItem -LiteralPath $root -Recurse -File -Filter '*.dart'
    }
)
if ($dartFiles.Count -eq 0) {
    throw 'Tidak ada file Dart di folder lib/test/integration_test.'
}

# Mixing flutter_localizations' legacy Material delegate types with material_ui
# causes separate MaterialLocalizations types and runtime lookup failures.
$legacyLocalizationImports = @()
foreach ($file in $dartFiles) {
    $text = [System.IO.File]::ReadAllText($file.FullName)
    if ($text -match "package:flutter_localizations/flutter_localizations\.dart") {
        $legacyLocalizationImports += $file.FullName
    }
}
if ($legacyLocalizationImports.Count -gt 0) {
    Write-Warn 'Ditemukan import flutter_localizations legacy berikut:'
    $legacyLocalizationImports | ForEach-Object { Write-Host "  $_" }
    throw 'Hentikan migrasi otomatis untuk menghindari ambiguous imports. Tidak ada file yang diubah.'
}

# Read all source files and prepare the complete change set in memory first.
$changes = [ordered]@{}
$legacyMaterialFiles = @()
foreach ($file in $dartFiles) {
    $oldText = [System.IO.File]::ReadAllText($file.FullName)
    if ($oldText.Contains("package:flutter/material.dart")) {
        $legacyMaterialFiles += $file.FullName
        $newText = $oldText.Replace("package:flutter/material.dart", "package:material_ui/material_ui.dart")
        if ($newText -ne $oldText) { $changes[$file.FullName] = $newText }
    }
}

$appText = [System.IO.File]::ReadAllText($appPath)
$appCurrent = if ($changes.Contains($appPath)) { [string]$changes[$appPath] } else { $appText }

# Replace the exact legacy Material + Widgets localization delegate block.
# The expression tolerates CRLF, LF, tabs, and formatter whitespace.
$legacyDelegatesPattern = '(?ms)^[ \t]*localizationsDelegates[ \t]*:[ \t]*const[ \t]*\[[ \t\r\n]*DefaultMaterialLocalizations\.delegate[ \t\r\n]*,[ \t\r\n]*DefaultWidgetsLocalizations\.delegate[ \t\r\n]*,?[ \t\r\n]*\][ \t]*,?'
$legacyDelegateMatches = [regex]::Matches($appCurrent, $legacyDelegatesPattern)
$hasNewDelegates = $appCurrent -match '(?m)^[ \t]*localizationsDelegates[ \t]*:[ \t]*GlobalMaterialLocalizations\.delegates[ \t]*,?'
if ($legacyDelegateMatches.Count -eq 1) {
    $appCurrent = [regex]::Replace(
        $appCurrent,
        $legacyDelegatesPattern,
        '      localizationsDelegates: GlobalMaterialLocalizations.delegates,'
    )
}
elseif ($legacyDelegateMatches.Count -gt 1) {
    throw "Ditemukan $($legacyDelegateMatches.Count) blok delegate legacy di app.dart. Tidak ada file yang diubah."
}
elseif (-not $hasNewDelegates) {
    throw 'Blok localization legacy maupun GlobalMaterialLocalizations.delegates tidak ditemukan di app.dart. Tidak ada file yang diubah.'
}

# Add the compatibility bridge at MaterialApp.builder. Use routerConfig as the
# insertion anchor rather than relying on a particular unrelated property line.
$hasBridge = $appCurrent.Contains('MaterialUiCompatibilityBridge')
$builderMatches = [regex]::Matches($appCurrent, '(?m)^[ \t]*builder[ \t]*:')
if (-not $hasBridge) {
    if ($builderMatches.Count -gt 0) {
        throw 'app.dart sudah memiliki builder khusus. Script tidak akan menimpa callback tersebut; integrasikan MaterialUiCompatibilityBridge secara manual. Tidak ada file yang diubah.'
    }

    $routerPattern = '(?m)^([ \t]*)routerConfig[ \t]*:'
    $routerMatch = [regex]::Match($appCurrent, $routerPattern)
    if (-not $routerMatch.Success) {
        throw 'Properti routerConfig tidak ditemukan untuk memasang compatibility bridge. Tidak ada file yang diubah.'
    }

    $newline = if ($appCurrent.Contains("`r`n")) { "`r`n" } else { "`n" }
    $indent = $routerMatch.Groups[1].Value
    $builderLine = $indent + 'builder: (context, child) => MaterialUiCompatibilityBridge(child: child!),' + $newline
    $appCurrent = $appCurrent.Insert($routerMatch.Index, $builderLine)
}

# Make sure app.dart has the standalone import; the global replacement above
# handles the usual case, but validate it explicitly before writing.
if ($appCurrent -notmatch "package:material_ui/material_ui\.dart") {
    throw 'app.dart belum mengimpor material_ui. Tidak ada file yang diubah.'
}
if ($appCurrent -notmatch 'GlobalMaterialLocalizations\.delegates') {
    throw 'GlobalMaterialLocalizations.delegates belum terpasang. Tidak ada file yang diubah.'
}
if (-not $appCurrent.Contains('MaterialUiCompatibilityBridge')) {
    throw 'MaterialUiCompatibilityBridge belum terpasang. Tidak ada file yang diubah.'
}
$changes[$appPath] = $appCurrent

if ($changes.Count -eq 0) {
    Write-Ok 'Source sudah menggunakan material_ui, delegates baru, dan compatibility bridge. Tidak ada perubahan diperlukan.'
    exit 0
}

Write-Host ''
Write-Info "File yang masih memakai flutter/material.dart: $($legacyMaterialFiles.Count)"
Write-Info "Total file yang akan diubah: $($changes.Count)"
$changes.Keys | ForEach-Object { Write-Host "  - $((Get-ProjectRelativePath $_))" }

if ($DryRun -or $WhatIfPreference) {
    Write-Warn 'Dry run: tidak ada file yang diubah.'
    exit 0
}

$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$backupRoot = Join-Path $projectRoot ".patch-backups\pulse-material-ui-localization-v2-$timestamp"
New-Item -ItemType Directory -Path $backupRoot -Force | Out-Null
foreach ($path in $changes.Keys) {
    $relative = Get-ProjectRelativePath $path
    $backupPath = Join-Path $backupRoot $relative
    $backupDir = Split-Path -Parent $backupPath
    New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
    Copy-Item -LiteralPath $path -Destination $backupPath -Force
}

try {
    foreach ($path in $changes.Keys) {
        [System.IO.File]::WriteAllText($path, [string]$changes[$path], [System.Text.UTF8Encoding]::new($false))
    }
}
catch {
    Write-Warn 'Penulisan gagal. Memulihkan file yang sudah sempat ditulis dari backup.'
    foreach ($path in $changes.Keys) {
        $relative = Get-ProjectRelativePath $path
        $backupPath = Join-Path $backupRoot $relative
        if (Test-Path -LiteralPath $backupPath) {
            Copy-Item -LiteralPath $backupPath -Destination $path -Force
        }
    }
    throw
}

$remainingLegacy = @()
foreach ($file in $dartFiles) {
    $text = [System.IO.File]::ReadAllText($file.FullName)
    if ($text.Contains("package:flutter/material.dart")) { $remainingLegacy += $file.FullName }
}

Write-Host ''
Write-Host 'PULSE MATERIAL_UI + LOCALIZATION MIGRATION V2: SUCCESS' -ForegroundColor Green
Write-Host "Backup: $backupRoot"
Write-Host "Material imports migrated: $($legacyMaterialFiles.Count)"
Write-Host 'App delegates: GlobalMaterialLocalizations.delegates'
Write-Host 'Legacy compatibility bridge: enabled'
if ($remainingLegacy.Count -gt 0) {
    Write-Warn 'Masih ada import legacy yang tersisa:'
    $remainingLegacy | ForEach-Object { Write-Host "  $_" }
}
Write-Host 'pubspec.yaml, pubspec.lock, database, Drift files, user data, and app behavior callbacks were not changed.'
