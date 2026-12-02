#!/usr/bin/env python3
"""Deterministic, read-only pre-push hygiene check for git repositories."""
from __future__ import annotations

import argparse
from pathlib import Path
import re
import subprocess

SENSITIVE_PATH_RE = re.compile(
    r"(^|/)(\.env($|\.(?!example|sample|template))|secrets/|.*\.pem$|.*\.key$|logs/|\.venv/)",
    re.IGNORECASE,
)


def _git(repo: Path, *args: str) -> subprocess.CompletedProcess[str]:
    return subprocess.run(["git", "-C", str(repo), *args], capture_output=True, text=True)


def main() -> int:
    parser = argparse.ArgumentParser(description="Read-only git push readiness check.")
    parser.add_argument("repo", nargs="?", type=Path, default=Path.cwd(), help="Target repository path")
    args = parser.parse_args()

    repo = args.repo.resolve()
    top = _git(repo, "rev-parse", "--show-toplevel")
    if top.returncode != 0:
        print(f"HOLD: not a git repository: {repo}")
        return 1

    branch = _git(repo, "rev-parse", "--abbrev-ref", "HEAD").stdout.strip()
    remotes = _git(repo, "remote", "-v").stdout.strip()
    status_lines = [ln for ln in _git(repo, "status", "--porcelain").stdout.splitlines() if ln.strip()]
    ahead = _git(repo, "log", "--oneline", "@{u}..HEAD")

    blockers: list[str] = []
    if not remotes:
        blockers.append("NEEDS REMOTE: no git remote configured")
    if branch == "HEAD":
        blockers.append("Detached HEAD")

    sensitive = []
    for ln in status_lines:
        path_part = ln[3:].strip().split(" -> ")[-1]
        if SENSITIVE_PATH_RE.search(path_part):
            sensitive.append(path_part)
    if sensitive:
        blockers.append(f"Sensitive/artifact paths in working tree: {', '.join(sensitive[:10])}")

    print(f"Repo: {top.stdout.strip()}")
    print(f"Branch: {branch}")
    print(f"Ahead of upstream: {len(ahead.stdout.splitlines()) if ahead.returncode == 0 else 'no upstream'}")
    print(f"Working tree entries: {len(status_lines)}")
    if blockers:
        for b in blockers:
            print(f"BLOCKER: {b}")
        return 1
    print("VERDICT: READY TO PUSH (run repo test gate before pushing)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
