#!/usr/bin/env python3
"""
Backup Geeky Frontend course lessons to PDF via Chrome print-to-PDF.

Uses the same Chrome Profile 4 CDP approach as the Markdown backup, but
writes one .pdf per lesson (Chromium print engine — equivalent to
Ctrl+P → Save as PDF / Print to PDF, without clicking the Windows dialog).

Does NOT modify the Markdown backup scripts.

IMPORTANT: Fully quit other Chrome windows before a fresh launch, or use
--attach-only if automation Chrome is already listening on the CDP port.
"""

from __future__ import annotations

import argparse
import json
import re
import shutil
import socket
import subprocess
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

from playwright.sync_api import TimeoutError as PlaywrightTimeout
from playwright.sync_api import sync_playwright

# ---------------------------------------------------------------------------
# Defaults
# ---------------------------------------------------------------------------

START_URL = "https://www.geekyfrontend.in/learn/react-interview-kit/virtual-dom"

DEFAULT_OUT = Path(
    r"C:\Users\Avadhut\Desktop\OfficeDataGDriveSync\Obsidean"
    r"\Avadhut Notes FolderSync\Avadhut Notes Google Drive"
    r"\1. Web Development\3. JavaScript"
    r"\Geeky Frontend Courses Backup\React Interview Kit\PDF"
)

SCRIPT_DIR = Path(__file__).resolve().parent
CHROME_USER_DATA = Path.home() / "AppData" / "Local" / "Google" / "Chrome" / "User Data"
PROFILE_DIR = "Profile 4"
PROFILE_SRC = CHROME_USER_DATA / PROFILE_DIR
AUTOMATION_USER_DATA = SCRIPT_DIR / ".chrome-cdp-profile"
CHROME_EXE = Path(r"C:\Program Files\Google\Chrome\Application\chrome.exe")
CDP_PORT = 9222
CDP_URL = f"http://127.0.0.1:{CDP_PORT}"

# Hide chrome that should not appear in printed PDFs
PRINT_HIDE_CSS = """
@media print, screen {
  nav, header, footer, aside,
  [class*="sidebar"], [class*="Sidebar"],
  [class*="progress"], [class*="Progress"],
  [class*="bookmark"], [class*="Bookmark"],
  button, [role="button"],
  a[aria-label*="Next" i], a[aria-label*="Previous" i],
  a[aria-label*="Prev" i] {
    /* keep content links; drop obvious chrome below via more specific rules */
  }
  /* Left course nav + right Learn More + top bars */
  [class*="sidebar"], [class*="Sidebar"],
  aside, nav[class],
  [class*="learn-more"], [class*="LearnMore"],
  [class*="TableOfContents"], [class*="toc"] {
    display: none !important;
  }
  /* Bottom next/prev row often wraps links starting with Next/Previous */
  a[href] {
    /* do not hide all links — code/docs links stay */
  }
}
"""


def slugify(text: str, max_len: int = 80) -> str:
    text = text.strip().lower()
    text = re.sub(r"[^\w\s-]", "", text)
    text = re.sub(r"[\s_-]+", "-", text).strip("-")
    return (text or "untitled")[:max_len]


def safe_filename(name: str) -> str:
    name = re.sub(r'[<>:"/\\|?*]', "-", name)
    return name.strip(" .") or "untitled"


def win_long_path(path: Path) -> Path:
    resolved = path.resolve()
    s = str(resolved)
    if sys.platform == "win32" and not s.startswith("\\\\?\\"):
        if s.startswith("\\\\"):
            s = "\\\\?\\UNC\\" + s.lstrip("\\")
        else:
            s = "\\\\?\\" + s
        return Path(s)
    return resolved


def port_open(host: str, port: int) -> bool:
    try:
        with socket.create_connection((host, port), timeout=0.5):
            return True
    except OSError:
        return False


