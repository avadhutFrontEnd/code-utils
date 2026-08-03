"""Regenerate Scribd Downloads.md from current scribd_downloads folder layout."""
import json
import re
from datetime import datetime
from difflib import SequenceMatcher
from pathlib import Path
from urllib.parse import urlparse

DOWNLOADS = Path(__file__).resolve().parent / "scribd_downloads"
TRACKER = Path(
    r"C:\Users\Avadhut\Desktop\OfficeDataGDriveSync\Obsidean\Avadhut Notes FolderSync"
    r"\Avadhut Notes Google Drive\Scribd Downloads.md"
)
REF = Path(__file__).resolve().parent / "SCRIBD-TOOLS-REFERENCE.md"

FOLDER_DISPLAY = {
    "Fitness-Exercise": "Fitness & Exercise",
    "Height-Growth": "Height & Growth",
    "Java-Spring-Boot": "Java & Spring Boot",
    "Seduction-Sexual-Health": "Seduction & Sexual Health",
    "Self-Improvement-Psychology": "Self-Improvement & Psychology",
    "Testosterone-Men's-Health": "Testosterone & Men's Health",
}


def norm(s: str) -> str:
    s = s.lower().replace(".pdf", "")
    s = re.sub(r"[^a-z0-9]+", " ", s)
    return " ".join(s.split())


def slug_title(url: str) -> str:
    parts = [p for p in urlparse(url).path.split("/") if p]
    if len(parts) >= 3:
        return parts[2].replace("-", " ")
    if len(parts) >= 2:
        return parts[1]
    return url


def doc_id(url: str) -> str:
    m = re.search(r"/(?:doc|document|presentation)/(\d+)", url)
    return m.group(1) if m else "unknown"


def similarity(a: str, b: str) -> float:
    na, nb = norm(a), norm(b)
    if na == nb:
        return 1.0
    if na in nb or nb in na:
        return 0.92
    return SequenceMatcher(None, na, nb).ratio()


def main():
    text = REF.read_text(encoding="utf-8")
    block = text.split("```json")[1].split("```")[0]
    urls = json.loads(block)

    entries = [
        {"num": i, "title": slug_title(url), "url": url, "doc_id": doc_id(url)}
        for i, url in enumerate(urls, 1)
    ]

    pdfs = sorted(DOWNLOADS.rglob("*.pdf"))
    rel_paths = [str(p.relative_to(DOWNLOADS)).replace("/", "\\") for p in pdfs]
    basenames = [p.name for p in pdfs]

    old_text = TRACKER.read_text(encoding="utf-8")
    old_basenames = set(re.findall(r"`[^`\\]+\\([^`\\]+\.pdf)`", old_text))
    old_basenames |= {Path(x).name for x in re.findall(r"`([^`]+\.pdf)`", old_text)}
    current_basenames = set(basenames)
    missing = sorted(old_basenames - current_basenames)
    extra_new = sorted(current_basenames - old_basenames)

    used = set()
    matches = {}
    for idx, entry in enumerate(entries):
        best, score = None, 0.0
        for rp, bn in zip(rel_paths, basenames):
            if rp in used:
                continue
            s = similarity(bn, entry["title"])
            if s > score:
                score, best = s, rp
        if best and score >= 0.55:
            matches[idx] = best
            used.add(best)

    extras = [rp for rp in rel_paths if rp not in used]
    pending = [i for i in range(len(entries)) if i not in matches]

    by_folder: dict[str, list[str]] = {}
    for rp in rel_paths:
        folder = rp.split("\\")[0]
        by_folder.setdefault(folder, []).append(rp)

    inv_match = {v: k for k, v in matches.items()}
    now = datetime.now().strftime("%Y-%m-%d %H:%M")

    lines = [
        "# Scribd Download Tracker",
        "",
        "> Files on disk under `scribd_downloads/<category>/` (manual restructure).",
        "",
        f"**Last updated:** {now}  ",
        f"**Total saved on Scribd:** {len(entries)}  ",
        f"**Downloaded on disk:** **{len(pdfs)}** PDFs  ",
        f"**Matched to Scribd list:** {len(matches)} | **Extra (manual):** {len(extras)} | **Pending:** {len(pending)}",
        "",
        "## File integrity check",
        "",
        f"- PDFs on disk: **{len(pdfs)}** (expected 108)",
        f"- Missing since last tracker: **{len(missing)}**" + (" — none ✅" if not missing else ""),
    ]
    if missing:
        for m in missing:
            lines.append(f"  - ⚠️ {m}")
    lines.append(f"- New filenames vs old tracker: **{len(extra_new)}**" + (" — none" if not extra_new else ""))
    if extra_new:
        for x in extra_new:
            lines.append(f"  - {x}")
    lines.extend(["", "---", ""])

    for folder in sorted(by_folder.keys()):
        display = FOLDER_DISPLAY.get(folder, folder.replace("-", " "))
        items = sorted(by_folder[folder])
        lines.extend([
            f"## {display} ({len(items)} files)",
            "",
            "| # | Title | Scribd URL | Status | File Path |",
            "|---|-------|------------|--------|-----------|",
        ])
        for n, rp in enumerate(items, 1):
            bn = Path(rp).stem
            if rp in inv_match:
                e = entries[inv_match[rp]]
                url_cell = f"[{e['doc_id']}]({e['url']})"
                status = "`downloaded` ✅"
                title = e["title"]
            else:
                url_cell = "—"
                status = "`extra` 📁"
                title = bn
            lines.append(f"| {n} | {title} | {url_cell} | {status} | `{rp}` |")
        lines.extend(["", "---", ""])

    if pending:
        lines.extend([
            "## Pending (not on disk)",
            "",
            "| # | Title | Scribd URL | Status |",
            "|---|-------|------------|--------|",
        ])
        for i in pending:
            e = entries[i]
            lines.append(
                f"| {e['num']} | {e['title']} | [{e['doc_id']}]({e['url']}) | `pending` |"
            )
        lines.extend(["", "---", ""])

    lines.extend(["## Folder structure", "", "```", "scribd_downloads/"])
    for folder in sorted(by_folder.keys()):
        lines.append(f"  {folder}/  ({len(by_folder[folder])} files)")
    lines.extend([
        "```",
        "",
        "---",
        "",
        "## Status legend",
        "",
        "| Status | Meaning |",
        "|--------|---------|",
        "| `downloaded` ✅ | PDF on disk, matched to Scribd saved list |",
        "| `extra` 📁 | PDF on disk, not in Scribd list (or duplicate/manual) |",
        "| `pending` | On Scribd saved list, not downloaded |",
        "",
    ])

    TRACKER.write_text("\n".join(lines), encoding="utf-8")

    print(f"PDFs on disk: {len(pdfs)}")
    print(f"Missing: {missing or 'none'}")
    print(f"Matched: {len(matches)}/97 | Extra: {len(extras)} | Pending: {len(pending)}")
    print(f"Tracker updated: {TRACKER}")


if __name__ == "__main__":
    main()
