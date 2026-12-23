#!/usr/bin/env python3
"""
Patch Frontend System Design Kit Obsidian notes only.

Adds two things the original backup missed, without rewriting the lesson body:

1. Quick Check ("no marks, just for you") — questions, options, and the
   answer revealed by Check answer.
2. Learn More split into the sections on the page (Articles & docs, Videos,
   or whatever headings that lesson actually has).

Does not modify backup_js_interview_kit.py or any other course folder.
Existing note text before "## Learn More" is left in place. A Quick Check
block is inserted only when that heading is not already in the file.
"""

from __future__ import annotations

import argparse
import re
import sys
import time
from pathlib import Path

from playwright.sync_api import sync_playwright

import backup_js_interview_kit as kit

COURSE_DIR = Path(
    r"C:\Users\Avadhut\Desktop\OfficeDataGDriveSync\Obsidean"
    r"\Avadhut Notes FolderSync\Avadhut Notes Google Drive"
    r"\1. Web Development\3. JavaScript"
    r"\Geeky Frontend Courses Backup\Frontend System Design Kit"
)

SOURCE_RE = re.compile(r"^source:\s*(\S+)\s*$", re.M)
LEARN_MORE_RE = re.compile(r"\n## Learn More\s*\n.*\Z", re.S)
QUICK_RE = re.compile(r"^## Quick Check\b", re.M)


def note_source(text: str) -> str | None:
    match = SOURCE_RE.search(text)
    return match.group(1).strip() if match else None


def lesson_slugs(url: str) -> tuple[str, str] | None:
    match = re.search(r"/learn/([^/]+)/([^/?#]+)", url)
    if not match:
        return None
    return match.group(1), match.group(2)


def extract_quick_check(page, url: str) -> dict | None:
    """Questions live in /api/quiz/questions. Correct answers come back from
    /api/quiz/attempt (the same call the Check answer button makes)."""
    slugs = lesson_slugs(url)
    if not slugs:
        return None
    kit_slug, topic_slug = slugs
    return page.evaluate(
        """async ({ kit, topic }) => {
          const listed = await fetch(
            "/api/quiz/questions?kit=" + encodeURIComponent(kit) + "&topic=" + encodeURIComponent(topic)
          );
          if (!listed.ok) return null;
          const data = await listed.json();
          const questions = [];
          for (const question of data.questions || []) {
            let correctIndex = null;
            let explanation = "";
            try {
              const attempt = await fetch("/api/quiz/attempt", {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({
                  questionId: question.id,
                  chosenIndex: 0,
                  kitSlug: kit,
                  topicSlug: topic,
                }),
              });
              if (attempt.ok) {
                const graded = await attempt.json();
                if (Number.isInteger(graded.correctIndex)) correctIndex = graded.correctIndex;
                explanation = graded.explanation || "";
              }
            } catch (error) {}
            questions.push({
              prompt: question.prompt || "",
              code: question.code || "",
              language: question.language || "",
              explanation,
              options: (question.options || []).map((text, index) => ({
                text,
                correct: index === correctIndex,
              })),
            });
          }
          if (!questions.length) return null;
          return { subtitle: "no marks, just for you.", questions };
        }""",
        {"kit": kit_slug, "topic": topic_slug},
    )


