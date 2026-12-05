#!/usr/bin/env python3
"""Deterministic runtime safety guard for data-warehouse-kimball commands."""
from __future__ import annotations

import re

BLOCKED_PATTERNS: list[tuple[re.Pattern[str], str]] = [
    (
        re.compile(r"\bdbt\s+(?:run|build|seed|snapshot|freshness)\b.*(?:--target|-t)\s+(?:staging|prod)\b", re.IGNORECASE),
        "Direct dbt mutations against staging/prod require explicit authorization.",
    ),
    (
        re.compile(r"\bDROP\s+(?:SCHEMA|TABLE)\b.*\b(?:analytics|preProd|prod|staging)\b", re.IGNORECASE),
        "Destructive DROP SCHEMA/TABLE on protected warehouse schemas is blocked.",
    ),
    (
        re.compile(r"\brm\s+-rf\s+/(?:\s|$)"),
        "Destructive root filesystem deletion is blocked.",
    ),
]


def check_command(command: str) -> tuple[bool, str]:
    """Return (allowed, reason) for a proposed shell or dbt command."""
    for pattern, reason in BLOCKED_PATTERNS:
        if pattern.search(command):
            return False, reason
    return True, "OK"
