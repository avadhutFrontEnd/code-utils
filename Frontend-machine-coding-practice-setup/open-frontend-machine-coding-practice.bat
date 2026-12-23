@echo off
cd /d "%~dp0"
REM Opens Chrome (avadhut.reactdev@gmail.com) and react-coding-questions in VS Code.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0open-frontend-machine-coding-practice.ps1"
if errorlevel 1 pause
