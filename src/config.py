"""Runtime configuration and constants for PMK Kimball Data Warehouse."""
from __future__ import annotations

from dataclasses import dataclass
import os

BUSINESS_TIMEZONE = "Asia/Ho_Chi_Minh"
DEFAULT_TARGET_SCHEMA = "analytics"
DEFAULT_SOURCE_SCHEMA = "preProd"
REPORTING_STATUSES = ("included", "excluded", "review")


@dataclass(frozen=True)
class WarehouseConfig:
    """Target warehouse connection settings loaded from environment variables."""

    host: str
    port: int
    database: str
    user: str
    schema: str = DEFAULT_TARGET_SCHEMA
    source_schema: str = DEFAULT_SOURCE_SCHEMA
    timezone: str = BUSINESS_TIMEZONE

    @classmethod
    def from_env(cls) -> WarehouseConfig:
        raw_port = os.getenv("PMK_DW_PORT", "5432").strip()
        try:
            port = int(raw_port)
        except ValueError as exc:
            raise ValueError(f"Invalid PMK_DW_PORT: {raw_port!r}") from exc
        if port <= 0 or port > 65535:
            raise ValueError(f"PMK_DW_PORT out of range: {port}")
        return cls(
            host=os.getenv("PMK_DW_HOST", "127.0.0.1").strip() or "127.0.0.1",
            port=port,
            database=os.getenv("PMK_DW_DB", "pmk_dw").strip() or "pmk_dw",
            user=os.getenv("PMK_DW_USER", "").strip(),
            schema=os.getenv("PMK_DW_SCHEMA", DEFAULT_TARGET_SCHEMA).strip() or DEFAULT_TARGET_SCHEMA,
            source_schema=os.getenv("PMK_DW_SOURCE_SCHEMA", DEFAULT_SOURCE_SCHEMA).strip() or DEFAULT_SOURCE_SCHEMA,
        )
