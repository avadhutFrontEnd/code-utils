@echo off
REM Backup Geeky Frontend — Java Interview Kit → Obsidian Markdown

cd /d "%~dp0"

set START_URL=https://www.geekyfrontend.in/learn/java-interview-kit/lld-walkthrough
set OUT_DIR=C:\Users\Avadhut\Desktop\OfficeDataGDriveSync\Obsidean\Avadhut Notes FolderSync\Avadhut Notes Google Drive\1. Web Development\3. JavaScript\Geeky Frontend Courses Backup\Java Interview Kit

echo Installing Python deps (if needed)...
python -m pip install -r requirements.txt

echo.
echo ============================================================
echo  Java Interview Kit backup
echo  Start: %START_URL%
echo  Out:   Java Interview Kit folder in Obsidian
echo.
echo  Log in in Chrome if asked, then press Enter in THIS window.
echo  Leave Chrome open until "Done. Saved ..." appears.
echo ============================================================
echo.
pause

python -u backup_js_interview_kit.py --resume --course "Java Interview Kit" --start-url "%START_URL%" --out "%OUT_DIR%" %*
echo.
pause