def cdp_ready(cdp_url: str = CDP_URL, timeout_s: float = 30.0) -> bool:
    deadline = time.time() + timeout_s
    while time.time() < deadline:
        try:
            with urllib.request.urlopen(f"{cdp_url}/json/version", timeout=1) as resp:
                if resp.status == 200:
                    return True
        except (urllib.error.URLError, TimeoutError, OSError):
            time.sleep(0.4)
    return False


def chrome_already_debugging(cdp_url: str = CDP_URL) -> bool:
    return cdp_ready(cdp_url, timeout_s=1.5)


def chrome_process_count() -> int:
    if sys.platform != "win32":
        return 0
    try:
        out = subprocess.check_output(
            ["tasklist", "/FI", "IMAGENAME eq chrome.exe", "/FO", "CSV", "/NH"],
            text=True,
            stderr=subprocess.DEVNULL,
        )
        return sum(1 for line in out.splitlines() if "chrome.exe" in line.lower())
    except Exception:
        return 0


def kill_all_chrome(wait_s: float = 3.0) -> None:
    count = chrome_process_count()
    if count == 0:
        print("No chrome.exe processes found.")
        return
    print(f"Force-quitting {count} chrome.exe process(es) so CDP can start...")
    subprocess.run(
        ["taskkill", "/F", "/IM", "chrome.exe", "/T"],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        check=False,
    )
    deadline = time.time() + 15
    while time.time() < deadline:
        if chrome_process_count() == 0:
            break
        time.sleep(0.4)
    time.sleep(wait_s)
    leftover = chrome_process_count()
    if leftover:
        raise RuntimeError(
            f"Still {leftover} chrome.exe process(es) after taskkill. "
            "End them in Task Manager, then re-run."
        )
    print("Chrome processes cleared.")


def clear_singleton_locks(user_data_dir: Path) -> None:
    for name in ("SingletonLock", "SingletonCookie", "SingletonSocket", "lockfile"):
        p = user_data_dir / name
        try:
            if p.exists() or p.is_symlink():
                p.unlink(missing_ok=True)
        except OSError:
            pass


def sync_profile4_into_automation_dir(force: bool = False) -> Path:
    if not PROFILE_SRC.exists():
        raise FileNotFoundError(f"Chrome {PROFILE_DIR} not found: {PROFILE_SRC}")

    dest_default = AUTOMATION_USER_DATA / "Default"
    AUTOMATION_USER_DATA.mkdir(parents=True, exist_ok=True)
    marker = AUTOMATION_USER_DATA / ".synced_from_profile4"
    need_sync = force or not dest_default.exists() or not marker.exists()

    if not need_sync:
        src_cookies = PROFILE_SRC / "Network" / "Cookies"
        dst_cookies = dest_default / "Network" / "Cookies"
        if src_cookies.exists() and (
            not dst_cookies.exists()
            or src_cookies.stat().st_mtime > dst_cookies.stat().st_mtime
        ):
            need_sync = True
        if not (AUTOMATION_USER_DATA / "Local State").exists():
            need_sync = True

    if need_sync:
        print(f"Cloning Chrome {PROFILE_DIR} → automation profile...")
        dest_default.mkdir(parents=True, exist_ok=True)
        if sys.platform == "win32":
            cmd = [
                "robocopy",
                str(PROFILE_SRC),
                str(dest_default),
                "/E",
                "/R:1",
                "/W:1",
                "/NFL",
                "/NDL",
                "/NJH",
                "/NJS",
                "/XD",
                "Cache",
                "Code Cache",
                "GPUCache",
                "Service Worker",
                "ShaderCache",
            ]
            result = subprocess.run(cmd, check=False)
            if result.returncode >= 8:
                raise RuntimeError(f"robocopy failed with code {result.returncode}")
        else:
            shutil.copytree(
                PROFILE_SRC,
                dest_default,
                ignore=shutil.ignore_patterns(
                    "Cache", "Code Cache", "GPUCache", "Service Worker", "ShaderCache"
                ),
                dirs_exist_ok=True,
            )
        local_state_src = CHROME_USER_DATA / "Local State"
        if local_state_src.exists():
            shutil.copy2(local_state_src, AUTOMATION_USER_DATA / "Local State")
            print("  copied Local State (cookie encryption key)")
        marker.write_text(f"source={PROFILE_SRC}\nsynced={time.time()}\n", encoding="utf-8")
        print("Profile clone ready.")
    else:
        print(f"Using existing automation profile: {AUTOMATION_USER_DATA}")

    clear_singleton_locks(AUTOMATION_USER_DATA)
    clear_singleton_locks(dest_default)
    return AUTOMATION_USER_DATA


