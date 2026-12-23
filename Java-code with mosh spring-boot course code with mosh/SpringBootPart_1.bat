@echo off
cd /d "%~dp0"
REM Spring Boot Part 1 (Code with Mosh): delegates to SpringBootPart_1.ps1
REM Opens Chrome, course/project folders, Cursor notes, Obsidian, Monosnap, lesson picker (PotPlayer).
REM Usage: double-click SpringBootPart_1.bat
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0SpringBootPart_1.ps1" %*
if errorlevel 1 pause
