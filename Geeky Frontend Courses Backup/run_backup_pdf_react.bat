@echo off
REM Geeky Frontend → PDF backup (Chrome print-to-PDF)
REM Does NOT use / modify the Markdown backup scripts.

cd /d "%~dp0"

set START_URL=https://www.geekyfrontend.in/learn/react-interview-kit/virtual-dom
set OUT_DIR=C:\Users\Avadhut\Desktop\OfficeDataGDriveSync\Obsidean\Avadhut Notes FolderSync\Avadhut Notes Google Drive\1. Web Development\3. JavaScript\Geeky Frontend Courses Backup\React Interview Kit\PDF
set COURSE=React Interview Kit

echo Installing Python deps (if needed)...
python -m pip install -r requirements-pdf.txt

echo.
echo ============================================================
echo  PDF backup via Chrome print-to-PDF (Ctrl+P engine)
echo  Course: %COURSE%
echo  Start:  %START_URL%
echo  Out:    ...\React Interview Kit\PDF
echo.
echo  Log in in Chrome if asked, then press Enter in THIS window.
echo  Leave Chrome open until "Done. Saved ..." appears.
echo ============================================================
echo.
pause

python -u backup_course_pdf.py --resume --course "%COURSE%" --start-url "%START_URL%" --out "%OUT_DIR%" %*
echo.
pause
