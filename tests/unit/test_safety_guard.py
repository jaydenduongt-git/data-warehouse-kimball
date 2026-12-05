"""Unit tests for data-warehouse-kimball deterministic safety_guard hook."""
from __future__ import annotations

import importlib.util
from pathlib import Path
import unittest

_HOOK_PATH = Path(__file__).resolve().parents[2] / ".agents" / "hooks" / "safety_guard.py"
_SPEC = importlib.util.spec_from_file_location("safety_guard", _HOOK_PATH)
assert _SPEC is not None and _SPEC.loader is not None
safety_guard = importlib.util.module_from_spec(_SPEC)
_SPEC.loader.exec_module(safety_guard)


class SafetyGuardTests(unittest.TestCase):
    def test_blocks_prod_dbt_and_destructive_drop(self) -> None:
        ok, _ = safety_guard.check_command("dbt run --target prod")
        self.assertFalse(ok)
        ok, _ = safety_guard.check_command("DROP SCHEMA analytics CASCADE;")
        self.assertFalse(ok)

    def test_allows_safe_dev_commands(self) -> None:
        ok, _ = safety_guard.check_command("dbt parse --profiles-dir .")
        self.assertTrue(ok)
        ok, _ = safety_guard.check_command("make check dbt-parse sql-lint")
        self.assertTrue(ok)


if __name__ == "__main__":
    unittest.main()
