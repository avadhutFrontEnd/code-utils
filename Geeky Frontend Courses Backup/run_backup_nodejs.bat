@echo off
REM Backup Geeky Frontend — Node.js Backend Kit → Obsidian Markdown

cd /d "%~dp0"

set START_URL=https://www.geekyfrontend.in/learn/nodejs-backend-kit/global-process-env
set OUT_DIR=C:\Users\Avadhut\Desktop\OfficeDataGDriveSync\Obsidean\Avadhut Notes FolderSync\Avadhut Notes Google Drive\1. Web Development\3. JavaScript\Geeky Frontend Courses Backup\Nodejs Backend Kit

echo Installing Python deps (if needed)...
python -m pip install -r requirements.txt

echo.
echo ============================================================
echo  Node.js Backend Kit backup
echo  Start: %START_URL%
echo  Out:   Nodejs Backend Kit folder in Obsidian
echo.
echo  Log in in Chrome if asked, then press Enter in THIS window.
echo  Leave Chrome open until "Done. Saved ..." appears.
echo ============================================================
echo.
pause

python -u backup_js_interview_kit.py --resume --course "Node.js Backend Kit" --start-url "%START_URL%" --out "%OUT_DIR%" %*
echo.
pause
