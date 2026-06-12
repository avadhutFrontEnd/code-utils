# Scribd Tools — Reference & Regeneration Guide

> **Status:** Automation scripts removed (CAPTCHA blocked batch download). PDFs kept in `scribd_downloads/`.  
> **Download tracker (live):** `Avadhut Notes Google Drive/Scribd Downloads.md`

---

## What actually worked (manual download)

1. Open [scribd.com/saved](https://www.scribd.com/saved) while logged in
2. For each document, copy its URL
3. Replace domain: `www.scribd.com` → `scribd.vdownloaders.com`  
   Example:  
   `https://www.scribd.com/document/123456/My-Doc` →  
   `https://scribd.vdownloaders.com/document/123456/My-Doc`
4. Open that URL in Chrome
5. Complete Cloudflare CAPTCHA → click **Download PDF**
6. Save PDF to `scribd_downloads/`

**Important:** Use `scribd.vdownloaders.com` (no `www` — `www.scribd.vdownloaders.com` does not exist).

---

## Current folder layout (after cleanup)

```
Scribd-Batch-Downloader/
├── SCRIBD-TOOLS-REFERENCE.md    ← this file (regenerate scripts from here)
└── scribd_downloads/            ← your PDFs (DO NOT DELETE)
    ├── Java-Spring-Boot/
    ├── Height-Growth/
    ├── Seduction-Sexual-Health/
    ├── Testosterone-Men's-Health/
    ├── Fitness-Exercise/
    ├── Self-Improvement-Psychology/
    ├── Health-Wellness/
    ├── Linux-DevOps/
    └── Other/
```

---

## Regenerate scripts (if needed later)

### 1. Install dependencies

```powershell
cd "C:\Users\Avadhut\Downloads\Scribd-Batch-Downloader"
pip install playwright
python -m playwright install chromium
```

### 2. Create files from code sections below

| File | Purpose |
|------|---------|
| `scribd_batch_download.py` | Scrape Scribd saved + batch download via vdownloaders |
| `organize_downloads.py` | Sort PDFs into category folders + update tracker md |
| `requirements.txt` | `playwright>=1.40.0` |

### 3. Run organize (after manual downloads)

```powershell
python organize_downloads.py
```

Updates: `Avadhut Notes Google Drive/Scribd Downloads.md`

---

## Known issues (automation)

| Issue | Cause | Fix |
|-------|-------|-----|
| `ERR_NAME_NOT_RESOLVED` | Used `www.scribd.vdownloaders.com` | Use `scribd.vdownloaders.com` |
| Download fails on short URLs | Missing title slug in URL | Full URL required: `/doc/ID/Title-Slug` |
| CAPTCHA loop | Cloudflare Turnstile blocks Playwright | Manual download only |
| Reset script hangs | Resolving 97 URLs over network | Use instant reset (no URL resolve) |

---

## Scribd saved URLs (97 documents)

Saved list — use for scrape/compare or regenerate `scribd_saved_urls.json`:

```json
[
  "https://www.scribd.com/doc/146023537/Female-Orgasm-Mastery-Workbook-Manual",
  "https://www.scribd.com/doc/279666886/Text-Message-Seduction",
  "https://www.scribd.com/doc/288966459/The-Huge-Load-Formula",
  "https://www.scribd.com/doc/293020990/The-Sexual-Activation-Blueprint-v3",
  "https://www.scribd.com/doc/295133419/The-Sex-Muscle-Workout-for-Men",
  "https://www.scribd.com/doc/46953354/Rh033-RedHat-Linux-Essentials",
  "https://www.scribd.com/doc/54912471/Seduction-Secrets",
  "https://www.scribd.com/doc/6693240/Height-Gain-Exercises",
  "https://www.scribd.com/document/1036581775/Microfracturing-Skyscraper-Method",
  "https://www.scribd.com/document/138046683/growing-up",
  "https://www.scribd.com/document/223594009/Ultimate-Mens-Secret",
  "https://www.scribd.com/document/244610874/Height-increase-routine",
  "https://www.scribd.com/document/259750508/164-Java-Interview-Questions-by-Nageswara-Rao-JAVAbyNATARAJ",
  "https://www.scribd.com/document/346557300/Arogya-Prakash",
  "https://www.scribd.com/document/373723350/big-testicles-ebook-pdf",
  "https://www.scribd.com/document/373826441/29-Best-Exercises-to-Increase-Height",
  "https://www.scribd.com/document/384323106/6-Ways-to-Keep-Getting-Stronger",
  "https://www.scribd.com/document/403791183/101-Ways-to-Increase-Testosterone-Naturally",
  "https://www.scribd.com/document/409674256/Grow-Taller-4-Idiots-PDF-eBook-Exercise-Free-Download-Full-Version-Darwin-Smith",
  "https://www.scribd.com/document/414572567/100-Ways-To-Increase-Testosterone-pdf-pdf",
  "https://www.scribd.com/document/422831247/The-Two-Most-Popular-Male-Enhancement-Myths",
  "https://www.scribd.com/document/433833624/The-Pornstar-Volume-Guide-Updated-20180510",
  "https://www.scribd.com/document/44257163/7010850-Bionic-Jumping-Power",
  "https://www.scribd.com/document/442690367/howtogrowtaller",
  "https://www.scribd.com/document/458325143/SpringBootNit",
  "https://www.scribd.com/document/468807487/seduce-guide",
  "https://www.scribd.com/document/487877604/NIT-Spring-Boot",
  "https://www.scribd.com/document/505698804/InstantOrgasams",
  "https://www.scribd.com/document/506027449/Sex-Positions-Guide-and-Dirty-Talk-the-Beginners-Guide-to-Discovering-New-Emotions-and-Increasing-Intimacy-Through-29-Exciting-Positions-Spice-Up",
  "https://www.scribd.com/document/513735887/W-Williams-James-How-to-Read-People-Like-a-Book-a-Guide-to-Speed-Reading-People-Understand-Body-Language-and-Emotions-Decode-Intentions-And-Co",
  "https://www.scribd.com/document/515298350/Dark-Psychology-6-Books-in-1-2020",
  "https://www.scribd.com/document/515449909/The-Complete-Guide-to-Enlargement-and-Enhancement",
  "https://www.scribd.com/document/526912783/The-Art-of-Persuasion-Winning-Without-Intimidation-PDF-Room",
  "https://www.scribd.com/document/531389837/Height-improvement-guide",
  "https://www.scribd.com/document/534765820/Strengthening-and-Rehabilitation-Exercises-for-the-Quadriceps",
  "https://www.scribd.com/document/543318050/Penis-Enlargement-Get-Your-Penis-Bigger-Naturally-Learn-Time-Tested-Techniques-and-Routines-Last-Longer-in-Bed-And-Achieve-Supernatural-Performanc",
  "https://www.scribd.com/document/550973003/Limb-Experiments",
  "https://www.scribd.com/document/554688190/How-to-Enlarge-Penis-Naturally-the-Extreme-Penis-Booster-SSEC",
  "https://www.scribd.com/document/559085696/365-Days-With-Self-Discipline-365-Life-Altering-Thoughts-on-Self-Control-Mental-Resilience-And-Success-PDFDrive",
  "https://www.scribd.com/document/579334188/Wolf-Method-Novice-to-Intermediate-Transition",
  "https://www.scribd.com/document/612818856/PDF-Vertcode-Elite-Phase-1-Compress",
  "https://www.scribd.com/document/616782930/The-Art-of-Letting-GO-Damon-Zahariades",
  "https://www.scribd.com/document/617910242/HOW-TO-TALK-TO-Anyone",
  "https://www.scribd.com/document/653692600/Free-Height-Method",
  "https://www.scribd.com/document/662531449/12-Rules-for-Life-by-Jordan-Peterson",
  "https://www.scribd.com/document/665882213/The-5-Inch-Height-Gain-6ft6-Method",
  "https://www.scribd.com/document/667667715/4-Strategies-to-Triple-Your-Testosterone-Learn-How-To-Boost-Testosterone-Naturally",
  "https://www.scribd.com/document/673141621/JavaInterviewE-Book",
  "https://www.scribd.com/document/693628211/HORSE-PENIS-eBook-1",
  "https://www.scribd.com/document/698071886/NBAHeightGain-1",
  "https://www.scribd.com/document/699723555/Gumbi-Mode-4-4",
  "https://www.scribd.com/document/700558384/6FT6-Method",
  "https://www.scribd.com/document/702358625/48-Laws-of-Power-The-Robert-Greene-Joost-Elffers",
  "https://www.scribd.com/document/703713424/SupeHeightheight-Super-Charge",
  "https://www.scribd.com/document/704077228/How-to-Grow-Your-Penis-2-Inches-in-90-Days-1",
  "https://www.scribd.com/document/705011793/PDF-the-5-Inch-Height-Gain-6ft6-Method-Compress",
  "https://www.scribd.com/document/709343586/3-How-to-Get-a-Girlfriend-or-Fuckbuddy-in-1-Week-Flat-With-Social-Engineering",
  "https://www.scribd.com/document/713267600/Gumbi-Mode-TALLER-BIGGER-FASTER",
  "https://www.scribd.com/document/715379920/Height-Maxing",
  "https://www.scribd.com/document/717424191/HEIGHT-MAXXING-REDPILL-BY-GLOWUPCOURSE-2024-08-03-02-37-46",
  "https://www.scribd.com/document/718101075/6ft6-Method-GUIDE-1",
  "https://www.scribd.com/document/724820414/5-6235334809099436294",
  "https://www.scribd.com/document/730505740/40-Best-Exercises-to-Increase-Height",
  "https://www.scribd.com/document/735332722/Program-Grow-in-Height",
  "https://www.scribd.com/document/736317219/Microfracturing-Skyscraper-Method",
  "https://www.scribd.com/document/738380128/WOLF-EXO-2-0-4",
  "https://www.scribd.com/document/739348503/John-Technique-Skyscraper-Method",
  "https://www.scribd.com/document/752064968/Brutal2-0",
  "https://www.scribd.com/document/755938341/Wolf-Method",
  "https://www.scribd.com/document/755981699/Java-600-Interview-Questions",
  "https://www.scribd.com/document/756198965/101-Java-SpringBoot-Interview-Questions",
  "https://www.scribd.com/document/773317179/tree-method-height",
  "https://www.scribd.com/document/791539153/Micro-fractures-routine",
  "https://www.scribd.com/document/803878798/Microservices-Raghu",
  "https://www.scribd.com/document/806840659/8-Inch-Wood",
  "https://www.scribd.com/document/808828218/Monster-101",
  "https://www.scribd.com/document/808937122/PEAK-METHOD",
  "https://www.scribd.com/document/810617764/MAASAI-JUMP",
  "https://www.scribd.com/document/819000757/The-Secret-to-Increase-Your-Height-E-book",
  "https://www.scribd.com/document/826010532/Height-Growth-Plan",
  "https://www.scribd.com/document/829052477/YA496QoVBbC2tbMOyuRu2-Giant-Methods",
  "https://www.scribd.com/document/834574886/Bullet-Proof-Ankles",
  "https://www.scribd.com/document/840264633/Height-Peak-Method",
  "https://www.scribd.com/document/850459359/Core-Java-by-Ashok-Pate",
  "https://www.scribd.com/document/860840449/FREE-Heightmaxxing-Guide",
  "https://www.scribd.com/document/8658482/Shinbone-Routine",
  "https://www.scribd.com/document/878878379/Spring-Boot-Interview-Questions",
  "https://www.scribd.com/document/896166758/HEIGHTMAXX-Ultimate-Supplement-Guide-1",
  "https://www.scribd.com/document/898187851/module-7",
  "https://www.scribd.com/document/898520946/Dataimagepng-Base64-Ivborw0kggoaaaansuheugaaabcaaaagcayaaad5veo1aaamrkleqvr4aqbdaklap93cfehl3lz97dffxf4b5-Cfphx4eb-Jgiot4uf-Lhfi4t4md-Igvhod4r-Cfpgxv",
  "https://www.scribd.com/document/919478729/H-method",
  "https://www.scribd.com/document/920220658/Height-188cm-Kovid-Lanjewar-Full",
  "https://www.scribd.com/document/937151440/Egal-Method-Height-Growth",
  "https://www.scribd.com/document/980217622/Dragon-Method",
  "https://www.scribd.com/document/986124516/SpringBoot-by-ByteMart-1",
  "https://www.scribd.com/document/990513780/Guide-to-Clear-Spring-Boot-Microservice-Interview",
  "https://www.scribd.com/presentation/697490373/Maasai-Jumps-Skyscraper-Method-3"
]
```

---

## requirements.txt

```
playwright>=1.40.0
```

---

## organize_downloads.py

**Run:** python organize_downloads.py

`python
"""
Organize scribd_downloads by category and update Scribd Downloads.md tracker.
Run: python organize_downloads.py
"""

import json
import re
import shutil
from datetime import datetime
from difflib import SequenceMatcher
from pathlib import Path
from urllib.parse import urlparse

DOWNLOADS_DIR = Path(r"C:\Users\Avadhut\Downloads\Scribd-Batch-Downloader\scribd_downloads")
URLS_FILE = Path(r"C:\Users\Avadhut\Downloads\Scribd-Batch-Downloader\scribd_saved_urls.json")
TRACKER_MD = Path(
    r"C:\Users\Avadhut\Desktop\OfficeDataGDriveSync\Obsidean\Avadhut Notes FolderSync"
    r"\Avadhut Notes Google Drive\Scribd Downloads.md"
)

# Category rules — first match wins (order matters)
CATEGORY_RULES = [
    ("Java & Spring Boot", [
        r"\bjava\b", r"spring", r"springboot", r"microservice", r"module-7", r"module 7",
        r"byte.?mart", r"core-java", r"interview.?question",
    ]),
    ("Linux & DevOps", [r"redhat", r"linux", r"rh033"]),
    ("Height & Growth", [
        r"height", r"taller", r"grow.?tall", r"6ft6", r"6-ft6", r"heightmaxx", r"limb",
        r"microfractur", r"micro-fractur", r"maasai", r"skyscraper", r"vertcode", r"\bwolf\b",
        r"gumbi", r"nbaheight", r"tree-method", r"dragon-method", r"egal-method", r"brutal",
        r"giant-method", r"shinbone", r"peak-method", r"\bh-method\b", r"howtogrowtaller",
        r"height-peak", r"height-max", r"free-height", r"program-grow", r"kovid",
        r"height-mog", r"goliath", r"height-hacking", r"john-technique", r"supeheight",
        r"5-inch-height", r"height-188", r"height-growth", r"height-improvement",
        r"height-increase", r"height-gain", r"limb-experiment", r"bionic-jump",
        r"tc-official", r"free-guide", r"full-guide-about-how-i-grew", r"grow-taller-success",
        r"microfracturing-skyscraper", r"maasai-jump", r"pdf-the-5-inch",
    ]),
    ("Testosterone & Men's Health", [
        r"testosterone", r"testicle", r"ultimate-men", r"mens-secret", r"101-ways-to-increase",
        r"100-ways-to-increase", r"4-strategies-to-triple",
    ]),
    ("Seduction & Sexual Health", [
        r"seduction", r"seduce", r"orgasm", r"sexual", r"sex-position", r"sex-muscle",
        r"pornstar", r"penis", r"enlargement", r"enhancement", r"instantorgasam",
        r"huge-load", r"girlfriend", r"fuckbuddy", r"social-engineering", r"text-message",
        r"8-inch-wood", r"horse-penis", r"male-enhancement", r"volume-guide",
    ]),
    ("Fitness & Exercise", [
        r"exercise", r"workout", r"quadriceps", r"hamstring", r"ankle", r"strengthening",
        r"getting-stronger", r"bullet-proof", r"rehabilitation",
    ]),
    ("Self-Improvement & Psychology", [
        r"48-laws", r"12-rules", r"dark-psychology", r"discipline", r"persuasion",
        r"read-people", r"how-to-talk", r"letting-go", r"jordan-peterson", r"monster-101",
    ]),
    ("Health & Wellness", [r"arogya", r"growing-up", r"prakash"]),
]

DEFAULT_CATEGORY = "Other"


def slug_from_url(url: str) -> tuple[str, str, str]:
    parsed = urlparse(url)
    parts = [p for p in parsed.path.split("/") if p]
    doc_id = parts[1] if len(parts) >= 2 else "unknown"
    title_slug = parts[2] if len(parts) >= 3 else doc_id
    title = title_slug.replace("-", " ")
    return doc_id, title, url


def normalize(text: str) -> str:
    text = text.lower().strip()
    text = re.sub(r"\.pdf$", "", text, flags=re.I)
    text = re.sub(r"[^a-z0-9]+", " ", text)
    return " ".join(text.split())


def similarity(a: str, b: str) -> float:
    na, nb = normalize(a), normalize(b)
    if na == nb:
        return 1.0
    if na in nb or nb in na:
        return 0.92
    return SequenceMatcher(None, na, nb).ratio()


def categorize(title: str, url: str = "") -> str:
    combined = normalize(f"{title} {url}")
    combined = combined.replace(" ", "-")
    for category, patterns in CATEGORY_RULES:
        for pat in patterns:
            if re.search(pat, combined, re.I):
                return category
    return DEFAULT_CATEGORY


def folder_name(category: str) -> str:
    return category.replace(" & ", "-").replace(" ", "-")


def load_scribd_entries() -> list[dict]:
    urls = json.loads(URLS_FILE.read_text(encoding="utf-8"))
    entries = []
    for i, url in enumerate(urls, 1):
        doc_id, title, _ = slug_from_url(url)
        entries.append({
            "num": i,
            "doc_id": doc_id,
            "title": title,
            "url": url,
            "category": categorize(title, url),
        })
    return entries


def list_pdf_files() -> list[Path]:
    return sorted(
        f for f in DOWNLOADS_DIR.iterdir()
        if f.is_file() and f.suffix.lower() == ".pdf"
    )


def match_files_to_entries(files: list[Path], entries: list[dict]) -> tuple[dict, list[Path]]:
    """Returns {entry_index: file_path} and list of unmatched extra files."""
    used_files = set()
    matches = {}

    for idx, entry in enumerate(entries):
        best_file = None
        best_score = 0.0
        for f in files:
            if f in used_files:
                continue
            score = similarity(f.stem, entry["title"])
            if score > best_score:
                best_score = score
                best_file = f
        if best_file and best_score >= 0.55:
            matches[idx] = best_file
            used_files.add(best_file)

    extras = [f for f in files if f not in used_files]
    return matches, extras


def move_files(matches: dict, entries: list[dict], extras: list[Path]) -> dict:
    """Move files into category folders. Returns {path: new_path}."""
    moved = {}

    for idx, filepath in matches.items():
        cat = entries[idx]["category"]
        dest_dir = DOWNLOADS_DIR / folder_name(cat)
        dest_dir.mkdir(exist_ok=True)
        dest = dest_dir / filepath.name
        if filepath.resolve() != dest.resolve():
            if dest.exists():
                dest = dest_dir / f"{filepath.stem}_copy{filepath.suffix}"
            shutil.move(str(filepath), str(dest))
        moved[str(filepath.name)] = str(dest.relative_to(DOWNLOADS_DIR))

    extra_dir = DOWNLOADS_DIR / "Extra-Downloads"
    extra_dir.mkdir(exist_ok=True)
    for filepath in extras:
        cat = categorize(filepath.stem)
        dest_dir = DOWNLOADS_DIR / folder_name(cat) if cat != DEFAULT_CATEGORY else extra_dir
        dest_dir.mkdir(exist_ok=True)
        dest = dest_dir / filepath.name
        if filepath.resolve() != dest.resolve():
            if dest.exists():
                dest = dest_dir / f"{filepath.stem}_copy{filepath.suffix}"
            shutil.move(str(filepath), str(dest))
        moved[str(filepath.name)] = str(dest.relative_to(DOWNLOADS_DIR))

    return moved


def build_tracker_md(entries: list[dict], matches: dict, extras: list[Path], moved: dict) -> str:
    now = datetime.now().strftime("%Y-%m-%d %H:%M")
    downloaded_count = len(matches) + len(extras)
    pending_count = len(entries) - len(matches)

    lines = [
        "# Scribd Download Tracker",
        "",
        "> Organized by category. Files in `scribd_downloads/<category>/`",
        "",
        f"**Last updated:** {now}  ",
        f"**Total saved on Scribd:** {len(entries)}  ",
        f"**Downloaded:** {len(matches)} from list + {len(extras)} extra = **{downloaded_count} total**  ",
        f"**Pending:** {pending_count}",
        "",
        "---",
        "",
    ]

    # Group entries by category
    by_category: dict[str, list] = {}
    for idx, entry in enumerate(entries):
        cat = entry["category"]
        by_category.setdefault(cat, []).append((idx, entry))

    # Add extras as a pseudo-category for table generation
    extra_entries = []
    for f in extras:
        rel = moved.get(f.name, f"Extra-Downloads/{f.name}")
        extra_entries.append({
            "title": f.stem,
            "category": categorize(f.stem),
            "file": rel,
            "url": "",
            "doc_id": "extra",
            "num": None,
        })

    category_order = [c for c, _ in CATEGORY_RULES] + [DEFAULT_CATEGORY, "Extra Downloads (not in Scribd list)"]

    for cat in category_order:
        items = by_category.get(cat, [])
        if not items and cat != "Extra Downloads (not in Scribd list)":
            continue

        if cat == "Extra Downloads (not in Scribd list)":
            cat_extras = [e for e in extra_entries]
            if not cat_extras:
                continue
            lines.extend([
                f"## {cat} ({len(cat_extras)})",
                "",
                "| # | Title | File | Category | Status |",
                "|---|-------|------|----------|--------|",
            ])
            for i, ex in enumerate(cat_extras, 1):
                lines.append(
                    f"| {i} | {ex['title']} | `{ex['file']}` | {ex['category']} | `downloaded` ✅ |"
                )
            lines.extend(["", "---", ""])
            continue

        cat_downloaded = sum(1 for idx, _ in items if idx in matches)
        lines.extend([
            f"## {cat} ({cat_downloaded}/{len(items)} downloaded)",
            "",
            "| # | Title / ID | Scribd URL | Status | File Name |",
            "|---|------------|------------|--------|-----------|",
        ])

        for idx, entry in items:
            if idx in matches:
                rel = moved.get(matches[idx].name, matches[idx].name)
                status = "`downloaded` ✅"
                fname = f"`{rel}`"
            else:
                status = "`pending`"
                fname = "—"

            url_cell = (
                f"[{entry['doc_id']}]({entry['url']})"
                if entry["url"]
                else "—"
            )
            lines.append(
                f"| {entry['num']} | {entry['title']} | {url_cell} | {status} | {fname} |"
            )

        lines.extend(["", "---", ""])

    # Folder structure reference
    lines.extend([
        "## Folder Structure",
        "",
        "```",
        "scribd_downloads/",
    ])
    for cat in category_order:
        if cat == "Extra Downloads (not in Scribd list)":
            fn = "Extra-Downloads"
        else:
            fn = folder_name(cat)
        cat_path = DOWNLOADS_DIR / fn
        if cat_path.exists():
            count = len(list(cat_path.glob("*.pdf")))
            if count:
                lines.append(f"  {fn}/  ({count} files)")
    lines.extend(["```", "", "---", "", "## Status Legend", "", "| Status | Meaning |", "|--------|---------|",
                    "| `downloaded` ✅ | PDF found and moved to category folder |",
                    "| `pending` | Saved on Scribd but not downloaded yet |", ""])

    return "\n".join(lines)


