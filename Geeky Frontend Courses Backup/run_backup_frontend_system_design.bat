@echo off
REM Backup Geeky Frontend — Frontend System Design Kit → Obsidian Markdown

cd /d "%~dp0"

set START_URL=https://www.geekyfrontend.in/learn/complete-frontend-kit/semantic-structure
set OUT_DIR=C:\Users\Avadhut\Desktop\OfficeDataGDriveSync\Obsidean\Avadhut Notes FolderSync\Avadhut Notes Google Drive\1. Web Development\3. JavaScript\Geeky Frontend Courses Backup\Frontend System Design Kit

echo Installing Python deps (if needed)...
python -m pip install -r requirements.txt
REM Note: we do NOT run "playwright install chromium" — backup uses your
REM real Chrome via CDP, so the ~700MB browser download is unnecessary.

echo.
echo ============================================================
echo  Frontend System Design Kit backup
echo  Start: %START_URL%
echo  Out:   Frontend System Design Kit folder in Obsidian
echo.
echo  Log in in Chrome if asked, then press Enter in THIS window.
echo  Leave Chrome open until "Done. Saved ..." appears.
echo  Uses --resume if a previous run partially finished.
echo ============================================================
echo.
pause

python -u backup_js_interview_kit.py --resume --course "Frontend System Design Kit" --start-url "%START_URL%" --out "%OUT_DIR%" --max-pages 400 %*
echo.
pause
