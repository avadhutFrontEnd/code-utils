@echo off
cd /d "%~dp0"
REM Mastering Next.js 13 with TypeScript (Code with Mosh)
REM Delegates to NextJs13Course.ps1
REM Opens Chrome, course videos/transcripts folders, VS Code Next.js notes, Obsidian, Monosnap, lesson picker (PotPlayer).
REM Usage: double-click NextJs13Course.bat
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0NextJs13Course.ps1" %*
if errorlevel 1 pause