def main():
    print("Loading Scribd entries...")
    entries = load_scribd_entries()
    files = list_pdf_files()
    print(f"Found {len(files)} PDF files, {len(entries)} Scribd entries")

    print("Matching files to Scribd titles...")
    matches, extras = match_files_to_entries(files, entries)
    print(f"Matched: {len(matches)}, Extra files: {len(extras)}")

    if extras:
        print("Extra files (not in Scribd list):")
        for f in extras:
            print(f"  - {f.name}")

    print("Moving files to category folders...")
    moved = move_files(matches, entries, extras)

    print("Updating tracker markdown...")
    md = build_tracker_md(entries, matches, extras, moved)
    TRACKER_MD.write_text(md, encoding="utf-8")

    # Also update local DOWNLOAD_TRACKER in batch folder
    local_tracker = DOWNLOADS_DIR.parent / "DOWNLOAD_TRACKER.md"
    local_tracker.write_text(md, encoding="utf-8")

    print(f"\nDone!")
    print(f"  Tracker: {TRACKER_MD}")
    print(f"  Downloaded: {len(matches)}/{len(entries)} from list + {len(extras)} extra")
    print(f"  Pending: {len(entries) - len(matches)}")


if __name__ == "__main__":
    main()
`

---

## scribd_batch_download.py

**Did not work reliably** (CAPTCHA). Commands: --login, --scrape, --all, --reset-failed, --retry-failed

`python
"""
Batch download Scribd saved documents via scribd.vdownloaders.com

Usage:
  1. pip install -r requirements.txt && playwright install chromium
  2. python scribd_batch_download.py --login
  3. python scribd_batch_download.py --all
"""

