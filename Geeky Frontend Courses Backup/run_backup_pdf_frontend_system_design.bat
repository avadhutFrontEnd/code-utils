@echo off
REM Geeky Frontend → PDF backup (Chrome print-to-PDF)
REM Frontend System Design Kit

cd /d "%~dp0"

set START_URL=https://www.geekyfrontend.in/learn/complete-frontend-kit/semantic-structure
set OUT_DIR=C:\Users\Avadhut\Desktop\OfficeDataGDriveSync\Obsidean\Avadhut Notes FolderSync\Avadhut Notes Google Drive\1. Web Development\3. JavaScript\Geeky Frontend Courses Backup\Frontend System Design Kit\PDF
set COURSE=Frontend System Design Kit

echo Installing Python deps (if needed)...
python -m pip install -r requirements-pdf.txt

echo.
echo ============================================================
echo  PDF backup via Chrome print-to-PDF (Ctrl+P engine)
echo  Course: %COURSE%
echo  Start:  %START_URL%
echo  Out:    ...\Frontend System Design Kit\PDF
echo.
echo  Log in in Chrome if asked, then press Enter in THIS window.
echo  Leave Chrome open until "Done. Saved ..." appears.
echo ============================================================
echo.
pause

python -u backup_course_pdf.py --resume --course "%COURSE%" --start-url "%START_URL%" --out "%OUT_DIR%" --max-pages 400 %*
echo.
pause
