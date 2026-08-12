#!/usr/bin/env python3
"""
Backup Geeky Frontend course notes to Obsidian-compatible Markdown.

Uses Chrome Profile 4 (already logged in), walks lessons via the bottom
"next page" link, and writes .md notes with code, tables, images, links,
and the Learn More sidebar.

IMPORTANT: The script force-quits Chrome, clones Profile 4 into a dedicated
automation user-data-dir, then launches THAT clone with --remote-debugging-port.
Using the real shared User Data path makes Chrome ignore debugging (page opens,
CDP never starts). A dedicated clone fixes that while keeping your login cookies.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import shutil
import socket
import subprocess
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path
from urllib.parse import urljoin, urlparse

from bs4 import BeautifulSoup, NavigableString, Tag
from markdownify import markdownify as html_to_md
from playwright.sync_api import TimeoutError as PlaywrightTimeout
from playwright.sync_api import sync_playwright

# ---------------------------------------------------------------------------
# Defaults
# ---------------------------------------------------------------------------

START_URL = (
    "https://www.geekyfrontend.in/learn/javascript-interview-kit/"
    "tricky-javascript-questions"
)

DEFAULT_OUT = Path(
    r"C:\Users\Avadhut\Desktop\OfficeDataGDriveSync\Obsidean"
    r"\Avadhut Notes FolderSync\Avadhut Notes Google Drive"
    r"\1. Web Development\3. JavaScript"
    r"\Geeky Frontend Courses Backup\Javascript Interview Kit"
)

SCRIPT_DIR = Path(__file__).resolve().parent
CHROME_USER_DATA = Path.home() / "AppData" / "Local" / "Google" / "Chrome" / "User Data"
PROFILE_DIR = "Profile 4"
PROFILE_SRC = CHROME_USER_DATA / PROFILE_DIR
# Dedicated clone — required so --remote-debugging-port is honored
AUTOMATION_USER_DATA = SCRIPT_DIR / ".chrome-cdp-profile"
CHROME_EXE = Path(r"C:\Program Files\Google\Chrome\Application\chrome.exe")
CDP_PORT = 9222
CDP_URL = f"http://127.0.0.1:{CDP_PORT}"

# Selectors — tuned for geekyfrontend.in lesson pages; adjust if DOM changes
SEL_TITLE = "h1"
SEL_MAIN = "main, article, [class*='lesson'], [class*='content']"
SEL_LEARN_MORE = "aside, [class*='learn'], [class*='sidebar']"
SEL_NEXT = (
    "a:has-text('Next'), a[aria-label*='Next' i], "
    "a:has-text('next topic'), a:has-text('Next topic')"
)


def slugify(text: str, max_len: int = 80) -> str:
    text = text.strip().lower()
    text = re.sub(r"[^\w\s-]", "", text)
    text = re.sub(r"[\s_-]+", "-", text).strip("-")
    return (text or "untitled")[:max_len]


def safe_filename(name: str) -> str:
    name = re.sub(r'[<>:"/\\|?*]', "-", name)
    return name.strip(" .") or "untitled"


def abs_url(base: str, href: str | None) -> str | None:
    if not href:
        return None
    href = href.strip()
    if href.startswith("data:"):
        return href
    return urljoin(base, href)


def download_bytes(page, url: str) -> bytes | None:
    """Fetch image bytes via the browser context (keeps auth cookies)."""
    if url.startswith("data:"):
        # data:image/...;base64,...
        try:
            header, b64 = url.split(",", 1)
            import base64

            return base64.b64decode(b64)
        except Exception:
            return None
    try:
        resp = page.context.request.get(url, timeout=30000)
        if resp.ok:
            return resp.body()
        print(f"  ! image HTTP {resp.status}: {url}")
    except Exception as exc:
        print(f"  ! image fetch failed: {url} ({exc})")
    return None


def image_ext(url: str, content_type: str | None = None) -> str:
    path = urlparse(url).path.lower()
    for ext in (".png", ".jpg", ".jpeg", ".gif", ".webp", ".svg"):
        if path.endswith(ext):
            return ext if ext != ".jpeg" else ".jpg"
    if content_type:
        ct = content_type.lower()
        if "png" in ct:
            return ".png"
        if "jpeg" in ct or "jpg" in ct:
            return ".jpg"
        if "gif" in ct:
            return ".gif"
        if "webp" in ct:
            return ".webp"
        if "svg" in ct:
            return ".svg"
    return ".png"


def pick_main_and_learn_more(soup: BeautifulSoup) -> tuple[Tag | None, Tag | None]:
    """
    Heuristic: main article is the largest text block with an h1;
    Learn More is a sidebar containing that heading text.
    """
    learn_more = None
    for el in soup.find_all(["aside", "section", "div", "nav"]):
        text = el.get_text(" ", strip=True).lower()
        # Prefer the Learn More panel, not the whole page
        if text.startswith("learn more") or (
            "learn more" in text[:40] and ("articles" in text or "videos" in text or "mdn" in text)
        ):
            # Prefer smaller dedicated panels
            if learn_more is None or len(el.get_text()) < len(learn_more.get_text()):
                # Skip huge containers
                if len(el.get_text()) < 8000:
                    learn_more = el

    main = (
        soup.find("article")
        or soup.find("main")
        or soup.find(attrs={"role": "main"})
    )
    if main is None:
        # Fall back: container that holds the page h1
        h1 = soup.find("h1")
        if h1:
            for parent in h1.parents:
                if parent.name in ("div", "section", "main", "article"):
                    classes = " ".join(parent.get("class") or []).lower()
                    if any(k in classes for k in ("content", "lesson", "article", "prose", "markdown")):
                        main = parent
                        break
            if main is None and h1.parent:
                main = h1.find_parent(["div", "section", "main", "article"]) or h1.parent

    # If learn_more is nested inside main, detach a copy conceptually later
    return main, learn_more


def clean_cloned_main(main: Tag, learn_more: Tag | None) -> Tag:
    """Remove nav chrome / learn-more / buttons from a cloned main tree."""
    clone = BeautifulSoup(str(main), "html.parser")
    root = clone.body.contents[0] if clone.body and clone.body.contents else clone

    # Drop obvious non-content UI
    for sel in [
        "nav",
        "header",
        "footer",
        "button",
        "[class*='progress']",
        "[class*='bookmark']",
        "[class*='sidebar']",
        "[aria-label*='Bookmark' i]",
    ]:
        for el in root.select(sel):
            el.decompose()

    # Remove Learn More block if it was inside main
    if learn_more is not None:
        lm_text = learn_more.get_text(" ", strip=True)[:80]
        for el in root.find_all(["aside", "section", "div"]):
            t = el.get_text(" ", strip=True)
            if t.startswith("LEARN MORE") or t.startswith("Learn more") or (
                lm_text and t.startswith(lm_text[:40])
            ):
                el.decompose()
                break

    # Remove Next / Prev navigation footers inside main
    for a in root.find_all("a"):
        label = (a.get_text(" ", strip=True) or "").lower()
        aria = (a.get("aria-label") or "").lower()
        if label.startswith("next") or label.startswith("previous") or label.startswith("prev"):
            # remove the wrapping nav row if possible
            parent = a.parent
            if parent and parent.name in ("div", "nav", "section"):
                sibling_links = parent.find_all("a")
                if len(sibling_links) <= 3:
                    parent.decompose()
                    continue
            a.decompose()
        elif "next" in aria or "previous" in aria or "prev" in aria:
            a.decompose()

    return root  # type: ignore[return-value]


def html_fragment_to_markdown(fragment: Tag | BeautifulSoup) -> str:
    md = html_to_md(
        str(fragment),
        heading_style="ATX",
        bullets="-",
        code_language_callback=lambda el: (
            (el.get("class") or [""])[0].replace("language-", "")
            if el.name == "code"
            else ""
        ),
        strip=["script", "style"],
    )
    # Tidy whitespace
    md = re.sub(r"\n{3,}", "\n\n", md).strip()
    return md


def win_long_path(path: Path) -> Path:
    """Avoid Windows MAX_PATH (260) failures on deep Google Drive folders."""
    resolved = path.resolve()
    s = str(resolved)
    if sys.platform == "win32" and not s.startswith("\\\\?\\"):
        if s.startswith("\\\\"):
            # UNC
            s = "\\\\?\\UNC\\" + s.lstrip("\\")
        else:
            s = "\\\\?\\" + s
        return Path(s)
    return resolved


def rewrite_images_to_vault(
    page,
    html_fragment: Tag,
    page_url: str,
    assets_dir: Path,
    note_slug: str,
    index: int = 1,
) -> Tag:
    """Download <img> into assets/ and rewrite src to Obsidian-relative paths."""
    assets_dir.mkdir(parents=True, exist_ok=True)
    for i, img in enumerate(html_fragment.find_all("img"), start=1):
        src = img.get("src") or img.get("data-src") or img.get("data-lazy-src")
        url = abs_url(page_url, src)
        if not url:
            continue
        data = download_bytes(page, url)
        if not data:
            continue
        digest = hashlib.sha1(url.encode("utf-8")).hexdigest()[:8]
        ext = image_ext(url)
        # Short names — long Google Drive paths hit Windows 260-char limit
        fname = f"i{index:02d}_{i:02d}_{digest}{ext}"
        out_path = assets_dir / fname
        try:
            win_long_path(out_path).write_bytes(data)
        except OSError as exc:
            print(f"  ! could not save image {fname}: {exc}")
            continue
        rel = f"assets/{fname}"
        alt = img.get("alt") or fname
        img["src"] = rel
        img["alt"] = alt
        if img.has_attr("srcset"):
            del img["srcset"]
    return html_fragment


def learn_more_to_markdown(learn_el: Tag | None, page_url: str) -> str:
    if learn_el is None:
        return ""

    lines: list[str] = ["## Learn More", ""]
    # Group by headings if present
    current_section = None
    seen_urls: set[str] = set()

    # Prefer structured extraction of links
    for child in learn_el.descendants:
        if not isinstance(child, Tag):
            continue
        if child.name in ("h1", "h2", "h3", "h4", "h5", "h6"):
            title = child.get_text(" ", strip=True)
            if title.lower() == "learn more":
                continue
            current_section = title
            lines.append(f"### {title}")
            lines.append("")
        elif child.name == "a" and child.get("href"):
            href = abs_url(page_url, child.get("href"))
            text = child.get_text(" ", strip=True) or href
            if not href or href in seen_urls:
                continue
            # Skip internal next/prev junk
            if "geekyfrontend.in/learn/" in href and href.rstrip("/").endswith(
                tuple()
            ):
                pass
            seen_urls.add(href)
            lines.append(f"- [{text}]({href})")

    # If almost empty, fall back to full conversion
    if len(seen_urls) == 0:
        md = html_fragment_to_markdown(learn_el)
        md = re.sub(r"^#+\s*Learn More\s*", "", md, flags=re.I).strip()
        return "## Learn More\n\n" + md if md else ""

    return "\n".join(lines).rstrip() + "\n"


def find_next_href(page, current_url: str) -> str | None:
    """Locate the bottom Next lesson link."""
    # Try Playwright locators first
    candidates = [
        page.get_by_role("link", name=re.compile(r"^\s*Next\b", re.I)),
        page.locator("a").filter(has_text=re.compile(r"^\s*Next(\s|$)", re.I)),
        page.locator("a[aria-label*='Next' i]"),
    ]
    for loc in candidates:
        try:
            if loc.count() == 0:
                continue
            # Prefer the last match (bottom of page)
            el = loc.nth(loc.count() - 1)
            href = el.get_attribute("href")
            if href:
                url = abs_url(current_url, href)
                if url and url.rstrip("/") != current_url.rstrip("/"):
                    return url
        except Exception:
            continue

    # DOM fallback
    href = page.evaluate(
        """() => {
          const links = [...document.querySelectorAll('a[href]')];
          const nexts = links.filter(a => {
            const t = (a.textContent || '').trim().toLowerCase();
            const aria = (a.getAttribute('aria-label') || '').toLowerCase();
            return t === 'next' || t.startsWith('next ') || aria.includes('next');
          });
          if (!nexts.length) return null;
          return nexts[nexts.length - 1].href;
        }"""
    )
    if href and href.rstrip("/") != current_url.rstrip("/"):
        return href
    return None


def extract_meta(soup: BeautifulSoup) -> dict:
    meta = {}
    h1 = soup.find("h1")
    meta["title"] = h1.get_text(" ", strip=True) if h1 else "Untitled"
    body_text = soup.get_text(" ", strip=True)

    m = re.search(r"(\d+\s*min\s*read)", body_text, re.I)
    if m:
        meta["read_time"] = m.group(1)
    m = re.search(r"Updated\s+([A-Za-z0-9\s]+)", body_text, re.I)
    if m:
        meta["updated"] = m.group(1).strip()
    m = re.search(r"Topic\s+(\d+)\s+of\s+(\d+)", body_text, re.I)
    if m:
        meta["topic"] = f"Topic {m.group(1)} of {m.group(2)}"
        meta["topic_num"] = int(m.group(1))
    return meta


def build_note_markdown(
    meta: dict,
    source_url: str,
    body_md: str,
    learn_md: str,
    course: str = "JavaScript Interview Kit",
) -> str:
    title = meta.get("title") or "Untitled"
    bits = []
    if meta.get("read_time"):
        bits.append(meta["read_time"])
    if meta.get("updated"):
        bits.append(f"Updated {meta['updated']}")
    if meta.get("topic"):
        bits.append(meta["topic"])

    tag = slugify(course)
    lines = [
        "---",
        f'title: "{title.replace(chr(34), chr(39))}"',
        f"source: {source_url}",
        f"course: {course}",
        f"tags: [geeky-frontend, {tag}]",
        "---",
        "",
        f"# {title}",
        "",
    ]
    if bits:
        lines.append("*" + " · ".join(bits) + "*")
        lines.append("")
    lines.append(f"**Source:** [{source_url}]({source_url})")
    lines.append("")
    lines.append("---")
    lines.append("")
    lines.append(body_md.strip())
    lines.append("")
    if learn_md.strip():
        lines.append("---")
        lines.append("")
        lines.append(learn_md.strip())
        lines.append("")
    return "\n".join(lines).rstrip() + "\n"


def wait_for_lesson(page) -> None:
    page.wait_for_load_state("domcontentloaded")
    try:
        page.wait_for_selector("h1", timeout=20000)
    except PlaywrightTimeout:
        pass
    # Give client-rendered content a moment
    time.sleep(1.2)


def scrape_lesson(
    page, url: str, out_dir: Path, index: int, course: str = "JavaScript Interview Kit"
) -> dict:
    print(f"\n[{index}] {url}")
    page.goto(url, wait_until="domcontentloaded", timeout=60000)
    wait_for_lesson(page)

    html = page.content()
    soup = BeautifulSoup(html, "html.parser")
    meta = extract_meta(soup)
    title = meta["title"]
    topic_num = meta.get("topic_num") or index
    slug = slugify(title)
    note_name = f"{topic_num:02d}-{slug}"
    print(f"    title: {title}")

    main, learn_more = pick_main_and_learn_more(soup)
    if main is None:
        raise RuntimeError("Could not find main lesson content on page")

    cleaned = clean_cloned_main(main, learn_more)
    assets_dir = out_dir / "assets"
    assets_dir.mkdir(parents=True, exist_ok=True)
    cleaned = rewrite_images_to_vault(
        page, cleaned, url, assets_dir, note_name, index=index
    )

    body_md = html_fragment_to_markdown(cleaned)
    # Drop duplicate H1 if markdownify kept it (we already print # title)
    body_md = re.sub(rf"^#\s+{re.escape(title)}\s*\n+", "", body_md)

    learn_md = learn_more_to_markdown(learn_more, url)

    note = build_note_markdown(meta, url, body_md, learn_md, course=course)
    note_path = out_dir / f"{safe_filename(note_name)}.md"
    win_long_path(note_path).write_text(note, encoding="utf-8")
    print(f"    saved: {note_path.name}")

    next_url = find_next_href(page, url)
    if next_url:
        print(f"    next:  {next_url}")
    else:
        print("    next:  (none — end of course or selector miss)")

    return {
        "index": index,
        "title": title,
        "url": url,
        "file": str(note_path),
        "next": next_url,
    }


def load_manifest(out_dir: Path) -> dict:
    path = out_dir / "_backup_manifest.json"
    if not path.exists():
        return {"lessons": []}
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except Exception:
        return {"lessons": []}


def resume_start(out_dir: Path, default_start: str) -> tuple[str, int, list]:
    """
    Continue after last successful lesson.
    Returns (start_url, next_index, prior_results).
    """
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
    print(f"Resuming from lesson {start_index}:\n  {nxt}")
    return nxt, start_index, lessons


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
    """Force-quit every chrome.exe. Required so debugging flags are not ignored."""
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
    """
    Copy Profile 4 → .chrome-cdp-profile/Default so we can launch a dedicated
    user-data-dir that honors --remote-debugging-port (and keeps login cookies).

    Also copies parent User Data/Local State — required to decrypt Chrome cookies
    on Windows. Without it, Geeky Frontend will always ask you to log in again.
    """
    if not PROFILE_SRC.exists():
        raise FileNotFoundError(f"Chrome {PROFILE_DIR} not found: {PROFILE_SRC}")

    dest_default = AUTOMATION_USER_DATA / "Default"
    AUTOMATION_USER_DATA.mkdir(parents=True, exist_ok=True)

    marker = AUTOMATION_USER_DATA / ".synced_from_profile4"
    need_sync = force or not dest_default.exists() or not marker.exists()

    if not need_sync:
        # Re-sync cookies if Profile 4 cookies are newer than our clone
        src_cookies = PROFILE_SRC / "Network" / "Cookies"
        dst_cookies = dest_default / "Network" / "Cookies"
        if src_cookies.exists() and (
            not dst_cookies.exists()
            or src_cookies.stat().st_mtime > dst_cookies.stat().st_mtime
        ):
            need_sync = True
        # Also re-sync if Local State is missing (cookies won't decrypt)
        if not (AUTOMATION_USER_DATA / "Local State").exists():
            need_sync = True

    if need_sync:
        print(f"Cloning Chrome {PROFILE_DIR} → automation profile (login cookies)...")
        print(f"  from: {PROFILE_SRC}")
        print(f"  to:   {dest_default}")
        dest_default.mkdir(parents=True, exist_ok=True)
        # Prefer robocopy on Windows (handles locked/long paths better)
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
            if dest_default.exists():
                shutil.rmtree(dest_default, ignore_errors=True)
            shutil.copytree(
                PROFILE_SRC,
                dest_default,
                ignore=shutil.ignore_patterns(
                    "Cache", "Code Cache", "GPUCache", "Service Worker", "ShaderCache"
                ),
                dirs_exist_ok=True,
            )

        # Cookie decryption key lives in parent Local State (not inside Profile 4)
        local_state_src = CHROME_USER_DATA / "Local State"
        local_state_dst = AUTOMATION_USER_DATA / "Local State"
        if local_state_src.exists():
            shutil.copy2(local_state_src, local_state_dst)
            print("  copied Local State (cookie encryption key)")
        else:
            print("  WARNING: Local State missing — site may ask you to log in")

        marker.write_text(
            f"source={PROFILE_SRC}\nsynced={time.time()}\nlocal_state=1\n",
            encoding="utf-8",
        )
        print("Profile clone ready.")
    else:
        print(f"Using existing automation profile: {AUTOMATION_USER_DATA}")
        # Keep Local State present even on reuse
        local_state_src = CHROME_USER_DATA / "Local State"
        local_state_dst = AUTOMATION_USER_DATA / "Local State"
        if local_state_src.exists() and not local_state_dst.exists():
            shutil.copy2(local_state_src, local_state_dst)

    clear_singleton_locks(AUTOMATION_USER_DATA)
    clear_singleton_locks(dest_default)
    return AUTOMATION_USER_DATA


def looks_like_lesson_page(page, expected_url: str) -> bool:
    url = (page.url or "").lower()
    if "/learn/" not in url:
        return False
    if any(x in url for x in ("/login", "/signin", "/sign-in", "/dashboard")):
        # dashboard is not a lesson
        if "/dashboard" in url:
            return False
    try:
        return page.locator("h1").count() > 0
    except Exception:
        return False


def wait_for_manual_login(page, start_url: str) -> None:
    """
    Let the user finish login in the automation Chrome window, then continue.
    After login Geeky often lands on dashboard — we re-open the lesson URL.
    """
    print()
    print("=" * 60)
    print("ACTION NEEDED IN THE CHROME WINDOW")
    print("  1. If the site asks to log in — log in now (Profile 4 account).")
    print("  2. Wait until you see the dashboard or any logged-in page.")
    print("  3. Come back HERE and press Enter — backup will open the lesson")
    print("     and start saving notes automatically.")
    print(f"  Lesson URL: {start_url}")
    print("=" * 60)
    try:
        input(">>> Press Enter after you are logged in... ")
    except EOFError:
        # Non-interactive shell — just wait a bit
        print("No stdin — waiting 20s for manual login...")
        time.sleep(20)

    print(f"Opening lesson page...\n  {start_url}")
    page.goto(start_url, wait_until="domcontentloaded", timeout=60000)
    wait_for_lesson(page)
    time.sleep(1.0)

    # One retry if still on login/dashboard
    url = (page.url or "").lower()
    if "/login" in url or "/signin" in url or "/sign-in" in url or "/dashboard" in url:
        print(f"Still on {page.url} — trying lesson URL again...")
        page.goto(start_url, wait_until="domcontentloaded", timeout=60000)
        wait_for_lesson(page)
        time.sleep(1.0)

    if not looks_like_lesson_page(page, start_url):
        print()
        print("WARNING: This does not look like a lesson page yet.")
        print(f"  current URL: {page.url}")
        print("  Log in / open the lesson in Chrome, then press Enter again.")
        try:
            input(">>> Press Enter when the lesson is visible... ")
        except EOFError:
            time.sleep(10)
        page.goto(start_url, wait_until="domcontentloaded", timeout=60000)
        wait_for_lesson(page)

    print(f"Lesson page ready: {page.url}")


def read_devtools_active_port(user_data_dir: Path) -> int | None:
    port_file = user_data_dir / "DevToolsActivePort"
    if not port_file.exists():
        return None
    try:
        first = port_file.read_text(encoding="utf-8").splitlines()[0].strip()
        return int(first)
    except Exception:
        return None


def start_chrome_with_cdp(start_url: str, port: int = CDP_PORT) -> subprocess.Popen:
    """
    Launch a dedicated Profile-4 clone with remote debugging.
    Never launch against the live shared User Data dir — Chrome will open the
    page in an existing process and ignore --remote-debugging-port.
    """
    if not CHROME_EXE.exists():
        raise FileNotFoundError(f"Chrome not found at {CHROME_EXE}")

    user_data = sync_profile4_into_automation_dir(force=False)

    if port_open("127.0.0.1", port) and not chrome_already_debugging():
        raise RuntimeError(
            f"Port {port} is in use but not serving Chrome DevTools. "
            f"Close whatever is using that port, or pass --cdp-port."
        )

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
    print("Launching automation Chrome (Profile 4 clone) with remote debugging...")
    print(f"  exe:      {CHROME_EXE}")
    print(f"  userData: {user_data}")
    print(f"  cdp:      http://127.0.0.1:{port}")

    creationflags = 0
    if sys.platform == "win32":
        creationflags = subprocess.CREATE_NEW_PROCESS_GROUP  # type: ignore[attr-defined]
    return subprocess.Popen(cmd, creationflags=creationflags)


def wait_for_cdp(port: int, user_data_dir: Path, timeout_s: float = 60.0) -> str:
    """Wait until DevTools HTTP endpoint answers; return cdp base URL."""
    cdp_url = f"http://127.0.0.1:{port}"
    deadline = time.time() + timeout_s
    while time.time() < deadline:
        if cdp_ready(cdp_url, timeout_s=0.8):
            return cdp_url
        discovered = read_devtools_active_port(user_data_dir)
        if discovered and discovered != port:
            alt = f"http://127.0.0.1:{discovered}"
            if cdp_ready(alt, timeout_s=0.8):
                print(f"DevTools listening on discovered port {discovered}")
                return alt
        time.sleep(0.4)
    raise RuntimeError(
        f"Chrome DevTools never became ready at {cdp_url}.\n"
        "The script must be able to kill chrome.exe and launch a dedicated clone.\n"
        "Open Task Manager → end all 'Google Chrome' tasks → re-run."
    )


def connect_browser(playwright, cdp_url: str = CDP_URL):
    print(f"Connecting Playwright over CDP → {cdp_url}")
    browser = playwright.chromium.connect_over_cdp(cdp_url)
    if not browser.contexts:
        raise RuntimeError("Connected to Chrome but found no browser contexts")
    context = browser.contexts[0]
    page = context.pages[0] if context.pages else context.new_page()
    return browser, context, page


def parse_args() -> argparse.Namespace:
    p = argparse.ArgumentParser(
        description="Backup Geeky Frontend JS Interview Kit to Obsidian Markdown"
    )
    p.add_argument("--start-url", default=START_URL, help="First lesson URL")
    p.add_argument(
        "--out",
        type=Path,
        default=DEFAULT_OUT,
        help="Obsidian course folder for .md notes",
    )
    p.add_argument(
        "--course",
        default="JavaScript Interview Kit",
        help="Course name for note frontmatter",
    )
    p.add_argument(
        "--max-pages",
        type=int,
        default=200,
        help="Safety cap on number of lessons to crawl",
    )
    p.add_argument(
        "--delay",
        type=float,
        default=0.8,
        help="Seconds to wait between lesson navigations",
    )
    p.add_argument(
        "--cdp-port",
        type=int,
        default=CDP_PORT,
        help="Chrome remote-debugging port (default 9222)",
    )
    p.add_argument(
        "--attach-only",
        action="store_true",
        help="Do not launch Chrome; attach to an already-debugging instance",
    )
    p.add_argument(
        "--refresh-profile",
        action="store_true",
        help="Re-clone Profile 4 into the automation user-data-dir",
    )
    p.add_argument(
        "--close-chrome",
        action="store_true",
        help="Quit the Chrome we launched when backup finishes",
    )
    p.add_argument(
        "--no-kill-chrome",
        action="store_true",
        help="Do not taskkill chrome.exe before launch (usually breaks CDP)",
    )
    p.add_argument(
        "--skip-login-wait",
        action="store_true",
        help="Do not pause for manual login (use when already logged in)",
    )
    p.add_argument(
        "--resume",
        action="store_true",
        help="Continue from last successful lesson in _backup_manifest.json",
    )
    return p.parse_args()


def main() -> int:
    global CDP_PORT, CDP_URL
    args = parse_args()
    CDP_PORT = args.cdp_port
    CDP_URL = f"http://127.0.0.1:{CDP_PORT}"

    out_dir: Path = args.out
    out_dir.mkdir(parents=True, exist_ok=True)
    (out_dir / "assets").mkdir(parents=True, exist_ok=True)

    start_url = args.start_url
    index = 1
    results: list = []
    if args.resume:
        start_url, index, results = resume_start(out_dir, args.start_url)

    print("Geeky Frontend -> Obsidian backup")
    print(f"  source profile: {PROFILE_DIR}")
    print(f"  automation dir: {AUTOMATION_USER_DATA}")
    print(f"  course:         {args.course}")
    print(f"  start:          {start_url}")
    print(f"  out:            {out_dir}")
    print()

    chrome_proc: subprocess.Popen | None = None
    launched_by_us = False
    active_cdp = CDP_URL

    if args.attach_only:
        if not chrome_already_debugging():
            print(
                f"No Chrome DevTools at {CDP_URL}.\n"
                "Start the automation Chrome first, or run without --attach-only.\n"
            )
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
                chrome_proc = start_chrome_with_cdp(start_url, port=CDP_PORT)
                launched_by_us = True
                active_cdp = wait_for_cdp(
                    CDP_PORT, AUTOMATION_USER_DATA, timeout_s=60.0
                )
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
                    print(f"Already visited {url} — stopping to avoid a loop.")
                    break
                visited.add(norm)

                try:
                    info = scrape_lesson(
                        page, url, out_dir, index, course=args.course
                    )
                except Exception as exc:
                    print(f"    ERROR on lesson {index}: {exc}")
                    print("    Stopping. Re-run with --resume to continue after fix.")
                    break

                results.append(info)
                # Persist after each lesson so crash/resume is safe
                manifest_path = out_dir / "_backup_manifest.json"
                manifest_path.write_text(
                    json.dumps(
                        {
                            "course": args.course,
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
            manifest_path = out_dir / "_backup_manifest.json"
            manifest_path.write_text(
                json.dumps(
                    {
                        "course": args.course,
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
            print(f"Done. Saved {len(results)} lesson note(s) to:\n  {out_dir}")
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
