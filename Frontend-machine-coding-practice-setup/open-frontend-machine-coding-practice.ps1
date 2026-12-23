# Opens the frontend machine coding practice setup:
# - Chrome: Claude AI chat in avadhut.reactdev@gmail.com (Profile 8)
# - VS Code: react-coding-questions
# - VS Code: Frontend-Developer-Interview-Preparation-Matrix
#
# Double-click open-frontend-machine-coding-practice.bat or run this script from PowerShell.

$ErrorActionPreference = "Stop"

$practicePath = "C:\Users\Avadhut\Desktop\git\1_React\react-coding-questions"
$matrixPath = "C:\Users\Avadhut\Desktop\git\1_React\Frontend-Developer-Interview-Preparation-Matrix"
$claudeUrl = "https://claude.ai/chat/065fc854-c32f-4cb6-ab5f-3f9b1d7c1d57"
$vsCodeExe = "$env:LOCALAPPDATA\Programs\Microsoft VS Code\Code.exe"
$chromeExe = "C:\Program Files\Google\Chrome\Application\chrome.exe"

# avadhut.reactdev@gmail.com
$selectedProfile = "Profile 8"

foreach ($folder in @($practicePath, $matrixPath)) {
    if (-not (Test-Path -LiteralPath $folder)) {
        Write-Error "Folder not found: $folder"
    }
}

if (-not (Test-Path -LiteralPath $chromeExe)) {
    Write-Error "Chrome not found at $chromeExe"
}

Start-Process -FilePath $chromeExe -ArgumentList @(
    "--profile-directory=`"$selectedProfile`"",
    $claudeUrl
)
Write-Host "Chrome: $claudeUrl (avadhut.reactdev@gmail.com, $selectedProfile)"

function Open-VsCodeFolder {
    param([string]$Folder)

    if (Test-Path -LiteralPath $vsCodeExe) {
        Start-Process -FilePath $vsCodeExe -ArgumentList "`"$Folder`""
        Write-Host "VS Code: $Folder"
    } elseif (Get-Command code -ErrorAction SilentlyContinue) {
        Start-Process code -ArgumentList "`"$Folder`"" -WindowStyle Hidden
        Write-Host "VS Code: $Folder (code on PATH)"
    } else {
        Write-Error "VS Code not found. Install VS Code or add 'code' to PATH, or install to: $vsCodeExe"
    }
}

Open-VsCodeFolder -Folder $practicePath
Open-VsCodeFolder -Folder $matrixPath
