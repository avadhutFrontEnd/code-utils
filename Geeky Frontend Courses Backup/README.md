# Geeky Frontend → Obsidian backup script

Backs up **JavaScript Interview Kit** lesson notes from geekyfrontend.in into Obsidian-compatible `.md` files.

## What it does

1. Force-quits Chrome, then clones **Profile 4** into `.chrome-cdp-profile` (keeps your login)
2. Launches that clone with `--remote-debugging-port` (CDP actually works this way)
3. Starts at `tricky-javascript-questions`
4. Saves each lesson as Markdown (headings, code, tables, links, images, Learn More)
5. Follows the bottom **Next** link until the course ends

## Why not open Profile 4 directly?

If Chrome is already running (or you launch against the shared User Data folder), Chrome opens the lesson page but **ignores** `--remote-debugging-port`. Result: page loads, script says DevTools never ready. A dedicated clone fixes that.

## Output folder

```
...\Javascript Interview Kit\
  01-....md
  assets\
  _backup_manifest.json
```

## Run

1. Save Chrome work.
2. Double-click `run_backup.bat` (it will kill Chrome, then backup).

Or:

```powershell
python backup_js_interview_kit.py --refresh-profile
```

### Useful flags

```powershell
python backup_js_interview_kit.py --max-pages 2
python backup_js_interview_kit.py --close-chrome
python backup_js_interview_kit.py --refresh-profile
```

## Notes

- First run copies Profile 4 (may take a minute). Later runs reuse `.chrome-cdp-profile` unless cookies are newer or you pass `--refresh-profile`.
- If the site asks you to log in inside the automation Chrome window, log in once there — cookies stay in `.chrome-cdp-profile`.
