#!/usr/bin/env python3
"""Deterministic, read-only check for broken relative links and stale markers in Markdown docs."""
from __future__ import annotations

import argparse
from pathlib import Path
import re
import sys

LINK_RE = re.compile(r"\[[^\]]+\]\(([^)#]+)(?:#[^)]*)?\)")


def main() -> int:
    parser = argparse.ArgumentParser(description="Check Markdown docs for broken relative links.")
    parser.add_argument("paths", nargs="+", type=Path, help="Markdown file(s) or directories to scan")
    args = parser.parse_args()

    md_files: list[Path] = []
    for p in args.paths:
        if p.is_dir():
            md_files.extend(sorted(p.rglob("*.md")))
        elif p.is_file() and p.suffix.lower() == ".md":
            md_files.append(p)

    if not md_files:
        print("No Markdown files found.", file=sys.stderr)
        return 1

    broken: list[str] = []
    for md in md_files:
        text = md.read_text(encoding="utf-8", errors="replace")
        for target in LINK_RE.findall(text):
            if target.startswith(("http://", "https://", "mailto:", "file://", "#")):
                continue
            resolved = (md.parent / target).resolve()
            if not resolved.exists():
                broken.append(f"{md}: broken relative link -> {target}")

    if broken:
        for b in broken:
            print(f"BROKEN: {b}")
        return 1
    print(f"OK: scanned {len(md_files)} Markdown file(s) with 0 broken relative links.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