import argparse
import json
import re
import time
import urllib.request
from datetime import datetime
from pathlib import Path
from urllib.parse import urlparse

from playwright.sync_api import sync_playwright

# All paths relative to this script's folder
BASE_DIR = Path(__file__).resolve().parent
SCRIBD_SAVED = "https://www.scribd.com/saved"
PROFILE_DIR = BASE_DIR / ".browser_profile"
URLS_FILE = BASE_DIR / "scribd_saved_urls.json"
DOWNLOAD_DIR = BASE_DIR / "scribd_downloads"
TRACKER_FILE = BASE_DIR / "DOWNLOAD_TRACKER.md"
PROGRESS_FILE = DOWNLOAD_DIR / "progress.json"
ERROR_LOG = BASE_DIR / "errors.log"
DELAY_SECONDS = 8
MAX_RETRIES = 2  # retries per file on failure
MANUAL_CAPTCHA_WAIT = 300  # seconds to wait for you to solve CAPTCHA + click Download PDF

DOC_PATTERNS = re.compile(
    r"https?://(?:www\.)?scribd\.com/(?:doc|document|presentation)/\d+",
    re.I,
)


def resolve_full_scribd_url(url: str) -> str:
    """Follow Scribd redirect to get full URL with title slug (required by vdownloaders)."""
    parsed = urlparse(url.split("?")[0])
    parts = [p for p in parsed.path.split("/") if p]
    if len(parts) >= 3:
        return f"https://www.scribd.com/{parts[0]}/{parts[1]}/{parts[2]}"
    req = urllib.request.Request(
        url.split("?")[0],
        headers={"User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36"},
    )
    with urllib.request.urlopen(req, timeout=30) as resp:
        final = resp.geturl().split("?")[0]
    return final


