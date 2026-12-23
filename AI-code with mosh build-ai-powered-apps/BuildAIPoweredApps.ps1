# Build AI-Powered Apps - An AI Course for Developers (Code with Mosh)
# Workspace launcher: Chrome, Explorer (videos, transcripts, PDFs, Mosh repo), VS Code + Claude Code (AI notes),
# Obsidian, Monosnap, lesson picker (PotPlayer).
#
# This file is kept ASCII-only on purpose: the course folders contain an en dash, which Windows
# PowerShell 5.1 misreads in a .ps1 saved without a BOM. Those folders are found by wildcard instead.

# Store original location
$originalLocation = Get-Location

$moshCoursesRoot = "C:\Users\Avadhut\Desktop\Courses\code with mosh"
$moshCourseUrl = "https://codewithmosh.com/p/build-ai-powered-apps"
$moshRepoUrl = "https://github.com/mosh-hamedani/ai-powered-apps-course"

$aiNotesPath = "C:\Users\Avadhut\Desktop\OfficeDataGDriveSync\Obsidean\Avadhut Notes FolderSync\Avadhut Notes Google Drive\5. AI"

# Resolve "17. Build AI-Powered Apps - An AI Course for Developers" (real name has an en dash)
$courseBase = Get-ChildItem -LiteralPath $moshCoursesRoot -Directory -Filter "17. Build AI-Powered Apps*" -ErrorAction SilentlyContinue |
    Select-Object -First 1 -ExpandProperty FullName

# Mosh's finished repo (one commit per lesson) - cloned into the git folder
$repoPath = "C:\Users\Avadhut\Desktop\git\ai-powered-apps-course"

$courseDir = $null
if ($courseBase) {
    # Videos live in "Build AI-Powered Apps - An AI Course for Developers (1)"
    $courseDir = Get-ChildItem -LiteralPath $courseBase -Directory -Filter "Build AI-Powered Apps*" -ErrorAction SilentlyContinue |
        Select-Object -First 1 -ExpandProperty FullName
} else {
    Write-Warning "Course folder not found under: $moshCoursesRoot (expected '17. Build AI-Powered Apps ...')"
}

if (-not $courseDir) {
    Write-Warning "Video folder not found (expected 'Build AI-Powered Apps ... (1)' inside the course folder)."
}

$transcriptsPath = if ($courseDir) { Join-Path $courseDir "transcripts" } else { $null }
$pdfPath = if ($courseDir) { Join-Path $courseDir "PDF" } else { $null }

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
    $moshRepoUrl,
    "https://github.com/avadhutFrontEnd"
)

# Step 1: Open Chrome with Profile 4 and specified URLs
Open-ChromeWithProfile -Profile $selectedProfile -Urls $urls
Write-Host "Chrome launched with profile: $selectedProfile"

# Step 2: Open directories in File Explorer
Open-ExplorerFolder -Path $courseDir -Label "course videos"
Open-ExplorerFolder -Path $transcriptsPath -Label "Whisper transcripts"
Open-ExplorerFolder -Path $pdfPath -Label "course PDFs"
if (Test-Path -LiteralPath $repoPath) {
    Open-ExplorerFolder -Path $repoPath -Label "Mosh finished repo (ai-powered-apps-course)"
} else {
    Write-Host "Mosh repo not cloned. To get it: git clone $moshRepoUrl `"$repoPath`""
}

# Step 3: Open AI notes workspace in VS Code (Claude Code extension).
# Claude Code keeps session history per folder, so opening exactly "5. AI" shows the
# earlier note-formatting sessions in the Claude Code panel (past conversations).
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

# Get the list of .mp4 files. Names look like "28.-2.1-Building-the-Chat-Api-507k.mp4":
# the leading number is the global lesson order, so sort on it numerically.
$videos = @()
if ($courseDir) {
    $videos = @(Get-ChildItem -LiteralPath $courseDir -Filter *.mp4 -Recurse -ErrorAction SilentlyContinue |
        Sort-Object { [int]($_.BaseName -replace '^(\d+).*', '$1') }, FullName)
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
