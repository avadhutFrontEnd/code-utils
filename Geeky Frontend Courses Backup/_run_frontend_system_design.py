#!/usr/bin/env python3
"""One-shot: Frontend System Design Kit MD + PDF backup. Safe to delete after run."""

from __future__ import annotations

import json
import subprocess
import sys
import time
from pathlib import Path

from playwright.sync_api import sync_playwright

import backup_js_interview_kit as md

ROOT = Path(
    r"C:\Users\Avadhut\Desktop\OfficeDataGDriveSync\Obsidean"
    r"\Avadhut Notes FolderSync\Avadhut Notes Google Drive"
    r"\1. Web Development\3. JavaScript"
    r"\Geeky Frontend Courses Backup\Frontend System Design Kit"
)
ANCHOR = "https://www.geekyfrontend.in/learn/complete-frontend-kit/semantic-structure"
COURSE = "Frontend System Design Kit"
SCRIPT_DIR = Path(__file__).resolve().parent


def find_prev(page, current: str) -> str | None:
    return page.evaluate(
        """(current) => {
          const links = [...document.querySelectorAll('a[href]')];
          const prevs = links.filter(a => {
            const t = (a.textContent || '').trim().toLowerCase();
            const aria = (a.getAttribute('aria-label') || '').toLowerCase();
            return t === 'previous' || t.startsWith('previous') || t === 'prev'
              || t.startsWith('prev ') || aria.includes('previous');
          });
          if (!prevs.length) return null;
          const h = prevs[prevs.length - 1].href;
          if (!h) return null;
          const norm = (u) => u.split('#')[0].replace(/\\/$/, '');
          if (norm(h) === norm(current)) return null;
          return h;
        }""",
        current,
    )


def ensure_chrome() -> None:
    if md.chrome_already_debugging():
        print("Reusing Chrome already on CDP")
        return
    if md.chrome_process_count():
        md.kill_all_chrome()
    md.sync_profile4_into_automation_dir(force=False)
    md.start_chrome_with_cdp(ANCHOR, port=md.CDP_PORT)
    md.wait_for_cdp(md.CDP_PORT, md.AUTOMATION_USER_DATA, timeout_s=60)
    print("Chrome DevTools ready")


def is_logged_in_lesson(page) -> bool:
    url = (page.url or "").lower()
    if "/login" in url or "geekyfrontend.in" not in url:
        return False
    try:
        h1 = page.locator("h1").first.inner_text(timeout=4000).strip().lower()
    except Exception:
        return False
    if "welcome back" in h1:
        return False
    return bool(h1)


def wait_logged_in(page) -> None:
    print("=" * 60)
    print("ACTION: Log in to Geeky Frontend in the Chrome window now.")
    print("Waiting up to 12 minutes for the real lesson (not Welcome back)...")
    print("=" * 60)
    deadline = time.time() + 720
    while time.time() < deadline:
        try:
            page.goto(ANCHOR, wait_until="domcontentloaded", timeout=60000)
            time.sleep(1.5)
        except Exception as exc:
            print("  goto:", exc)
        print("  page:", page.url)
        if is_logged_in_lesson(page):
            print("Login OK — lesson visible")
            return
        print("  still on login / welcome. Log in in Chrome...")
        time.sleep(5)
    raise SystemExit("Login timeout")


def collect_from_start(page) -> str:
    """Walk Previous from the anchor so we start at lesson 1."""
    chain: list[str] = []
    cur = ANCHOR
    seen: set[str] = set()
    while True:
        page.goto(cur, wait_until="domcontentloaded", timeout=60000)
        time.sleep(1.0)
        prev = find_prev(page, cur)
        print("  prev from", cur.split("/")[-1], "=>", (prev or "").split("/")[-1] or None)
        if not prev:
            break
        key = prev.split("#")[0].rstrip("/")
        if key in seen:
            break
        seen.add(key)
        chain.append(prev)
        cur = prev
        if len(chain) > 300:
            break
    chain.reverse()
    start = chain[0] if chain else ANCHOR
    print(f"Start lesson: {start}")
    print(f"Lessons before anchor: {len(chain)}")
    Path("_frontend_system_design_start.json").write_text(
        json.dumps({"start": start, "before_anchor": chain, "anchor": ANCHOR}, indent=2),
        encoding="utf-8",
    )
    return start


def run_backup(script: str, start: str, out: Path) -> int:
    out.mkdir(parents=True, exist_ok=True)
    cmd = [
        sys.executable,
        "-u",
        str(SCRIPT_DIR / script),
        "--attach-only",
        "--skip-login-wait",
        "--course",
        COURSE,
        "--start-url",
        start,
        "--out",
        str(out),
    ]
    print("CMD:", " ".join(cmd))
    return subprocess.call(cmd)


def main() -> int:
    ROOT.mkdir(parents=True, exist_ok=True)
    (ROOT / "assets").mkdir(exist_ok=True)
    (ROOT / "PDF").mkdir(exist_ok=True)
    ensure_chrome()
    with sync_playwright() as p:
        browser, _ctx, page = md.connect_browser(p, f"http://127.0.0.1:{md.CDP_PORT}")
        wait_logged_in(page)
        start = collect_from_start(page)
        try:
            browser.close()
        except Exception:
            pass

    print("\n=== MARKDOWN ===")
    rc = run_backup("backup_js_interview_kit.py", start, ROOT)
    welcome = ROOT / "01-welcome-back.md"
    if welcome.exists():
        welcome.unlink()
        man = ROOT / "_backup_manifest.json"
        if man.exists():
            man.unlink()
        print("Markdown hit the login page. Log in and re-run.")
        return 2
    if rc != 0:
        print("Markdown backup failed", rc)
        return rc

    print("\n=== PDF ===")
    rc = run_backup("backup_course_pdf.py", start, ROOT / "PDF")
    if rc != 0:
        print("PDF backup failed", rc)
        return rc

    print("\nFRONTEND_SYSTEM_DESIGN_DONE")
    return 0


if __name__ == "__main__":
    sys.exit(main())
