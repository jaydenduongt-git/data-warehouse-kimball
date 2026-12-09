"""Unit tests for pre-run orchestration, quarantine, and governance cutover gates."""
from __future__ import annotations

from pathlib import Path
import tempfile
import unittest

from src.checkPreRunGate import check_upstream_run_ready, evaluate_quarantine_rate, list_open_decisions

REPO_ROOT = Path(__file__).resolve().parents[2]


class PreRunGateTests(unittest.TestCase):
    def test_upstream_run_ready_requires_success_and_freshness(self) -> None:
        ok, _ = check_upstream_run_ready("success", True)
        self.assertTrue(ok)
        ok, msg = check_upstream_run_ready("failed", True)
        self.assertFalse(ok)
        self.assertIn("failed", msg)
        ok, msg = check_upstream_run_ready("success", False)
        self.assertFalse(ok)
        self.assertIn("freshness", msg)

    def test_quarantine_rate_threshold(self) -> None:
        ok, _ = evaluate_quarantine_rate(2, 100, max_rate=0.05)
        self.assertTrue(ok)
        ok, msg = evaluate_quarantine_rate(6, 100, max_rate=0.05)
        self.assertFalse(ok)
        self.assertIn("6.00%", msg)
        ok, _ = evaluate_quarantine_rate(0, 0)
        self.assertTrue(ok)

    def test_open_decisions_detected_from_register(self) -> None:
        open_ids = list_open_decisions(REPO_ROOT / "docs" / "governance" / "decisionRegister.md")
        self.assertEqual(open_ids, [])

        with tempfile.TemporaryDirectory() as tmpdir:
            reg = Path(tmpdir) / "reg.md"
            reg.write_text("| DEC-999 | Sample Gate | Data | Owner | 2026-12-09 | Open |\n", encoding="utf-8")
            self.assertEqual(list_open_decisions(reg), ["DEC-999"])


if __name__ == "__main__":
    unittest.main()
