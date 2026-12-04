"""Contract tests for analytics schema routing, RBAC, source boundaries, and BigQuery portability."""
from __future__ import annotations

from pathlib import Path
import re
import unittest

import yaml

REPO_ROOT = Path(__file__).resolve().parents[2]
PG_ONLY_PATTERN = re.compile(r"\b(DISTINCT\s+ON|ILIKE)\b|::jsonb|->>", re.IGNORECASE)


class NamingAndContractTests(unittest.TestCase):
    def test_dbt_project_routes_marts_to_analytics_schema(self) -> None:
        project = yaml.safe_load((REPO_ROOT / "dbt_project.yml").read_text(encoding="utf-8"))
        models = project["models"]["pmkKimballDw"]
        self.assertEqual(models["staging"]["+schema"], "stg")
        self.assertEqual(models["intermediate"]["+schema"], "int")
        self.assertEqual(models["quarantine"]["+schema"], "quarantine")
        self.assertEqual(models["marts"]["+schema"], "analytics")
        self.assertEqual(models["semantic"]["+schema"], "sem")
        self.assertTrue((REPO_ROOT / "macros" / "generate_schema_name.sql").is_file())

    def test_rbac_script_isolates_bi_and_ai_readers(self) -> None:
        rbac = (REPO_ROOT / "sql" / "rbac_analytics.sql").read_text(encoding="utf-8")
        for role in ("dbt_analytics_runner", "bi_analytics_reader", "ai_analytics_reader"):
            self.assertIn(role, rbac)
            self.assertIn("NOSUPERUSER", rbac)
        self.assertIn('REVOKE ALL ON SCHEMA public, "preProd", stg, "int", quarantine, analytics FROM bi_analytics_reader', rbac)
        self.assertIn('REVOKE ALL ON SCHEMA public, "preProd", stg, "int", quarantine, analytics FROM ai_analytics_reader', rbac)

    def test_sources_never_reference_legacy_bi_views_or_mvs(self) -> None:
        sources = yaml.safe_load((REPO_ROOT / "models" / "staging" / "pmkDwSources.yml").read_text(encoding="utf-8"))
        table_names = [t["name"] for src in sources["sources"] for t in src["tables"]]
        for name in table_names:
            self.assertFalse(name.startswith(("mv", "vwBi")), f"Legacy BI view in dbt sources: {name}")

    def test_marts_and_semantic_avoid_postgres_only_sql(self) -> None:
        for folder in ("marts", "semantic"):
            for sql_file in (REPO_ROOT / "models" / folder).rglob("*.sql"):
                text = sql_file.read_text(encoding="utf-8")
                self.assertIsNone(
                    PG_ONLY_PATTERN.search(text),
                    f"Postgres-only SQL construct found in {sql_file.relative_to(REPO_ROOT)}",
                )


if __name__ == "__main__":
    unittest.main()
