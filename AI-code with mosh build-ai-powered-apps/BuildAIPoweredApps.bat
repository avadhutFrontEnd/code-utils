@echo off
cd /d "%~dp0"
REM Build AI-Powered Apps - An AI Course for Developers (Code with Mosh)
REM Delegates to BuildAIPoweredApps.ps1
REM Opens Chrome, course videos/transcripts/PDF/repo folders, VS Code (Claude Code) AI notes, Obsidian, Monosnap, lesson picker (PotPlayer).
REM Usage: double-click BuildAIPoweredApps.bat
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0BuildAIPoweredApps.ps1" %*
if errorlevel 1 pause
