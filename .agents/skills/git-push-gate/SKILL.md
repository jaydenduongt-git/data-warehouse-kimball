---
name: git-push-gate
description: Decide whether a repository is safe and ready to push to GitHub. Use before pushing changes, when checking unpushed commits, or when verifying branch, secret hygiene, and test gates.
---

# Git Push Gate

Evaluate push readiness without mutating remotes. Never run `git push` unless explicitly authorized by the user.

## Pre-Push Checks

1. **Repo, branch, and remote:** Check `git status -sb`, `git remote -v`, and `git log --oneline @{u}..HEAD` (or `git log -n 3 --oneline` if no upstream). Flag missing `origin`, detached `HEAD`, or unexpected target branch.
2. **Secret and artifact hygiene:** Inspect staged, unstaged, and untracked files for `.env*` (non-example), `secrets/`, `*.pem`, `*.key`, `logs/`, `.venv/`, or hardcoded token/key patterns. Confirm `.gitignore` excludes them.
3. **Scope and diff sanity:** Review `git diff --stat` and `git diff --cached --stat` for accidental edits, debug artifacts, or nested `.git` gitlinks.
4. **Quality & CI parity gate:** Run the repository's fast checks (e.g., `python3 scripts/improve_skills.py --strict` for `ai-projects` root, `make test` for project repos) **and** inspect `.github/workflows/*.yml` to run matching lint/syntax gates (e.g., `ruff check`, `py_compile`, `bash -n`). Require observed passing output after the final commit; if a CI check cannot run locally, flag it explicitly as `HOLD` or unverified.

## Decision Output

Return one clear verdict—**`READY TO PUSH`**, **`HOLD`** (with exact blocker), or **`NEEDS REMOTE`**—along with:
- Repo path, branch, remote URL, and commits ahead of upstream
- Files staged/untracked and secret-scan result
- Checks executed and observed pass/fail output
