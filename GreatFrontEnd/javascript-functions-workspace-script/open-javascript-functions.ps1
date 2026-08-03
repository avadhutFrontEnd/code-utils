# Opens GreatFrontend JavaScript Functions practice workflow:
# - Chrome: greatfrontend.com javascript-functions (Anish / Anish Rane = Profile 14)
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

# Anish / Anish Rane (anishrane178@gmail.com)
$selectedProfile = "Profile 14"
$chromeUserDataDir = "$env:LOCALAPPDATA\Google\Chrome\User Data"
$chromeExe = "C:\Program Files\Google\Chrome\Application\chrome.exe"

# --- Validate paths ---
if (-not (Test-Path -LiteralPath $javascriptNotesWorkspace)) {
    Write-Warning "JavaScript workspace not found: $javascriptNotesWorkspace"
}

# --- Cursor: JavaScript notes folder ---
$cursorExe = "$env:LOCALAPPDATA\Programs\cursor\Cursor.exe"
if (Get-Command cursor -ErrorAction SilentlyContinue) {
    Start-Process cursor -ArgumentList @("-n", "--", $javascriptNotesWorkspace)
    Write-Host "Cursor: JavaScript notes workspace (PATH)"
} elseif (Test-Path -LiteralPath $cursorExe) {
    Start-Process -FilePath $cursorExe -ArgumentList @("-n", "--", $javascriptNotesWorkspace)
    Write-Host "Cursor: JavaScript notes workspace ($cursorExe)"
} else {
    Write-Host "Cursor not found. Install Cursor and add 'cursor' to PATH, or: $cursorExe"
}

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

Open-ChromeWithProfile -ProfileName $selectedProfile -Urls @($greatFrontendUrl)
Write-Host "Chrome: $greatFrontendUrl (profile: $selectedProfile = Anish / Anish Rane)"

Set-Location $originalLocation
Write-Host "Done. PowerShell cwd: $originalLocation"