def read_devtools_active_port(user_data_dir: Path) -> int | None:
    port_file = user_data_dir / "DevToolsActivePort"
    if not port_file.exists():
        return None
    try:
        return int(port_file.read_text(encoding="utf-8").splitlines()[0].strip())
    except Exception:
        return None


def start_chrome_with_cdp(start_url: str, port: int = CDP_PORT) -> subprocess.Popen:
    if not CHROME_EXE.exists():
        raise FileNotFoundError(f"Chrome not found at {CHROME_EXE}")
    user_data = sync_profile4_into_automation_dir(force=False)
    if port_open("127.0.0.1", port) and not chrome_already_debugging():
        raise RuntimeError(f"Port {port} in use but not Chrome DevTools.")

    cmd = [
        str(CHROME_EXE),
        f"--remote-debugging-port={port}",
        "--remote-debugging-address=127.0.0.1",
        f"--user-data-dir={user_data}",
        "--no-first-run",
        "--no-default-browser-check",
        "--disable-blink-features=AutomationControlled",
        start_url,
    ]
    print("Launching automation Chrome with remote debugging...")
    print(f"  cdp: {CDP_URL}")
    creationflags = 0
    if sys.platform == "win32":
        creationflags = subprocess.CREATE_NEW_PROCESS_GROUP  # type: ignore[attr-defined]
    return subprocess.Popen(cmd, creationflags=creationflags)


def wait_for_cdp(port: int, user_data_dir: Path, timeout_s: float = 60.0) -> str:
    cdp_url = f"http://127.0.0.1:{port}"
    deadline = time.time() + timeout_s
    while time.time() < deadline:
        if cdp_ready(cdp_url, timeout_s=0.8):
            return cdp_url
        discovered = read_devtools_active_port(user_data_dir)
        if discovered and discovered != port:
            alt = f"http://127.0.0.1:{discovered}"
            if cdp_ready(alt, timeout_s=0.8):
                return alt
        time.sleep(0.4)
    raise RuntimeError(f"Chrome DevTools never became ready at {cdp_url}")


def connect_browser(playwright, cdp_url: str):
    print(f"Connecting Playwright over CDP → {cdp_url}")
    browser = playwright.chromium.connect_over_cdp(cdp_url)
    if not browser.contexts:
        raise RuntimeError("Connected to Chrome but found no browser contexts")
    context = browser.contexts[0]
    page = context.pages[0] if context.pages else context.new_page()
    return browser, context, page


def wait_for_lesson(page) -> None:
    page.wait_for_load_state("domcontentloaded")
    try:
        page.wait_for_selector("h1", timeout=20000)
    except PlaywrightTimeout:
        pass
    time.sleep(1.0)


def extract_title(page) -> str:
    try:
        t = page.locator("h1").first.inner_text(timeout=5000).strip()
        if t:
            return t
    except Exception:
        pass
    return (page.title() or "Untitled").strip() or "Untitled"


def extract_topic_num(page, fallback: int) -> int:
    try:
        text = page.locator("body").inner_text(timeout=5000)
        m = re.search(r"Topic\s+(\d+)\s+of\s+(\d+)", text, re.I)
        if m:
            return int(m.group(1))
    except Exception:
        pass
    return fallback