def normalize_url(url: str) -> str:
    """Keep full Scribd path (type/id/title) — vdownloaders needs the title slug."""
    clean = url.split("?")[0]
    parsed = urlparse(clean)
    parts = [p for p in parsed.path.split("/") if p]
    if len(parts) >= 3:
        return f"https://www.scribd.com/{parts[0]}/{parts[1]}/{parts[2]}"
    if len(parts) >= 2:
        return resolve_full_scribd_url(clean)
    return clean


def doc_id_from_url(url: str) -> str:
    match = re.search(r"/(?:doc|document|presentation)/(\d+)", url)
    return match.group(1) if match else "unknown"


def title_from_url(url: str) -> str:
    parsed = urlparse(url)
    parts = [p for p in parsed.path.split("/") if p]
    if len(parts) >= 3:
        return parts[2].replace("-", " ")
    return f"Document {doc_id_from_url(url)}"


def to_vdownloaders_url(scribd_url: str) -> str:
    # Correct domain: scribd.vdownloaders.com (www. subdomain does NOT exist)
    return scribd_url.replace("https://www.scribd.com", "https://scribd.vdownloaders.com")


def migrate_progress_urls(urls: list[str], progress: dict, resolve: bool = True) -> list[str]:
    """Resolve short URLs and move progress entries to full URL keys."""
    entries = progress.get("entries", {})
    new_entries = {}
    resolved_urls = []
    total = len(urls)

    for i, url in enumerate(urls, 1):
        if resolve:
            parts = [p for p in urlparse(url.split("?")[0]).path.split("/") if p]
            if len(parts) < 3:
                print(f"  Resolving URL {i}/{total}...", end="\r")
            full = normalize_url(url)
        else:
            full = url

        resolved_urls.append(full)
        if full in entries:
            new_entries[full] = entries[full]
        elif url in entries:
            new_entries[full] = entries[url]
        else:
            new_entries[full] = {
                "title": title_from_url(full),
                "status": "pending",
            }

    if resolve and total:
        print(f"  Resolved {total} URLs.{' ' * 20}")

    progress["entries"] = new_entries
    return sorted(set(resolved_urls))


