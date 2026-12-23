# Opens the frontend machine coding practice folder in VS Code:
# C:\Users\Avadhut\Desktop\git\1_React\react-coding-questions
#
# Double-click open-frontend-machine-coding-practice.bat or run this script from PowerShell.

$ErrorActionPreference = "Stop"

$practicePath = "C:\Users\Avadhut\Desktop\git\1_React\react-coding-questions"
$vsCodeExe = "$env:LOCALAPPDATA\Programs\Microsoft VS Code\Code.exe"

if (-not (Test-Path -LiteralPath $practicePath)) {
    Write-Error "Practice folder not found: $practicePath"
}

if (Test-Path -LiteralPath $vsCodeExe) {
    Start-Process -FilePath $vsCodeExe -ArgumentList "`"$practicePath`""
    Write-Host "VS Code: $practicePath"
} elseif (Get-Command code -ErrorAction SilentlyContinue) {
    Start-Process code -ArgumentList "`"$practicePath`"" -WindowStyle Hidden
    Write-Host "VS Code: $practicePath (code on PATH)"
} else {
    Write-Error "VS Code not found. Install VS Code or add 'code' to PATH, or install to: $vsCodeExe"
}
