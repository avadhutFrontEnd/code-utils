@echo off
REM Backup Geeky Frontend — JavaScript Interview Kit → Obsidian Markdown

cd /d "%~dp0"

echo Installing Python deps (if needed)...
python -m pip install -r requirements.txt
REM Note: we do NOT run "playwright install chromium" — backup uses your
REM real Chrome via CDP, so the ~700MB browser download is unnecessary.

echo.
echo ============================================================
echo  Resumes from last saved lesson if manifest exists.
echo  Log in in Chrome if asked, then press Enter in THIS window.
echo  Leave Chrome open until "Done. Saved ..." appears.
echo ============================================================
echo.
pause

python backup_js_interview_kit.py --resume %*
echo.
pause
