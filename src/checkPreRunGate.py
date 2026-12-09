"""Pre-run orchestration, quarantine threshold, and governance cutover gates."""
from __future__ import annotations

from pathlib import Path
import re

_OPEN_DEC_RE = re.compile(r"^\|\s*(DEC-\d+)\s*\|.*\|\s*Open\s*\|\s*$")


def check_upstream_run_ready(latest_status: str, freshness_ok: bool) -> tuple[bool, str]:
    """Ensure upstream ingestion succeeded and source freshness passed before dbt build."""
    normalized = latest_status.strip().lower()
    if normalized not in {"success", "completed", "ok"}:
        return False, f"Upstream ingestion status is {latest_status!r}; blocking analytics dbt build."
    if not freshness_ok:
        return False, "Source freshness gate failed; blocking analytics dbt build."
    return True, "Upstream ingestion and freshness gates passed."


def evaluate_quarantine_rate(
    quarantined_rows: int,
    total_rows: int,
    max_rate: float = 0.05,
) -> tuple[bool, str]:
    """Alert/block semantic refresh if malformed quarantined rows exceed threshold."""
    if quarantined_rows < 0 or total_rows < 0:
        raise ValueError("Row counts must be non-negative.")
    if max_rate < 0 or max_rate > 1:
        raise ValueError(f"max_rate must be in [0, 1], got {max_rate}")
    if total_rows == 0:
        return True, "0 total rows evaluated; quarantine rate 0.00%."
    rate = quarantined_rows / total_rows
    if rate > max_rate:
        return (
            False,
            f"Quarantine rate {rate:.2%} ({quarantined_rows}/{total_rows}) exceeds limit {max_rate:.2%}.",
        )
    return True, f"Quarantine rate {rate:.2%} ({quarantined_rows}/{total_rows}) within limit {max_rate:.2%}."


def list_open_decisions(decision_register_path: Path) -> list[str]:
    """Return all DEC-* IDs still marked Open in docs/governance/decisionRegister.md."""
    open_ids: list[str] = []
    for line in decision_register_path.read_text(encoding="utf-8").splitlines():
        match = _OPEN_DEC_RE.match(line.strip())
        if match:
            open_ids.append(match.group(1))
    return open_ids