def save_download_file(download, scribd_url: str) -> tuple[bool, str, str]:
    safe_name = re.sub(
        r"[^\w\-_.]", "_",
        download.suggested_filename or f"doc_{doc_id_from_url(scribd_url)}.pdf",
    )
    target = DOWNLOAD_DIR / safe_name
    download.save_as(target)
    return True, safe_name, ""


def launch_browser(p):
    """Use real Chrome if installed — Cloudflare CAPTCHA works better than bundled Chromium."""
    kwargs = {
        "user_data_dir": str(PROFILE_DIR),
        "headless": False,
        "accept_downloads": True,
        "args": ["--disable-blink-features=AutomationControlled"],
    }
    try:
        return p.chromium.launch_persistent_context(channel="chrome", **kwargs)
    except Exception:
        print("Note: Install Google Chrome for better CAPTCHA support. Using Chromium.")
        return p.chromium.launch_persistent_context(**kwargs)


def wait_for_manual_download(page, full_url: str) -> tuple[bool, str, str]:
    """
    Cloudflare Turnstile blocks automation.
    User must solve CAPTCHA and click Download PDF in the browser.
    Script listens and saves the file when download starts.
    """
    title = title_from_url(full_url)
    mins = MANUAL_CAPTCHA_WAIT // 60
    print()
    print("    +----------------------------------------------------------+")
    print(f"    |  {title[:54]:<54} |")
    print("    |                                                          |")
    print("    |  >>> DO THIS IN THE BROWSER WINDOW <<<                   |")
    print("    |      1. Click the CAPTCHA checkbox                       |")
    print("    |      2. Click the blue 'Download PDF' button             |")
    print("    |                                                          |")
    print("    |  Script saves the file automatically when download       |")
    print(f"    |  starts. Waiting up to {mins} minutes...                          |")
    print("    +----------------------------------------------------------+")

    try:
        page.bring_to_front()
        with page.expect_download(timeout=MANUAL_CAPTCHA_WAIT * 1000) as dl_info:
            deadline = time.time() + MANUAL_CAPTCHA_WAIT
            while time.time() < deadline:
                time.sleep(0.5)
        print("    -> Download detected!")
        return save_download_file(dl_info.value, full_url)
    except Exception as e:
        return False, "—", f"CAPTCHA not completed in {mins} min — solve it in browser and retry"