def extract_learn_more(page, page_url: str) -> list[dict]:
    data = page.evaluate(
        """() => {
          const norm = (value) => (value || "").replace(/\\s+/g, " ").trim();
          const nodes = [...document.querySelectorAll("aside, section, div")];
          const hits = nodes.filter((el) => {
            const text = norm(el.innerText);
            return /^learn more\\b/i.test(text) && text.length < 12000 && el.querySelector("a[href]");
          });
          if (!hits.length) return [];
          hits.sort((a, b) => a.innerText.length - b.innerText.length);
          const root = hits[0];
          const sections = [];
          let current = null;

          const ensure = (title) => {
            current = { title, items: [] };
            sections.push(current);
          };

          const walk = (el) => {
            if (!el || el.nodeType !== 1) return;
            if (el.tagName === "A" && el.href) {
              const text = norm(el.innerText);
              if (!text || /^learn more$/i.test(text)) return;
              if (!current) ensure("Links");
              current.items.push({ text, href: el.href });
              return;
            }
            const own = norm(el.innerText);
            const linkCount = el.querySelectorAll("a[href]").length;
            const looksLikeLabel = own.length > 0 && own.length < 48 && linkCount === 0
              && !/^learn more$/i.test(own)
              && !/^hand-picked/i.test(own);
            if (looksLikeLabel && el.children.length <= 2) {
              ensure(own);
              return;
            }
            for (const child of el.children) walk(child);
          };

          for (const child of root.children) walk(child);
          return sections.filter((section) => section.items.length);
        }"""
    )
    if not data:
        return []

    cleaned: list[dict] = []
    for section in data:
        items = []
        seen: set[str] = set()
        for item in section.get("items") or []:
            href = (item.get("href") or "").split("#")[0]
            if not href or href in seen:
                continue
            if href.rstrip("/") == page_url.rstrip("/"):
                continue
            seen.add(href)
            text = re.sub(r"\s+", " ", item.get("text") or href).strip()
            source = ""
            for suffix in ("YouTube", "MDN", "web.dev", "GitHub"):
                if text.endswith(" " + suffix):
                    text = text[: -(len(suffix) + 1)].strip()
                    source = suffix
                    break
            items.append({"text": text, "href": href, "source": source})
        if items:
            cleaned.append({"title": section.get("title") or "Links", "items": items})
    return cleaned


def quick_check_markdown(payload: dict | None) -> str:
    if not payload or not payload.get("questions"):
        return ""
    subtitle = (payload.get("subtitle") or "no marks, just for you.").strip(" .")
    lines = ["## Quick Check", "", f"*{subtitle}.*", ""]
    for index, question in enumerate(payload["questions"], start=1):
        prompt = question.get("prompt") or "Question"
        prompt = re.sub(r"^\d+[\).]\s*", "", prompt).strip()
        lines.append(f"### {index}. {prompt}")
        lines.append("")
        code = (question.get("code") or "").strip()
        if code:
            language = (question.get("language") or "").strip()
            lines.append(f"```{language}")
            lines.append(code)
            lines.append("```")
            lines.append("")
        correct = [opt["text"] for opt in question.get("options") or [] if opt.get("correct")]
        for opt in question.get("options") or []:
            text = (opt.get("text") or "").strip()
            if not text:
                continue
            if opt.get("correct"):
                lines.append(f"- **{text}**")
            else:
                lines.append(f"- {text}")
        if correct:
            lines.append("")
            lines.append("**Answer:** " + "; ".join(correct))
        explanation = (question.get("explanation") or "").strip()
        if explanation:
            lines.append("")
            lines.append(explanation)
        lines.append("")
    return "\n".join(lines).rstrip() + "\n"


def learn_more_markdown(sections: list[dict]) -> str:
    if not sections:
        return ""
    lines = ["## Learn More", ""]
    for section in sections:
        title = (section.get("title") or "Links").strip()
        if title.isupper() or title.islower():
            title = title.title()
        lines.append(f"### {title}")
        lines.append("")
        for item in section.get("items") or []:
            label = item["text"].replace("[", "(").replace("]", ")")
            suffix = f" — {item['source']}" if item.get("source") else ""
            lines.append(f"- [{label}]({item['href']}){suffix}")
        lines.append("")
    return "\n".join(lines).rstrip() + "\n"


def patch_note(text: str, quick_md: str, learn_md: str) -> str:
    updated = text
    if quick_md and not QUICK_RE.search(updated):
        if "\n## Learn More" in updated:
            updated = updated.replace("\n## Learn More", "\n" + quick_md + "\n## Learn More", 1)
        else:
            updated = updated.rstrip() + "\n\n" + quick_md
    if learn_md and LEARN_MORE_RE.search(updated):
        updated = LEARN_MORE_RE.sub("\n" + learn_md, updated, count=1)
    elif learn_md:
        updated = updated.rstrip() + "\n\n" + learn_md
    return updated.rstrip() + "\n"


