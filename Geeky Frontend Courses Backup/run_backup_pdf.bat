@echo off
REM Generic Geeky Frontend PDF backup launcher
REM Usage examples are printed below — edit START_URL / OUT_DIR / COURSE as needed.

cd /d "%~dp0"

if "%~1"=="" goto :usage

REM Pass-through: run_backup_pdf.bat --course "X" --start-url "URL" --out "DIR"
python -m pip install -r requirements-pdf.txt
python -u backup_course_pdf.py --resume %*
echo.
pause
goto :eof

:usage
echo.
echo Usage:
echo   run_backup_pdf.bat --course "React Interview Kit" --start-url "https://www.geekyfrontend.in/learn/react-interview-kit/virtual-dom" --out "C:\path\to\React Interview Kit\PDF"
echo.
echo Or double-click a course-specific bat, e.g. run_backup_pdf_react.bat
echo.
pause
