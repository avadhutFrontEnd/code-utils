@echo off
REM Patch React Interview Kit notes only.
REM Adds Quick Check and splits Learn More. Does not rewrite the lesson body.

cd /d "%~dp0"

echo.
echo This updates notes in:
echo   ...\Geeky Frontend Courses Backup\React Interview Kit
echo.
echo Log in if Geeky asks, then leave Chrome open until it finishes.
echo.
pause

python -u patch_frontend_system_design_notes.py --out "C:\Users\Avadhut\Desktop\OfficeDataGDriveSync\Obsidean\Avadhut Notes FolderSync\Avadhut Notes Google Drive\1. Web Development\3. JavaScript\Geeky Frontend Courses Backup\React Interview Kit" %*
echo.
pause
