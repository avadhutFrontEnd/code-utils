@echo off
cd /d "%~dp0"
REM Spring Boot Part 2 — Mastering REST API Development (Code with Mosh)
REM Delegates to SpringBootPart_2.ps1
REM Opens Chrome, course/project folders, Cursor notes, Obsidian, Monosnap, lesson picker (PotPlayer).
REM Usage: double-click SpringBootPart_2.bat
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0SpringBootPart_2.ps1" %*
if errorlevel 1 pause
