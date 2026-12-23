# Opens GreatFrontend JavaScript Functions practice workflow:
# - Chrome: javascript-functions list, plus the interview playbook in a second tab
#   (Anish / Anish Rane = Profile 14)
# - Cursor: JavaScript notes folder
# - Obsidian
#
# Double-click open-javascript-functions.bat or run this script from PowerShell.

$originalLocation = Get-Location

# --- Paths (edit if your machine differs) ---
$javascriptNotesWorkspace =
    "C:\Users\Avadhut\Desktop\OfficeDataGDriveSync\Obsidean\Avadhut Notes FolderSync\Avadhut Notes Google Drive\1. Web Development\3. JavaScript"

$greatFrontendUrl =
    "https://www.greatfrontend.com/questions/formats/javascript-functions"
$playbookUrl =
    "https://www.greatfrontend.com/front-end-interview-playbook/javascript"

# Anish / Anish Rane (anishrane178@gmail.com)
$selectedProfile = "Profile 14"
$chromeUserDataDir = "$env:LOCALAPPDATA\Google\Chrome\User Data"
$chromeExe = "C:\Program Files\Google\Chrome\Application\chrome.exe"

# --- Validate paths ---
if (-not (Test-Path -LiteralPath $javascriptNotesWorkspace)) {
    Write-Warning "JavaScript workspace not found: $javascriptNotesWorkspace"
}

# --- Cursor: JavaScript notes folder ---
# Path has spaces — must be one argument.
# Also: Cursor was restoring empty/"Agents" windows + other folders (e.g. Scripts),
# so the launcher opened the correct folder AND an old wrong window. Fix = clear
# empty restore entries, pin restore to this folder only, restart Cursor once.
function Get-CursorFolderUri {
    param([string]$Path)
    $normalized = $Path -replace '\\', '/'
    if ($normalized -match '^([A-Za-z]):(.*)$') {
        $drive = $Matches[1].ToLowerInvariant()
        $rest = $Matches[2] -replace ' ', '%20'
        return "file:///${drive}%3A$rest"
    }
    return ([Uri]$Path).AbsoluteUri
}

function Clear-CursorRestoreToFolder {
    param([string]$FolderPath)
    $storagePath = Join-Path $env:APPDATA 'Cursor\User\globalStorage\storage.json'
    if (-not (Test-Path -LiteralPath $storagePath)) { return }

    $folderUri = Get-CursorFolderUri -Path $FolderPath
    $raw = [System.IO.File]::ReadAllText($storagePath)
    $raw = [regex]::Replace($raw, '(?s)"emptyWindows"\s*:\s*\[.*?\]', '"emptyWindows": []')
    $foldersJson = @"
"folders": [
            {
                "folderUri": "$folderUri"
            }
        ]
"@
    $raw = [regex]::Replace($raw, '(?s)"folders"\s*:\s*\[.*?\]', $foldersJson.Trim())
    [System.IO.File]::WriteAllText($storagePath, $raw)
    Write-Host "Cursor restore: only this folder (cleared empty/wrong windows)"
}

function Open-CursorFolderOnce {
    param([string]$FolderPath)

    if (-not (Test-Path -LiteralPath $FolderPath)) {
        Write-Warning "Folder not found: $FolderPath"
        return
    }

    $running = @(Get-Process -Name 'Cursor' -ErrorAction SilentlyContinue)
    if ($running.Count -gt 0) {
        Write-Host "Closing existing Cursor windows so only the notes folder opens..."
        $running | Stop-Process -Force
        Start-Sleep -Milliseconds 1200
    }

    Clear-CursorRestoreToFolder -FolderPath $FolderPath

    # Prefer Program Files install (matches `cursor` CLI). Quote path as one arg.
    $cursorExeCandidates = @(
        'C:\Program Files\cursor\Cursor.exe',
        "$env:LOCALAPPDATA\Programs\cursor\Cursor.exe"
    )
    $cursorExe = $cursorExeCandidates | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1

    if ($cursorExe) {
        Start-Process -FilePath $cursorExe -ArgumentList "`"$FolderPath`""
        Write-Host "Cursor: $FolderPath"
    } elseif (Get-Command cursor -ErrorAction SilentlyContinue) {
        # Node-bat style: cmd preserves quoting better than Start-Process on cursor.cmd
        Start-Process -FilePath $env:ComSpec -ArgumentList "/c", "cursor -- `"$FolderPath`"" -WindowStyle Hidden
        Write-Host "Cursor: $FolderPath (CLI)"
    } else {
        Write-Host "Cursor not found. Install Cursor or add 'cursor' to PATH."
    }
}

Open-CursorFolderOnce -FolderPath $javascriptNotesWorkspace


# --- Obsidian ---
$obsidianPath = "$env:LOCALAPPDATA\Obsidian\Obsidian.exe"
if (Test-Path -LiteralPath $obsidianPath) {
    Start-Process -FilePath $obsidianPath
    Write-Host "Obsidian launched."
} else {
    Write-Host "Obsidian not found at $obsidianPath - update if installed elsewhere."
}

# --- Chrome: Anish profile + GreatFrontend URL ---
function Open-ChromeWithProfile {
    param (
        [string]$ProfileName,
        [string[]]$Urls
    )
    if (-not (Test-Path -LiteralPath $chromeExe)) {
        Write-Warning "Chrome not found at $chromeExe"
        return
    }
    $chromeArgs = @(
        "--user-data-dir=`"$chromeUserDataDir`"",
        "--profile-directory=`"$ProfileName`""
    ) + $Urls
    Start-Process $chromeExe -ArgumentList $chromeArgs
}

Open-ChromeWithProfile -ProfileName $selectedProfile -Urls @($greatFrontendUrl, $playbookUrl)
Write-Host "Chrome: $greatFrontendUrl (profile: $selectedProfile = Anish / Anish Rane)"
Write-Host "Chrome tab: $playbookUrl"

Set-Location $originalLocation
Write-Host "Done. PowerShell cwd: $originalLocation"
