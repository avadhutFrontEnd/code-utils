# Fast prioritized storage report — uses prior report hotspots
# Skips full Users/Windows/Desktop tree scans (those made the original slow)

$ErrorActionPreference = 'SilentlyContinue'
$outputFile = Join-Path $PSScriptRoot 'storage_report.md'
$sw = [System.Diagnostics.Stopwatch]::StartNew()
$script:Fso = New-Object -ComObject Scripting.FileSystemObject

function Get-FolderSizeBytes {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { return 0L }
    try {
        $item = Get-Item -LiteralPath $Path -Force
        if (-not $item.PSIsContainer) { return [int64]$item.Length }
        return [int64]$script:Fso.GetFolder($Path).Size
    } catch {
        # Fallback: sum files only (no deep recurse into every subdir via GCI Measure)
        try {
            $sum = 0L
            foreach ($f in [System.IO.Directory]::EnumerateFiles($Path, '*', [System.IO.SearchOption]::AllDirectories)) {
                try { $sum += (New-Object System.IO.FileInfo $f).Length } catch {}
            }
            return $sum
        } catch { return 0L }
    }
}

function Format-GB([int64]$b) { [math]::Round($b / 1GB, 2) }

Write-Host "Fast prioritized scan..." -ForegroundColor Cyan

$report = @"
# Storage Analysis Report (Fast Prioritized)
**Generated on:** $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
**Computer:** $env:COMPUTERNAME
**Mode:** Fast — prior report hotspots first; skipped full Users/Windows/file-type scans

---

## Disk Overview

"@

foreach ($drive in (Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Used -gt 0 })) {
    $usedGB = [math]::Round($drive.Used / 1GB, 2)
    $freeGB = [math]::Round($drive.Free / 1GB, 2)
    $totalGB = [math]::Round(($drive.Used + $drive.Free) / 1GB, 2)
    $pct = [math]::Round(($drive.Used / ($drive.Used + $drive.Free)) * 100, 1)
    $status = if ($pct -gt 90) { 'Critical' } elseif ($pct -gt 80) { 'Warning' } else { 'Good' }
    $report += @"

### Drive $($drive.Name):
- **Total Size:** $totalGB GB
- **Used Space:** $usedGB GB ($pct%)
- **Free Space:** $freeGB GB
- **Status:** $status

"@
}

$user = $env:USERPROFILE

# Medium/small known consumers from prior report (skip giant aggregates)
$priority = @(
    "$user\Downloads",
    "$user\Documents",
    "$user\Pictures",
    "$user\Videos",
    "$user\AppData\Local\Temp",
    "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Cache",
    "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Cache",
    'C:\Windows\Installer',
    'C:\Windows\SoftwareDistribution',
    'C:\Windows\Temp',
    'C:\Python312',
    'C:\Python313',
    'C:\Drivers',
    'C:\data',
    'C:\tools',
    'C:\docker-data'
)

$report += @"

---

## Priority paths (from previous report)

| # | Path | Size (GB) |
|---|------|-----------|
"@

$i = 1
foreach ($p in $priority) {
    Write-Host "  [$i/$($priority.Count)] $p" -ForegroundColor Yellow
    $bytes = Get-FolderSizeBytes $p
    $report += "`n| $i | ``$p`` | $(Format-GB $bytes) |"
    $i++
}

# Desktop was ~195 GB — size children only (actionable + much faster)
Write-Host "Desktop children (prior #1 hotspot)..." -ForegroundColor Yellow
$desk = "$user\Desktop"
$report += @"


---

## Desktop breakdown (was ~195 GB — top-level only)

| # | Name | Size (GB) |
|---|------|-----------|
"@

$deskItems = [System.Collections.Generic.List[object]]::new()
if (Test-Path -LiteralPath $desk) {
    $children = @(Get-ChildItem -LiteralPath $desk -Force)
    $n = $children.Count
    $c = 0
    foreach ($item in $children) {
        $c++
        Write-Host "  Desktop [$c/$n] $($item.Name)" -ForegroundColor Gray
        if ($item.PSIsContainer) {
            $bytes = Get-FolderSizeBytes $item.FullName
        } else {
            $bytes = [int64]$item.Length
        }
        $deskItems.Add([PSCustomObject]@{ Name = $item.Name; Path = $item.FullName; Bytes = $bytes })
    }
}
$deskTotal = ($deskItems | Measure-Object Bytes -Sum).Sum
$report += "`n**Desktop total (sum of children):** $(Format-GB $deskTotal) GB`n"
$k = 1
$deskItems | Sort-Object Bytes -Descending | Select-Object -First 30 | ForEach-Object {
    $report += "`n| $k | ``$($_.Name)`` | $(Format-GB $_.Bytes) |"
    $k++
}

# AppData Local top folders (often large, skipped full Users scan)
Write-Host "AppData\Local top folders..." -ForegroundColor Yellow
$local = "$user\AppData\Local"
$report += @"


---

## AppData\Local top folders

| # | Name | Size (GB) |
|---|------|-----------|
"@
$appItems = [System.Collections.Generic.List[object]]::new()
if (Test-Path $local) {
    foreach ($item in (Get-ChildItem -LiteralPath $local -Directory -Force | Select-Object -First 40)) {
        Write-Host "  AppData\$($item.Name)" -ForegroundColor Gray
        $bytes = Get-FolderSizeBytes $item.FullName
        $appItems.Add([PSCustomObject]@{ Name = $item.Name; Bytes = $bytes })
    }
}
$k = 1
$appItems | Sort-Object Bytes -Descending | Select-Object -First 15 | ForEach-Object {
    $report += "`n| $k | ``$($_.Name)`` | $(Format-GB $_.Bytes) |"
    $k++
}

# Registry programs
$report += @"


---

## Top installed programs (registry estimate)

| # | Program | Size (MB) |
|---|---------|-----------|
"@
$programs = @()
foreach ($reg in @(
    'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
    'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
)) {
    Get-ItemProperty $reg |
        Where-Object { $_.DisplayName -and $_.EstimatedSize } |
        ForEach-Object {
            $programs += [PSCustomObject]@{ Name = $_.DisplayName; SizeMB = [math]::Round($_.EstimatedSize / 1024, 2) }
        }
}
$n = 1
$programs | Sort-Object SizeMB -Descending | Select-Object -First 10 | ForEach-Object {
    $report += "`n| $n | $($_.Name) | $($_.SizeMB) |"
    $n++
}

$sw.Stop()
$report += @"


---

## What was skipped for speed
- Full recursive scan of ``C:\Users``, ``C:\Windows``, ``C:\Program Files``
- Full file-type distribution across all Users
- Previous report already showed those aggregates (Users ~234 GB, Windows ~28 GB, Program Files ~24 GB)

**Elapsed:** $($sw.Elapsed.ToString())
**Generated by:** storage_analyzer_fast.ps1
"@

$report | Out-File -FilePath $outputFile -Encoding UTF8
Write-Host "`nDone in $($sw.Elapsed). Saved: $outputFile" -ForegroundColor Green
Start-Process notepad.exe $outputFile