def load_progress() -> dict:
    if PROGRESS_FILE.exists():
        return json.loads(PROGRESS_FILE.read_text(encoding="utf-8"))
    return {"entries": {}}


def save_progress(data: dict):
    PROGRESS_FILE.parent.mkdir(exist_ok=True)
    PROGRESS_FILE.write_text(json.dumps(data, indent=2), encoding="utf-8")


def log_error(url: str, message: str):
    timestamp = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    line = f"[{timestamp}] {url}\n  -> {message}\n"
    with ERROR_LOG.open("a", encoding="utf-8") as f:
        f.write(line)
    print(f"    -> Logged to {ERROR_LOG.name}")


def update_tracker(urls: list[str], progress: dict):
    entries = progress.get("entries", {})
    now = datetime.now().strftime("%Y-%m-%d %H:%M")

    downloaded = sum(1 for e in entries.values() if e.get("status") == "downloaded")
    failed = sum(1 for e in entries.values() if e.get("status") == "failed")
    pending = len(urls) - downloaded - failed

    lines = [
        "# Scribd Download Tracker",
        "",
        "> Auto-updated by `scribd_batch_download.py` after each scrape/download run.",
        "",
        f"**Last updated:** {now}  ",
        f"**Total saved on Scribd:** {len(urls)}  ",
        f"**Downloaded:** {downloaded} | **Pending:** {pending} | **Failed:** {failed}",
        "",
        "---",
        "",
        "## Download Log",
        "",
        "| # | Title / ID | Scribd URL | Status | File Name | Downloaded At | Error |",
        "|---|------------|------------|--------|-----------|---------------|-------|",
    ]

    for i, url in enumerate(urls, 1):
        entry = entries.get(url, {})
        status = entry.get("status", "pending")
        title = entry.get("title") or title_from_url(url)
        doc_id = doc_id_from_url(url)
        file_name = entry.get("file_name", "—")
        downloaded_at = entry.get("downloaded_at", "—")
        error = entry.get("error", "—").replace("|", "/")
        short_url = f"[{doc_id}]({url})"
        lines.append(
            f"| {i} | {title} | {short_url} | `{status}` | {file_name} | {downloaded_at} | {error} |"
        )

    lines.extend([
        "",
        "---",
        "",
        "## Status Legend",
        "",
        "| Status | Meaning |",
        "|--------|---------|",
        "| `pending` | URL found, not downloaded yet |",
        "| `downloaded` | File saved to `scribd_downloads/` |",
        "| `failed` | Download attempt failed |",
        "| `skipped` | Already downloaded in a previous run |",
        "",
    ])

    TRACKER_FILE.write_text("\n".join(lines), encoding="utf-8")
    print(f"Tracker updated: {TRACKER_FILE}")