def ensure_chrome(start_url: str, refresh: bool) -> None:
    if kit.chrome_already_debugging():
        print(f"Reusing Chrome at {kit.CDP_URL}")
        return
    if kit.chrome_process_count():
        kit.kill_all_chrome()
    if refresh:
        kit.sync_profile4_into_automation_dir(force=True)
    kit.start_chrome_with_cdp(start_url, port=kit.CDP_PORT)
    kit.wait_for_cdp(kit.CDP_PORT, kit.AUTOMATION_USER_DATA, timeout_s=60)


def wait_for_lesson(page, url: str) -> None:
    page.goto(url, wait_until="domcontentloaded", timeout=60000)
    deadline = time.time() + 25
    while time.time() < deadline:
        current = (page.url or "").lower()
        if "/login" in current:
            raise RuntimeError("Geeky is asking you to log in. Log in, then re-run.")
        ready = page.evaluate(
            """() => {
              const heading = document.querySelector("h1");
              const text = (document.body && document.body.innerText) || "";
              return Boolean(heading && heading.innerText.trim()) && text.length > 400;
            }"""
        )
        if ready:
            return
        time.sleep(0.4)
    raise RuntimeError("Lesson content did not load")


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Add Quick Check and grouped Learn More to Frontend System Design Kit notes"
    )
    parser.add_argument("--out", type=Path, default=COURSE_DIR)
    parser.add_argument("--max-pages", type=int, default=300)
    parser.add_argument("--dry-run", action="store_true", help="Print changes, do not write notes")
    parser.add_argument("--attach-only", action="store_true")
    parser.add_argument("--refresh-profile", action="store_true")
    parser.add_argument("--only", default="", help="Patch one note filename, e.g. 01-semantic-structure.md")
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    notes = sorted(path for path in args.out.glob("*.md") if not path.name.startswith("_"))
    if args.only:
        notes = [path for path in notes if path.name == args.only]
    notes = notes[: args.max_pages]
    if not notes:
        print(f"No notes found in {args.out}")
        return 1

    print(f"{args.out.name} — patch Quick Check + Learn More")
    print(f"  notes: {len(notes)}")
    print(f"  out:   {args.out}")
    print("Existing lesson text stays. Only Quick Check is inserted, and Learn More is regrouped.")
    print()

    first_url = None
    for path in notes:
        first_url = note_source(path.read_text(encoding="utf-8"))
        if first_url:
            break
    if not first_url:
        print("No source: URL found in note frontmatter.")
        return 1

    if args.attach_only:
        if not kit.chrome_already_debugging():
            print("Chrome DevTools is not running. Start the backup Chrome first, or omit --attach-only.")
            return 1
    else:
        ensure_chrome(first_url, refresh=args.refresh_profile)

    changed = 0
    with sync_playwright() as playwright:
        browser, _context, page = kit.connect_browser(playwright, f"http://127.0.0.1:{kit.CDP_PORT}")
        try:
            for index, path in enumerate(notes, start=1):
                original = path.read_text(encoding="utf-8")
                url = note_source(original)
                if not url:
                    print(f"[{index}] {path.name} — no source URL, skipped")
                    continue
                print(f"[{index}] {path.name}")
                print(f"    {url}")
                try:
                    wait_for_lesson(page, url)
                    quick_md = quick_check_markdown(extract_quick_check(page, url))
                    learn_md = learn_more_markdown(extract_learn_more(page, page.url))
                except Exception as exc:
                    print(f"    ERROR: {exc}")
                    if "log in" in str(exc).lower():
                        return 1
                    continue

                updated = patch_note(original, quick_md, learn_md)
                if updated == original:
                    print("    unchanged")
                    continue
                print(
                    "    add Quick Check"
                    if quick_md and not QUICK_RE.search(original)
                    else "    Quick Check already present"
                )
                print("    regroup Learn More" if learn_md else "    Learn More not found on page")
                if not args.dry_run:
                    path.write_text(updated, encoding="utf-8")
                changed += 1
                time.sleep(0.4)
        finally:
            try:
                browser.close()
            except Exception:
                pass

    print(f"\nDone. Updated {changed} note(s).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
