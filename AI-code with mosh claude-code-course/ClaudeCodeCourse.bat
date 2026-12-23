@echo off
cd /d "%~dp0"
REM Claude Code for Professional Developers (Code with Mosh)
REM Delegates to ClaudeCodeCourse.ps1
REM Opens Chrome, course videos/transcripts/expense-tracker/helpdesk folders, VS Code (Claude Code) AI notes, Obsidian, Monosnap, lesson picker (PotPlayer).
REM Usage: double-click ClaudeCodeCourse.bat
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0ClaudeCodeCourse.ps1" %*
if errorlevel 1 pause
