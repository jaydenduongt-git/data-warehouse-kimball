---
name: documentation-maintenance
description: Write or update all project documentation (`docs/`, `README.md`, handoffs, dictionaries, architecture docs, and informational indexes) to match exact saved architecture, code, and interfaces. Use when docs, handoff records, or architecture descriptions need a sweep or update.
---

# Documentation Maintenance

Use the project documentation ownership map if one exists. Documentation must describe verified behavior, not intended behavior presented as fact.

## Workflow

1. **Sweep all informational files:** Discover `README.md`, `docs/`, `migration-map.md`, handoff notes, data dictionaries, and architecture docs. Identify the canonical owner for each topic to avoid creating a second source of truth; flag binary/generated docs (`.docx`, exported HTML) if they cannot be edited directly.
2. **Verify exact saved architecture:** Inspect the real directory tree, entrypoints, migrations, schemas, jobs, CLI flags, tests, and data/control flows directly from source before writing. Mark time-sensitive live state with an as-of timestamp.
3. Put information where readers expect it: overall architecture & onboarding in `README.md`, contracts near code/API docs, procedures in runbooks, and live/pending state in handoff notes. Link to deeper references instead of duplicating them.
4. Keep guidance task-focused and distinguish required steps, optional choices, and conditions. Remove stale guidance only after checking its callers and purpose.
5. Review links, examples, counts, and headings across all changed docs, or run `python3 scripts/check_docs_sync.py <repo_or_docs_dir>` from this skill's `scripts/` directory.

## Completion

List documents updated and the evidence used. Flag facts that could not be verified rather than filling gaps with assumptions.

## Handoff

Return a compact handoff to the orchestrator when another capability is needed: goal/target, verified evidence, work/checks completed, exact next owner/action, and blockers. Do not repeat completed work. Return updated paths and source evidence to the owner of the behavior; do not broaden into code changes unless requested.

## Learning

For non-routine work, search this skill's `references/lessons.md` only for a relevant edge case. Add one concise, verified lesson only when it would change future decisions; keep project-specific facts in the project adapter. Do not record secrets, personal data, transient state, or guesses. Promote repeated lessons into this skill and prune stale or duplicate notes.

