# Geeky Frontend → PDF backup (new style)

Separate from the Markdown (`.md`) backup scripts. Existing files were not changed.

## What it does

1. Opens Chrome Profile 4 clone with remote debugging (same login approach)
2. Walks lessons via the bottom **Next** link
3. For each lesson, prints a PDF with Chromium’s **print-to-PDF** engine  
   (same engine as **Ctrl+P → Save as PDF** — no manual Windows print dialog)
4. Saves one file per lesson: `01-slug.pdf`, `02-slug.pdf`, …

## Why not “Microsoft Print to PDF” dialog?

Automating the Windows print UI is fragile. Chrome’s built-in print-to-PDF produces the same kind of page PDF you get from the print preview in your screenshot, and works headlessly via CDP.

By default the PDF keeps the sidebar and Next/Prev controls (same as a normal Ctrl+P). Pass `--hide-chrome-ui` only if you want a cleaner content-only PDF.

## Files (new only)

| File | Role |
|------|------|
| `backup_course_pdf.py` | Main PDF crawler |
| `requirements-pdf.txt` | `playwright` only |
| `run_backup_pdf_react.bat` | React kit → `...\React Interview Kit\PDF` |
| `run_backup_pdf.bat` | Generic launcher (pass args) |

## Run (React example)

1. Close other Chrome windows (or attach if CDP already up).
2. Double-click `run_backup_pdf_react.bat`
3. Log in if asked → press Enter in the terminal
4. Wait for `Done. Saved N PDF(s)`

## Other courses

```bat
python -u backup_course_pdf.py --resume --course "Node.js Backend Kit" --start-url "https://www.geekyfrontend.in/learn/nodejs-backend-kit/global-process-env" --out "C:\Users\Avadhut\Desktop\OfficeDataGDriveSync\Obsidean\Avadhut Notes FolderSync\Avadhut Notes Google Drive\1. Web Development\3. JavaScript\Geeky Frontend Courses Backup\Nodejs Backend Kit\PDF"
```

## Useful flags

```text
--resume              continue from last PDF in _pdf_backup_manifest.json
--skip-login-wait     already logged in
--attach-only         reuse Chrome already on port 9222
--hide-chrome-ui      optional: hide sidebar / next buttons before print
--refresh-profile     re-clone Profile 4 cookies
--close-chrome        quit Chrome when finished
```