def find_next_href(page, current_url: str) -> str | None:
    """Bottom Next lesson link on geekyfrontend.in only.

    Titles like "Next.js 14 ..." are YouTube/Learn More links, not the pager.
    """
    href = page.evaluate(
        """() => {
          const allowed = new Set(["next", "next topic", "next lesson", "next page"]);
          const links = [...document.querySelectorAll("a[href]")];
          const nexts = links.filter(a => {
            const lines = (a.innerText || a.textContent || "")
              .split(/\\n/)
              .map(s => s.trim().toLowerCase().replace(/\\s+/g, " "))
              .filter(Boolean);
            const first = lines[0] || "";
            const aria = (a.getAttribute("aria-label") || "")
              .trim().toLowerCase().replace(/\\s+/g, " ");
            const labelOk = allowed.has(first) || allowed.has(aria)
              || first.startsWith("next topic") || first.startsWith("next lesson")
              || first.startsWith("next page");
            if (!labelOk) return false;
            let u;
            try { u = new URL(a.href); } catch (e) { return false; }
            return u.hostname.endsWith("geekyfrontend.in") && u.pathname.includes("/learn/");
          });
          if (!nexts.length) return null;
          return nexts[nexts.length - 1].href;
        }"""
    )
    if href and href.rstrip("/") != current_url.rstrip("/"):
        return href
    return None


def prepare_page_for_print(page, hide_chrome: bool) -> None:
    """Emulate print media and optionally hide sidebars/nav."""
    try:
        page.emulate_media(media="print")
    except Exception:
        pass
    if hide_chrome:
        page.add_style_tag(content=PRINT_HIDE_CSS)
        # Hide bottom Next/Previous navigation rows
        page.evaluate(
            """() => {
              const anchors = [...document.querySelectorAll('a[href]')];
              for (const a of anchors) {
                const t = (a.textContent || '').trim().toLowerCase();
                const aria = (a.getAttribute('aria-label') || '').toLowerCase();
                if (t === 'next' || t.startsWith('next ') || t.startsWith('previous')
                    || t === 'prev' || t.startsWith('prev ')
                    || aria.includes('next') || aria.includes('previous')) {
                  const row = a.closest('div, nav, section, footer');
                  if (row && row.querySelectorAll('a').length <= 4) {
                    row.style.display = 'none';
                  } else {
                    a.style.display = 'none';
                  }
                }
              }
            }"""
        )
    time.sleep(0.4)


def print_lesson_pdf(page, out_path: Path) -> None:
    """
    Chromium print-to-PDF (same engine as Ctrl+P → Save as PDF).
    Avoids automating the Windows 'Microsoft Print to PDF' dialog.
    """
    out_path.parent.mkdir(parents=True, exist_ok=True)
    pdf_bytes = page.pdf(
        path=None,
        print_background=True,
        prefer_css_page_size=False,
        format="A4",
        margin={"top": "12mm", "bottom": "12mm", "left": "12mm", "right": "12mm"},
        landscape=False,
        display_header_footer=False,
    )
    win_long_path(out_path).write_bytes(pdf_bytes)


def wait_for_manual_login(page, start_url: str) -> None:
    print()
    print("=" * 60)
    print("ACTION NEEDED IN THE CHROME WINDOW")
    print("  1. If Geeky asks to log in — log in now.")
    print("  2. When you see dashboard / logged-in page, come back HERE.")
    print("  3. Press Enter — PDF backup will open the first lesson.")
    print(f"  Lesson URL: {start_url}")
    print("=" * 60)
    try:
        input(">>> Press Enter after you are logged in... ")
    except EOFError:
        print("No stdin — waiting 25s for manual login...")
        time.sleep(25)

    print(f"Opening lesson...\n  {start_url}")
    page.goto(start_url, wait_until="domcontentloaded", timeout=60000)
    wait_for_lesson(page)
    url = (page.url or "").lower()
    if "/login" in url:
        print("Still on login. Log in, then press Enter again.")
        try:
            input(">>> Press Enter when the lesson is visible... ")
        except EOFError:
            time.sleep(15)
        page.goto(start_url, wait_until="domcontentloaded", timeout=60000)
        wait_for_lesson(page)
    print(f"Lesson page ready: {page.url}")


