@echo off
cd /d "%~dp0"
REM Docker Course (Code with Mosh): delegates to DockerCourseSetup-windows.ps1
REM Opens Chrome, course folder, Obsidian, Monosnap, lesson picker (PotPlayer).
REM Usage: double-click DockerCourseSetup-windows.bat
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0DockerCourseSetup-windows.ps1" %*
if errorlevel 1 pause
