[CmdletBinding()]
param(
    [string]$ProjectRoot = (Get-Location).Path,
    [string]$BackupDirectory = ""
)

$ErrorActionPreference = 'Stop'

function Test-ExcludedRelativePath {
    param(
        [Parameter(Mandatory = $true)][string]$RelativePath,
        [Parameter(Mandatory = $true)][string[]]$ExcludedDirectoryNames,
        [Parameter(Mandatory = $true)][string[]]$ExcludedFileExtensions
    )

    $segments = $RelativePath -split '[\\/]'
    foreach ($segment in $segments) {
        if ($ExcludedDirectoryNames -contains $segment) {
            return $true
        }
    }

    $extension = [System.IO.Path]::GetExtension($RelativePath).ToLowerInvariant()
    if ($ExcludedFileExtensions -contains $extension) {
        return $true
    }

    return $false
}

$resolvedRoot = (Resolve-Path -LiteralPath $ProjectRoot).Path.TrimEnd('\', '/')
if (-not (Test-Path -LiteralPath (Join-Path $resolvedRoot 'pubspec.yaml') -PathType Leaf)) {
    throw "Folder project tidak valid: pubspec.yaml tidak ditemukan di '$resolvedRoot'. Jalankan script dari root project Flutter."
}
if (-not (Test-Path -LiteralPath (Join-Path $resolvedRoot 'lib') -PathType Container)) {
    throw "Folder project tidak valid: folder lib tidak ditemukan di '$resolvedRoot'."
}

$projectName = Split-Path -Path $resolvedRoot -Leaf
if ([string]::IsNullOrWhiteSpace($BackupDirectory)) {
    $parentDirectory = Split-Path -Path $resolvedRoot -Parent
    $BackupDirectory = Join-Path $parentDirectory ($projectName + '-backups')
}

New-Item -ItemType Directory -Path $BackupDirectory -Force | Out-Null
$BackupDirectory = (Resolve-Path -LiteralPath $BackupDirectory).Path

$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$archivePath = Join-Path $BackupDirectory ("PULSE_Source_Backup_{0}.zip" -f $timestamp)
$hashPath = $archivePath + '.sha256.txt'
$stagePath = Join-Path $env:TEMP ("PULSE_Source_Backup_Stage_{0}_{1}" -f $projectName, $timestamp)

$excludedDirectoryNames = @(
    '.dart_tool', 'build', '.gradle', '.idea', '.git', '.patch-backups',
    'Pods', 'ephemeral', 'PULSE_Source_Backup_Tool',
    'PULSE_UI_Latest_Mika_Corner_Restore', 'PULSE_UI_Restore_Repair',
    'PULSE_BlueTheme_Localizations_FAB_Fix', 'PULSE_BlueTheme_Localizations_FAB_Fix_v2',
    ($projectName + '-backups'), ($projectName + '-source-backups')
)
$excludedFileExtensions = @('.apk', '.aab', '.ipa', '.dill', '.snapshot', '.log', '.tmp')

$copiedCount = 0
$stageCreated = $false

try {
    New-Item -ItemType Directory -Path $stagePath -Force | Out-Null
    $stageCreated = $true

    # Walk the project manually so excluded cache/build folders are not traversed.
    $pendingDirectories = New-Object 'System.Collections.Generic.Stack[string]'
    $pendingDirectories.Push($resolvedRoot)

    while ($pendingDirectories.Count -gt 0) {
        $currentDirectory = $pendingDirectories.Pop()
        $children = Get-ChildItem -LiteralPath $currentDirectory -Force -ErrorAction Stop

        foreach ($child in $children) {
            $relativePath = $child.FullName.Substring($resolvedRoot.Length).TrimStart([char[]]@('\', '/'))

            if ($child.PSIsContainer) {
                # Do not follow junctions/symlinks; this avoids copying files outside the project.
                if (($child.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) {
                    continue
                }
                if (Test-ExcludedRelativePath -RelativePath $relativePath -ExcludedDirectoryNames $excludedDirectoryNames -ExcludedFileExtensions $excludedFileExtensions) {
                    continue
                }
                $pendingDirectories.Push($child.FullName)
                continue
            }

            if (Test-ExcludedRelativePath -RelativePath $relativePath -ExcludedDirectoryNames $excludedDirectoryNames -ExcludedFileExtensions $excludedFileExtensions) {
                continue
            }

            $destinationPath = Join-Path $stagePath $relativePath
            $destinationParent = Split-Path -Path $destinationPath -Parent
            if (-not (Test-Path -LiteralPath $destinationParent -PathType Container)) {
                New-Item -ItemType Directory -Path $destinationParent -Force | Out-Null
            }
            [System.IO.File]::Copy($child.FullName, $destinationPath, $true)
            $copiedCount++
        }
    }

    if ($copiedCount -eq 0) {
        throw 'Tidak ada file project yang berhasil disalin. Backup dibatalkan.'
    }

    $flutterVersion = 'Flutter version tidak dapat dibaca.'
    try {
        $flutterVersion = (& flutter --version 2>&1 | Out-String).Trim()
    }
    catch {
        $flutterVersion = 'Perintah flutter tidak tersedia saat backup dibuat.'
    }

    $manifest = @(
        'PULSE SOURCE BACKUP',
        '===================',
        ('Project name: ' + $projectName),
        ('Original project path: ' + $resolvedRoot),
        ('Backup created: ' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz')),
        ('Files included: ' + $copiedCount),
        '',
        'Included: source code, assets, tests, Android/platform project files, pubspec.yaml, pubspec.lock, generated source files (including Drift generated files), and project configuration files.',
        'Excluded: build/cache folders (.dart_tool, build, .gradle, Pods, ephemeral), Git metadata, patch-backup folders, this backup tool folder, and compiled outputs/log/temp files.',
        '',
        'Flutter environment:',
        $flutterVersion,
        '',
        'NOTE: Project configuration may contain credentials, API keys, signing files, or service configuration. Keep this archive in a private, secure location.'
    ) -join [Environment]::NewLine

    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText((Join-Path $stagePath 'PULSE_SOURCE_BACKUP_MANIFEST.txt'), $manifest, $utf8NoBom)

    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::CreateFromDirectory(
        $stagePath,
        $archivePath,
        [System.IO.Compression.CompressionLevel]::Optimal,
        $false
    )

    $archive = [System.IO.Compression.ZipFile]::OpenRead($archivePath)
    try {
        $entryCount = $archive.Entries.Count
        if ($entryCount -lt 2) {
            throw 'Validasi ZIP gagal: jumlah file di dalam archive tidak masuk akal.'
        }
    }
    finally {
        $archive.Dispose()
    }

    $hash = (Get-FileHash -LiteralPath $archivePath -Algorithm SHA256).Hash
    [System.IO.File]::WriteAllText($hashPath, ($hash + '  ' + (Split-Path -Leaf $archivePath)), $utf8NoBom)

    $sizeMB = [Math]::Round((Get-Item -LiteralPath $archivePath).Length / 1MB, 2)
    Write-Host ''
    Write-Host 'PULSE SOURCE BACKUP: SUCCESS' -ForegroundColor Green
    Write-Host ('Archive: ' + $archivePath)
    Write-Host ('SHA-256: ' + $hash)
    Write-Host ('Files copied: ' + $copiedCount)
    Write-Host ('ZIP entries: ' + $entryCount)
    Write-Host ('Archive size: ' + $sizeMB + ' MB')
    Write-Host ('Checksum: ' + $hashPath)
    Write-Host ''
    Write-Host 'Simpan ZIP dan file SHA-256 di lokasi privat lain (mis. drive eksternal/cloud pribadi).'
}
catch {
    if (Test-Path -LiteralPath $archivePath) {
        Remove-Item -LiteralPath $archivePath -Force -ErrorAction SilentlyContinue
    }
    if (Test-Path -LiteralPath $hashPath) {
        Remove-Item -LiteralPath $hashPath -Force -ErrorAction SilentlyContinue
    }
    throw
}
finally {
    if ($stageCreated -and (Test-Path -LiteralPath $stagePath)) {
        Remove-Item -LiteralPath $stagePath -Recurse -Force -ErrorAction SilentlyContinue
    }
}
