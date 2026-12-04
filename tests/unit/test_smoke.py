"""Baseline unit tests for PMK Kimball Data Warehouse configuration."""
from __future__ import annotations

import os
import unittest
from unittest.mock import patch

from src.config import (
    BUSINESS_TIMEZONE,
    DEFAULT_SOURCE_SCHEMA,
    DEFAULT_TARGET_SCHEMA,
    REPORTING_STATUSES,
    WarehouseConfig,
)


class ConfigTests(unittest.TestCase):
    def test_defaults(self) -> None:
        with patch.dict(os.environ, {}, clear=True):
            cfg = WarehouseConfig.from_env()
        self.assertEqual(cfg.host, "127.0.0.1")
        self.assertEqual(cfg.port, 5432)
        self.assertEqual(cfg.database, "pmk_dw")
        self.assertEqual(cfg.schema, DEFAULT_TARGET_SCHEMA)
        self.assertEqual(cfg.schema, "analytics")
        self.assertEqual(cfg.source_schema, DEFAULT_SOURCE_SCHEMA)
        self.assertEqual(cfg.timezone, BUSINESS_TIMEZONE)
        self.assertEqual(REPORTING_STATUSES, ("included", "excluded", "review"))

    def test_invalid_port_fails_clearly(self) -> None:
        with patch.dict(os.environ, {"PMK_DW_PORT": "not-a-port"}, clear=True):
            with self.assertRaises(ValueError):
                WarehouseConfig.from_env()


if __name__ == "__main__":
    unittest.main()
