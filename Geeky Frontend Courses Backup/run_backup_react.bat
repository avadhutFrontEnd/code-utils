@echo off
REM Backup Geeky Frontend — React Interview Kit → Obsidian Markdown

cd /d "%~dp0"

set START_URL=https://www.geekyfrontend.in/learn/react-interview-kit/virtual-dom
set OUT_DIR=C:\Users\Avadhut\Desktop\OfficeDataGDriveSync\Obsidean\Avadhut Notes FolderSync\Avadhut Notes Google Drive\1. Web Development\3. JavaScript\Geeky Frontend Courses Backup\React Interview Kit

echo Installing Python deps (if needed)...
python -m pip install -r requirements.txt
REM Note: we do NOT run "playwright install chromium" — backup uses your
REM real Chrome via CDP, so the ~700MB browser download is unnecessary.

echo.
echo ============================================================
echo  React Interview Kit backup
echo  Start: %START_URL%
echo  Out:   React Interview Kit folder in Obsidian
echo.
echo  Log in in Chrome if asked, then press Enter in THIS window.
echo  Leave Chrome open until "Done. Saved ..." appears.
echo  Uses --resume if a previous run partially finished.
echo ============================================================
echo.
pause

python backup_js_interview_kit.py --resume --course "React Interview Kit" --start-url "%START_URL%" --out "%OUT_DIR%" %*
echo.
pause
