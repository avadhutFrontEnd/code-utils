# Java (Code with Mosh) workspace: pick Part 1 / 2 / 3, then Chrome, Explorer, Cursor (Java notes), Obsidian, Monosnap, lesson picker (PotPlayer).
# Optional: -Topic 1|2|3 (non-interactive). Explorer opens subtitles folder when SubtitlesDir exists.

param(
    [ValidateSet("1", "2", "3")]
    [string]$Topic
)

# Store original location
$originalLocation = Get-Location

$courseBase = "C:\Users\Avadhut\Desktop\Courses\code with mosh\0) Java"

# Per-part: local course folder, subtitles folder, Code with Mosh course page.
$partPaths = @{
    "1" = @{
        CourseDir       = Join-Path $courseBase "Ultimate Java Part 1 Fundamentals"
        SubtitlesDir    = Join-Path $courseBase "Ultimate Java Part 1 Fundamentals\Subtitles\Part 1"
        CodeWithMoshUrl = "https://codewithmosh.com/p/ultimate-java-part-1"
    }
    "2" = @{
        CourseDir       = Join-Path $courseBase "Ultimate Java Part 2 Object oriented Programming"
        SubtitlesDir    = Join-Path $courseBase "Ultimate Java Part 2 Object oriented Programming\Ultimate Java Part 2 Object-oriented Programming\Subtitles Part 2 Java"
        CodeWithMoshUrl = "https://codewithmosh.com/p/ultimate-java-part-2"
    }
    "3" = @{
        CourseDir       = Join-Path $courseBase "Ultimate Java Part 3 Advanced Topics"
        SubtitlesDir    = Join-Path $courseBase "Ultimate Java Part 3 Advanced Topics\Ultimate Java Part 3 Advanced Topics\Subtitles Java Part 3"
        CodeWithMoshUrl = "https://codewithmosh.com/p/ultimate-java-part-3"
    }
}

Write-Host ""
Write-Host "Java - Code with Mosh workspace"
if ($Topic) {
    $choice = $Topic
    Write-Host "Part (non-interactive): $choice"
} else {
    Write-Host "Which part? 1 = Fundamentals, 2 = Object-oriented Programming, 3 = Advanced Topics"
    $choice = Read-Host "Enter 1, 2, or 3"
    while ($choice -notin @("1", "2", "3")) {
        Write-Host "Invalid choice. Use 1, 2, or 3."
        $choice = Read-Host "Enter 1, 2, or 3"
    }
}

$t = $partPaths[$choice]
$courseDir = $t.CourseDir
$moshCourseUrl = $t.CodeWithMoshUrl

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

# URLs to open (Code with Mosh tab matches selected part)
$urls = @(
    "https://chatgpt.com/c/689b1972-eaf0-8324-acc1-c9877cc9d05e",
    $moshCourseUrl,
    "https://chat.chintandev.in/chintan/channels/my-private-code-files"
    ,"https://github.com/avadhutFrontEnd/java"
    ,"https://drive.google.com/drive/folders/1AGeQqUjCzgAoYTHiN5OtHZ-do9-e29CW"
    ,"https://grok.com/c/1e89a85b-ca39-4a83-bd8e-71c3e0ec1d8c?rid=b1636d41-7ef1-4786-a35e-acec18df2d08"
    ,"https://claude.ai/new"
)

# Step 1: Open Chrome with Profile 4 and specified URLs
Open-ChromeWithProfile -Profile $selectedProfile -Urls $urls
Write-Host "Chrome launched with profile: $selectedProfile (Mosh: part $choice)"

# Step 2: Open both directories in File Explorer
# Fixed: Use explorer.exe with quoted paths for spaces
if (Test-Path -LiteralPath $courseDir) {
    Start-Process "explorer.exe" -ArgumentList "`"$courseDir`""
    Write-Host "Explorer: course folder"
} else {
    Write-Host "Skipped Explorer for missing course folder."
}

if ($t.SubtitlesDir -and (Test-Path -LiteralPath $t.SubtitlesDir)) {
    Start-Process "explorer.exe" -ArgumentList "`"$($t.SubtitlesDir)`""
    Write-Host "Explorer: subtitles folder"
}

$projectPath = "C:\Users\Avadhut\Desktop\git\8. Java Spring Boot\java"
Start-Process "explorer.exe" -ArgumentList "`"$projectPath`""
Write-Host "Explorer: project folder"
# Write-Host "File Explorer opened for both course and project directories"

# Open Java Code With Mosh notes in Cursor (nested under 0. Java; sibling of Java Code With Harry)
$cursorJavaNotesPath = "C:\Users\Avadhut\Desktop\OfficeDataGDriveSync\Obsidean\Avadhut Notes FolderSync\Avadhut Notes Google Drive\1. Web Development\0. Java\Java Code With Mosh"
$cursorExe = "$env:LOCALAPPDATA\Programs\cursor\Cursor.exe"
if (-not (Test-Path -LiteralPath $cursorJavaNotesPath)) {
    Write-Warning "Cursor workspace path not found: $cursorJavaNotesPath"
}
if (Get-Command cursor -ErrorAction SilentlyContinue) {
    Start-Process cursor -ArgumentList "`"$cursorJavaNotesPath`""
    Write-Host "Cursor: Java notes (cursor on PATH)"
} elseif (Test-Path -LiteralPath $cursorExe) {
    Start-Process -FilePath $cursorExe -ArgumentList "`"$cursorJavaNotesPath`""
    Write-Host "Cursor: Java notes ($cursorExe)"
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


# Get the list of .mp4 files in the directory
$videos = @()
if (Test-Path -LiteralPath $courseDir) {
    $videos = @(Get-ChildItem -Path $courseDir -Filter *.mp4 | Sort-Object Name)
}

# List the files with numbering
Write-Host "Available video files:`n"
if ($videos.Count -eq 0) {
    Write-Host "(No .mp4 files in course folder, or folder missing.)"
} else {
    for ($i = 0; $i -lt $videos.Length; $i++) {
        Write-Host "$($i + 1). $($videos[$i].Name)"
    }
}

# Prompt user to enter the lesson number
$lessonIndex = [int](Read-Host "Enter the lesson number you want to open (e.g., 1 for the first video)")

# Validate input and play the video if valid (fixed validation logic)
if ($lessonIndex -ge 1 -and $lessonIndex -le $videos.Length) {
    $selectedVideo = $videos[$lessonIndex - 1].FullName
    Write-Host "Playing video: $selectedVideo"
    # Path to PotPlayer, update if necessary
    $potPlayerPath = "C:\Program Files\DAUM\PotPlayer\PotPlayerMini64.exe"
    if (Test-Path $potPlayerPath) {
        # Fixed: Wrap path in quotes and use Start-Process with -FilePath and -ArgumentList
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