def scroll_saved_page(page, max_scrolls=50):
    last_height = 0
    for _ in range(max_scrolls):
        page.evaluate("window.scrollTo(0, document.body.scrollHeight)")
        time.sleep(2)
        height = page.evaluate("document.body.scrollHeight")
        if height == last_height:
            break
        last_height = height


def extract_saved_urls(page) -> list[str]:
    scroll_saved_page(page)
    links = page.eval_on_selector_all("a[href]", "els => els.map(e => e.href)")
    found = set()
    for link in links:
        if DOC_PATTERNS.search(link):
            found.add(normalize_url(link))
    return sorted(found)


def save_url_list(urls: list[str]):
    URLS_FILE.write_text(json.dumps(urls, indent=2), encoding="utf-8")
    print(f"Saved {len(urls)} URLs to {URLS_FILE}")


def load_url_list() -> list[str]:
    if not URLS_FILE.exists():
        return []
    return json.loads(URLS_FILE.read_text(encoding="utf-8"))


def login_mode():
    with sync_playwright() as p:
        context = launch_browser(p)
        page = context.new_page()
        page.goto(SCRIBD_SAVED)
        print("\n>>> Log into SCRIBD in the browser tab, then press Enter here...")
        input()

        context.close()
    print(f"Scribd session saved in {PROFILE_DIR}")


def scrape_mode():
    try:
        with sync_playwright() as p:
            context = launch_browser(p)
            page = context.new_page()
            page.goto(SCRIBD_SAVED, wait_until="networkidle", timeout=120_000)
            time.sleep(3)
            urls = extract_saved_urls(page)
            context.close()
    except Exception as e:
        msg = f"Scrape failed: {e}"
        log_error(SCRIBD_SAVED, msg)
        print(f"\nERROR: {msg}")
        print("Fix: run 1_login.bat if Scribd session expired.")
        return

    if not urls:
        msg = "No URLs found on Saved page."
        log_error(SCRIBD_SAVED, msg)
        print(f"ERROR: {msg} Run with --login first.")
        return

    save_url_list(urls)
    progress = load_progress()
    for url in urls:
        if url not in progress["entries"]:
            progress["entries"][url] = {
                "title": title_from_url(url),
                "status": "pending",
            }
    save_progress(progress)
    update_tracker(urls, progress)

    for i, u in enumerate(urls, 1):
        print(f"  {i}. {u}")


def try_download_one(page, scribd_url: str) -> tuple[bool, str, str]:
    """Returns (success, file_name, error_message)."""
    full_url = normalize_url(scribd_url)
    vd_url = to_vdownloaders_url(full_url)
    page.goto(vd_url, wait_until="domcontentloaded", timeout=120_000)
    page.bring_to_front()

    btn = page.locator('form button:has-text("Download PDF")')
    try:
        btn.wait_for(state="visible", timeout=60_000)
    except Exception:
        return False, "—", "Download PDF button not found on page"

    # Cloudflare Turnstile — must be solved manually in the browser
    if page.locator(".cf-turnstile").count() > 0:
        return wait_for_manual_download(page, full_url)

    # No CAPTCHA — fully automated
    try:
        with page.expect_download(timeout=60_000) as dl_info:
            btn.click()
        return save_download_file(dl_info.value, full_url)
    except Exception as e:
        return False, "—", f"Auto-download failed: {e}"