def load_manifest(out_dir: Path) -> dict:
    path = out_dir / "_pdf_backup_manifest.json"
    if not path.exists():
        return {"lessons": []}
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except Exception:
        return {"lessons": []}


def resume_start(out_dir: Path, default_start: str) -> tuple[str, int, list]:
    manifest = load_manifest(out_dir)
    lessons = manifest.get("lessons") or []
    if not lessons:
        return default_start, 1, []
    last = lessons[-1]
    nxt = last.get("next")
    if not nxt:
        print("Manifest shows course already finished. Re-run without --resume to redo.")
        return default_start, 1, lessons
    start_index = int(last.get("index") or len(lessons)) + 1
    print(f"Resuming PDF backup from lesson {start_index}:\n  {nxt}")
    return nxt, start_index, lessons


def scrape_lesson_pdf(
    page,
    url: str,
    out_dir: Path,
    index: int,
    hide_chrome: bool,
) -> dict:
    print(f"\n[{index}] {url}")
    page.goto(url, wait_until="domcontentloaded", timeout=60000)
    wait_for_lesson(page)

    # Reset media before each lesson, then apply print prep
    try:
        page.emulate_media(media="screen")
    except Exception:
        pass

    title = extract_title(page)
    topic_num = extract_topic_num(page, index)
    slug = slugify(title)
    note_name = f"{topic_num:02d}-{slug}"
    print(f"    title: {title}")

    if "welcome back" in title.lower() or "/login" in (page.url or "").lower():
        raise RuntimeError(
            "Landed on login/welcome page — log in first, then re-run with --resume"
        )

    prepare_page_for_print(page, hide_chrome=hide_chrome)
    pdf_path = out_dir / f"{safe_filename(note_name)}.pdf"
    print_lesson_pdf(page, pdf_path)
    print(f"    saved: {pdf_path.name}")

    # Restore screen media so Next link / navigation works normally
    try:
        page.emulate_media(media="screen")
    except Exception:
        pass
    # Reload lightly so hidden next links come back if we hid them via DOM
    if hide_chrome:
        page.goto(url, wait_until="domcontentloaded", timeout=60000)
        wait_for_lesson(page)

    next_url = find_next_href(page, url)
    if next_url:
        print(f"    next:  {next_url}")
    else:
        print("    next:  (none — end of course or selector miss)")

    return {
        "index": index,
        "title": title,
        "url": url,
        "file": str(pdf_path),
        "next": next_url,
    }


def parse_args() -> argparse.Namespace:
    p = argparse.ArgumentParser(
        description="Backup Geeky Frontend lessons to PDF via Chrome print-to-PDF"
    )
    p.add_argument("--start-url", default=START_URL, help="First lesson URL")
    p.add_argument("--out", type=Path, default=DEFAULT_OUT, help="Output folder for PDFs")
    p.add_argument("--course", default="React Interview Kit", help="Course name (manifest)")
    p.add_argument("--max-pages", type=int, default=300)
    p.add_argument("--delay", type=float, default=0.6)
    p.add_argument("--cdp-port", type=int, default=CDP_PORT)
    p.add_argument("--attach-only", action="store_true")
    p.add_argument("--refresh-profile", action="store_true")
    p.add_argument("--close-chrome", action="store_true")
    p.add_argument("--no-kill-chrome", action="store_true")
    p.add_argument("--skip-login-wait", action="store_true")
    p.add_argument("--resume", action="store_true")
    p.add_argument(
        "--hide-chrome-ui",
        action="store_true",
        help="Optional: hide sidebar/nav/Next before printing (cleaner PDF)",
    )
    return p.parse_args()


