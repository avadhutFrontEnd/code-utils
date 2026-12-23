# Spring Boot Part 2 — Mastering REST API Development (Code with Mosh)
# Workspace launcher: Chrome, Explorer, Cursor (Spring Boot notes), Obsidian, Monosnap, lesson picker (PotPlayer).

# Store original location
$originalLocation = Get-Location

$courseBase = "C:\Users\Avadhut\Desktop\Courses\code with mosh\10) Java Spring Boot"
$courseDir = Join-Path $courseBase "CodeWithMosh - Spring Boot Mastering REST API Development (2025-4)"
$moshCourseUrl = "https://codewithmosh.com/p/spring-boot-building-apis"

$projectPath = "C:\Users\Avadhut\Desktop\git\8. Java Spring Boot\Spring Boot Part 2"
$cursorSpringBootNotesPath = "C:\Users\Avadhut\Desktop\OfficeDataGDriveSync\Obsidean\Avadhut Notes FolderSync\Avadhut Notes Google Drive\1. Web Development\10. Java Spring Boot"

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

# Directly set the profile to "Profile 4"
$selectedProfile = "Profile 4"

# URLs to open
$urls = @(
    "https://chatgpt.com/c/683b2d51-8954-8006-bc1c-d52db848f83b",
    $moshCourseUrl,
    "https://chat.chintandev.in/chintan/channels/my-private-code-files",
    "https://github.com/avadhutFrontEnd"
)

# Step 1: Open Chrome with Profile 4 and specified URLs
Open-ChromeWithProfile -Profile $selectedProfile -Urls $urls
Write-Host "Chrome launched with profile: $selectedProfile"

# Step 2: Open directories in File Explorer
if (Test-Path -LiteralPath $courseDir) {
    Start-Process "explorer.exe" -ArgumentList "`"$courseDir`""
    Write-Host "Explorer: course folder (REST API Part 2)"
} else {
    Write-Host "Skipped Explorer for missing course folder."
}

if (Test-Path -LiteralPath $projectPath) {
    Start-Process "explorer.exe" -ArgumentList "`"$projectPath`""
    Write-Host "Explorer: Spring Boot Part 2 project"
} else {
    $projectRoot = "C:\Users\Avadhut\Desktop\git\8. Java Spring Boot"
    if (Test-Path -LiteralPath $projectRoot) {
        Start-Process "explorer.exe" -ArgumentList "`"$projectRoot`""
        Write-Host "Explorer: project root (Part 2 path not found)"
    }
}

# Step 3: Open Spring Boot notes workspace in Cursor
$cursorExe = "$env:LOCALAPPDATA\Programs\cursor\Cursor.exe"
if (-not (Test-Path -LiteralPath $cursorSpringBootNotesPath)) {
    Write-Warning "Cursor workspace path not found: $cursorSpringBootNotesPath"
}
if (Get-Command cursor -ErrorAction SilentlyContinue) {
    Start-Process cursor -ArgumentList "`"$cursorSpringBootNotesPath`""
    Write-Host "Cursor: Spring Boot notes (cursor on PATH)"
} elseif (Test-Path -LiteralPath $cursorExe) {
    Start-Process -FilePath $cursorExe -ArgumentList "`"$cursorSpringBootNotesPath`""
    Write-Host "Cursor: Spring Boot notes ($cursorExe)"
} else {
    Write-Host "Cursor not found. Install Cursor and add 'cursor' to PATH, or install to: $cursorExe"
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

# Get the list of .mp4 files (recursive — videos may live in section subfolders)
$videos = @()
if (Test-Path -LiteralPath $courseDir) {
    $videos = @(Get-ChildItem -Path $courseDir -Filter *.mp4 -Recurse -ErrorAction SilentlyContinue |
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