def reset_failed_mode():
    """Instant reset — no network calls."""
    progress = load_progress()
    count = 0
    for entry in progress.get("entries", {}).values():
        if entry.get("status") == "failed":
            entry["status"] = "pending"
            entry["error"] = ""
            entry["file_name"] = "—"
            count += 1
    save_progress(progress)
    urls = load_url_list()
    if urls:
        update_tracker(urls, progress)
    print(f"Done! Reset {count} failed item(s) to pending.")
    print("Next: run 2_run_all.bat or 3_retry_failed.bat")


def download_mode(retry_failed: bool = False):
    raw_urls = load_url_list()
    if not raw_urls:
        print(f"No URLs in {URLS_FILE}. Run: python scribd_batch_download.py --scrape")
        return

    DOWNLOAD_DIR.mkdir(exist_ok=True)
    progress = load_progress()
    print(f"Resolving {len(raw_urls)} URLs (may take 1-2 min)...")
    urls = migrate_progress_urls(raw_urls, progress, resolve=True)
    save_url_list(urls)
    save_progress(progress)
    print(f"Ready — {len(urls)} full URLs for download.")
    failed_count = 0

    try:
        with sync_playwright() as p:
            context = launch_browser(p)
            page = context.new_page()

            for i, scribd_url in enumerate(urls, 1):
                entry = progress["entries"].setdefault(scribd_url, {
                    "title": title_from_url(scribd_url),
                    "status": "pending",
                })

                if entry.get("status") == "downloaded":
                    print(f"[{i}/{len(urls)}] SKIP (done): {scribd_url}")
                    continue

                if retry_failed and entry.get("status") != "failed":
                    continue

                if not retry_failed and entry.get("status") == "failed":
                    print(f"[{i}/{len(urls)}] SKIP (failed — use 3_retry_failed.bat): {scribd_url}")
                    continue

                print(f"[{i}/{len(urls)}] Processing: {to_vdownloaders_url(scribd_url)}")
                success = False
                last_error = ""

                for attempt in range(1, MAX_RETRIES + 1):
                    try:
                        if attempt > 1:
                            print(f"    -> Retry {attempt}/{MAX_RETRIES}...")
                            time.sleep(DELAY_SECONDS * 2)

                        ok, file_name, err = try_download_one(page, scribd_url)
                        if ok:
                            entry.update({
                                "status": "downloaded",
                                "file_name": file_name,
                                "downloaded_at": datetime.now().strftime("%Y-%m-%d %H:%M"),
                                "error": "",
                            })
                            print(f"    -> Saved: {DOWNLOAD_DIR / file_name}")
                            success = True
                            break

                        last_error = err
                        print(f"    -> Attempt {attempt} failed: {err}")

                    except KeyboardInterrupt:
                        save_progress(progress)
                        update_tracker(urls, progress)
                        print("\n\nStopped by you. Progress saved.")
                        print("Run 2_run_all.bat again to resume from where you left off.")
                        context.close()
                        return
                    except Exception as e:
                        last_error = str(e)
                        print(f"    -> Attempt {attempt} error: {e}")

                if not success:
                    entry["status"] = "failed"
                    entry["file_name"] = "—"
                    entry["error"] = last_error
                    failed_count += 1
                    log_error(scribd_url, last_error)

                save_progress(progress)
                update_tracker(urls, progress)
                time.sleep(DELAY_SECONDS)

            context.close()

    except Exception as e:
        msg = f"Browser crashed or closed: {e}"
        log_error("download_mode", msg)
        print(f"\nFATAL ERROR: {msg}")
        print("Progress saved — re-run 2_run_all.bat or 3_retry_failed.bat to continue.")

    print(f"\nFinished. Files in: {DOWNLOAD_DIR.resolve()}")
    print(f"Tracker: {TRACKER_FILE.resolve()}")
    if failed_count:
        print(f"Failed: {failed_count} file(s) — see errors.log and DOWNLOAD_TRACKER.md")
        print("Run 3_retry_failed.bat to retry only failed downloads.")


def main():
    parser = argparse.ArgumentParser(description="Scribd saved-docs batch downloader")
    parser.add_argument("--login", action="store_true", help="Log into Scribd once (vdownloaders needs no login)")
    parser.add_argument("--scrape", action="store_true", help="Extract saved URLs only")
    parser.add_argument("--download", action="store_true", help="Download from saved URL list")
    parser.add_argument("--retry-failed", action="store_true", help="Retry only failed downloads")
    parser.add_argument("--reset-failed", action="store_true", help="Reset failed items to pending")
    parser.add_argument("--all", action="store_true", help="Scrape then download")
    args = parser.parse_args()

    if args.login:
        login_mode()
    elif args.scrape:
        scrape_mode()
    elif args.reset_failed:
        reset_failed_mode()
    elif args.retry_failed:
        download_mode(retry_failed=True)
    elif args.download:
        download_mode()
    elif args.all:
        scrape_mode()
        download_mode()
    else:
        parser.print_help()
        print("\nQuick start:")
        print("  python scribd_batch_download.py --login")
        print("  python scribd_batch_download.py --all")


if __name__ == "__main__":
    main()
`
---

## Uninstall Python packages

`powershell
pip uninstall playwright pyee greenlet -y
python -m playwright uninstall --all
`

Playwright browsers: %LOCALAPPDATA%\ms-playwright\ (delete folder to free ~300MB)

---

## Reinstall (only if regenerating)

`powershell
pip install playwright
python -m playwright install chromium
`
