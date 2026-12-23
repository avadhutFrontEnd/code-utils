@echo off
cd /d "%~dp0"
REM Next.js Projects - Build an Issue Tracker (Code with Mosh)
REM Delegates to NextJsIssueTracker.ps1
REM Opens Chrome, course videos/transcripts folders, VS Code Next.js notes, Obsidian, Monosnap, lesson picker (PotPlayer).
REM Usage: double-click NextJsIssueTracker.bat
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0NextJsIssueTracker.ps1" %*
if errorlevel 1 pause
