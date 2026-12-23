@echo off
cd /d "%~dp0"
REM Opens Claude in Chrome (avadhut.reactdev@gmail.com) and the practice folders in VS Code.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0open-frontend-machine-coding-practice.ps1"
if errorlevel 1 pause