def main() -> int:
    global CDP_PORT, CDP_URL
    args = parse_args()
    CDP_PORT = args.cdp_port
    CDP_URL = f"http://127.0.0.1:{CDP_PORT}"

    out_dir: Path = args.out
    out_dir.mkdir(parents=True, exist_ok=True)

    start_url = args.start_url
    index = 1
    results: list = []
    if args.resume:
        start_url, index, results = resume_start(out_dir, args.start_url)

    print("Geeky Frontend -> PDF backup (Chrome print-to-PDF)")
    print(f"  course: {args.course}")
    print(f"  start:  {start_url}")
    print(f"  out:    {out_dir}")
    print()

    launched_by_us = False
    active_cdp = CDP_URL

    if args.attach_only:
        if not chrome_already_debugging():
            print(f"No Chrome DevTools at {CDP_URL}. Launch without --attach-only.")
            return 1
        print(f"Attaching to existing Chrome at {CDP_URL}")
    else:
        if chrome_already_debugging():
            print(f"Reusing Chrome already listening on {CDP_URL}")
        else:
            try:
                if not args.no_kill_chrome:
                    kill_all_chrome()
                if args.refresh_profile:
                    sync_profile4_into_automation_dir(force=True)
                start_chrome_with_cdp(start_url, port=CDP_PORT)
                launched_by_us = True
                active_cdp = wait_for_cdp(CDP_PORT, AUTOMATION_USER_DATA, timeout_s=60.0)
                CDP_URL = active_cdp
            except Exception as exc:
                print(f"\nFailed to start debuggable Chrome.\nDetails: {exc}")
                return 1
            print(f"Chrome DevTools is ready at {active_cdp}")

    visited: set[str] = set()
    for prev in results:
        u = (prev.get("url") or "").split("#")[0].rstrip("/")
        if u:
            visited.add(u)

    with sync_playwright() as pw:
        try:
            browser, context, page = connect_browser(pw, active_cdp)
        except Exception as exc:
            print(f"\nCould not attach Playwright to Chrome CDP.\nDetails: {exc}")
            return 1

        url = start_url
        # Default: keep sidebar + Next/Prev visible (same as a normal Ctrl+P)
        hide_chrome = bool(args.hide_chrome_ui)

        try:
            if args.skip_login_wait:
                if page.url.split("#")[0].rstrip("/") != url.rstrip("/"):
                    print(f"Navigating to start URL...\n  {url}")
                    page.goto(url, wait_until="domcontentloaded", timeout=60000)
                    wait_for_lesson(page)
            else:
                wait_for_manual_login(page, url)

            while url and index <= args.max_pages:
                norm = url.split("#")[0].rstrip("/")
                if norm in visited:
                    print(f"Already visited {url} — stopping.")
                    break
                visited.add(norm)

                try:
                    info = scrape_lesson_pdf(
                        page, url, out_dir, index, hide_chrome=hide_chrome
                    )
                except Exception as exc:
                    print(f"    ERROR on lesson {index}: {exc}")
                    print("    Stopping. Re-run with --resume after fixing.")
                    break

                results.append(info)
                manifest_path = out_dir / "_pdf_backup_manifest.json"
                manifest_path.write_text(
                    json.dumps(
                        {
                            "course": args.course,
                            "format": "pdf",
                            "start_url": args.start_url,
                            "count": len(results),
                            "lessons": results,
                        },
                        indent=2,
                        ensure_ascii=False,
                    ),
                    encoding="utf-8",
                )
                url = info.get("next")
                index += 1
                if url:
                    time.sleep(args.delay)
        finally:
            manifest_path = out_dir / "_pdf_backup_manifest.json"
            manifest_path.write_text(
                json.dumps(
                    {
                        "course": args.course,
                        "format": "pdf",
                        "start_url": args.start_url,
                        "count": len(results),
                        "lessons": results,
                    },
                    indent=2,
                    ensure_ascii=False,
                ),
                encoding="utf-8",
            )
            print(f"\nManifest: {manifest_path}")
            print(f"Done. Saved {len(results)} PDF(s) to:\n  {out_dir}")
            try:
                browser.close()
            except Exception:
                pass
            if launched_by_us and args.close_chrome:
                print("Closing Chrome (--close-chrome)...")
                kill_all_chrome(wait_s=1.0)
            elif launched_by_us:
                print("Automation Chrome left open. Close it when done.")

    return 0


if __name__ == "__main__":
    sys.exit(main())
