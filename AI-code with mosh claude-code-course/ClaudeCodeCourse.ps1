# Claude Code for Professional Developers (Code with Mosh)
# Workspace launcher: Chrome, Explorer (videos, transcripts, expense tracker, helpdesk repo),
# VS Code + Claude Code (AI notes), Obsidian, Monosnap, lesson picker (PotPlayer).

# Store original location
$originalLocation = Get-Location

$courseDir = "C:\Users\Avadhut\Desktop\Courses\code with mosh\18. Claude Code for Professional Developers\Code With Mosh - Claude Code for Professional Developers"
$transcriptsPath = Join-Path $courseDir "transcripts"
$moshCourseUrl = "https://codewithmosh.com/p/claude-code"

# Mosh's repos: expense tracker (section 2 playground) and helpdesk (sections 3-9, one commit per lesson)
$expenseTrackerPath = "C:\Users\Avadhut\Desktop\git\expense-tracker-starter"
$expenseTrackerUrl = "https://github.com/mosh-hamedani/expense-tracker-starter"
$helpdeskPath = "C:\Users\Avadhut\Desktop\git\helpdesk"
$helpdeskUrl = "https://github.com/mosh-hamedani/helpdesk"

# Same VS Code workspace as the AI course: Claude Code keeps session history per folder,
# so opening exactly "5. AI" shows the earlier note-formatting sessions.
$aiNotesPath = "C:\Users\Avadhut\Desktop\OfficeDataGDriveSync\Obsidean\Avadhut Notes FolderSync\Avadhut Notes Google Drive\5. AI"

if (-not (Test-Path -LiteralPath $courseDir)) {
    Write-Warning "Course folder not found (create or fix path): $courseDir"
}

# Function to open Chrome with a specific profile and URLs
function Open-ChromeWithProfile {
    param (
        [string]$Profile,
        [string[]]$Urls
    )
    $chromeExe = "C:\Program Files\Google\Chrome\Application\chrome.exe"
    if (-not (Test-Path -LiteralPath $chromeExe)) {
        Write-Warning "Chrome not found at $chromeExe"
        return
    }
    $args = @("--profile-directory=`"$Profile`"") + $Urls
    Start-Process $chromeExe -ArgumentList $args
}

function Open-ExplorerFolder {
    param(
        [string]$Path,
        [string]$Label
    )
    if (-not $Path -or -not (Test-Path -LiteralPath $Path)) {
        Write-Host "Skipped Explorer for missing folder: $Label"
        return
    }
    Start-Process "explorer.exe" -ArgumentList "`"$Path`""
    Write-Host "Explorer: $Label"
}

# Directly set the profile to "Profile 4"
$selectedProfile = "Profile 4"

# URLs to open
$urls = @(
    "https://claude.ai/new",
    $moshCourseUrl,
    $helpdeskUrl,
    "https://github.com/avadhutFrontEnd"
)

# Step 1: Open Chrome with Profile 4 and specified URLs
Open-ChromeWithProfile -Profile $selectedProfile -Urls $urls
Write-Host "Chrome launched with profile: $selectedProfile"

# Step 2: Open directories in File Explorer
Open-ExplorerFolder -Path $courseDir -Label "course videos"
Open-ExplorerFolder -Path $transcriptsPath -Label "Whisper transcripts"

if (Test-Path -LiteralPath $expenseTrackerPath) {
    Open-ExplorerFolder -Path $expenseTrackerPath -Label "expense tracker (section 2)"
} else {
    Write-Host "Expense tracker not cloned. To get it: git clone $expenseTrackerUrl `"$expenseTrackerPath`""
}

if (Test-Path -LiteralPath $helpdeskPath) {
    Open-ExplorerFolder -Path $helpdeskPath -Label "helpdesk repo (sections 3-9)"
} else {
    Write-Host "Helpdesk repo not cloned. To get it: git clone $helpdeskUrl `"$helpdeskPath`""
}

# Step 3: Open AI notes workspace in VS Code (Claude Code extension)
$vsCodeExe = "$env:LOCALAPPDATA\Programs\Microsoft VS Code\Code.exe"
if (-not (Test-Path -LiteralPath $aiNotesPath)) {
    Write-Warning "VS Code workspace path not found: $aiNotesPath"
}
if (Test-Path -LiteralPath $vsCodeExe) {
    Start-Process -FilePath $vsCodeExe -ArgumentList "`"$aiNotesPath`""
    Write-Host "VS Code: AI notes ($vsCodeExe)"
} elseif (Get-Command code -ErrorAction SilentlyContinue) {
    Start-Process code -ArgumentList "`"$aiNotesPath`"" -WindowStyle Hidden
    Write-Host "VS Code: AI notes (code on PATH)"
} else {
    Write-Host "VS Code not found. Install VS Code or add 'code' to PATH, or install to: $vsCodeExe"
}

# Step 4: Open Obsidian and MonoSnap
$obsidianPath = "C:\Users\Avadhut\AppData\Local\Obsidian\Obsidian.exe"
$monosnapPath = "C:\Users\Avadhut\AppData\Local\Monosnap\Monosnap.exe"

if (Test-Path $obsidianPath) {
    Start-Process $obsidianPath
    Write-Host "Obsidian launched successfully"
} else {
    Write-Host "Obsidian not found at $obsidianPath. Please update the path."
}

if (Test-Path $monosnapPath) {
    Start-Process $monosnapPath
    Write-Host "MonoSnap launched successfully"
} else {
    Write-Host "MonoSnap not found at $monosnapPath. Please update the path."
}

# Get the list of .mp4 files. They live in section subfolders and are named like
# "9.10- Claude Code GitHub Actions 462K.mp4", so sort by section, then lesson number.
$videos = @()
if (Test-Path -LiteralPath $courseDir) {
    $videos = @(Get-ChildItem -LiteralPath $courseDir -Filter *.mp4 -Recurse -ErrorAction SilentlyContinue |
        Sort-Object `
            @{ Expression = { if ($_.BaseName -match '^(\d+)\.(\d+)') { [int]$Matches[1] } else { 999 } } },
            @{ Expression = { if ($_.BaseName -match '^(\d+)\.(\d+)') { [int]$Matches[2] } else { 999 } } },
            FullName)
}

# List the files with numbering
Write-Host ""
Write-Host "Available video files:`n"
if ($videos.Count -eq 0) {
    Write-Host "(No .mp4 files in course folder, or folder missing.)"
} else {
    for ($i = 0; $i -lt $videos.Length; $i++) {
        Write-Host "$($i + 1). $($videos[$i].FullName.Replace($courseDir + '\', ''))"
    }
}

# Prompt user to enter the lesson number
$lessonIndex = [int](Read-Host "Enter the lesson number you want to open (e.g., 1 for the first video)")

# Validate input and play the video if valid
if ($lessonIndex -ge 1 -and $lessonIndex -le $videos.Length) {
    $selectedVideo = $videos[$lessonIndex - 1].FullName
    Write-Host "Playing video: $selectedVideo"
    $potPlayerPath = "C:\Program Files\DAUM\PotPlayer\PotPlayerMini64.exe"
    if (Test-Path $potPlayerPath) {
        Start-Process -FilePath $potPlayerPath -ArgumentList "`"$selectedVideo`""
    } else {
        Write-Host "PotPlayer not found at $potPlayerPath. Please update the path."
    }
} else {
    if ($videos.Count -gt 0) {
        Write-Host "Invalid selection. Please enter a number between 1 and $($videos.Length)."
    }
}

# Return to original location
Set-Location $originalLocation
Write-Host "Script completed. PowerShell location restored to: $originalLocation"
