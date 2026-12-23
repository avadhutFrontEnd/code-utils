@echo off
REM Patch Frontend System Design Kit notes only.
REM Adds Quick Check and splits Learn More. Does not rewrite the lesson body.

cd /d "%~dp0"

echo.
echo This updates notes in:
echo   ...\Geeky Frontend Courses Backup\Frontend System Design Kit
echo.
echo Log in if Geeky asks, then leave Chrome open until it finishes.
echo.
pause

python -u patch_frontend_system_design_notes.py %*
echo.
pause
