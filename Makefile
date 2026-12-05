PYTHON ?= $(shell test -x .venv/bin/python && echo .venv/bin/python || command -v python3)
RUFF ?= $(shell test -x .venv/bin/ruff && echo .venv/bin/ruff || command -v ruff 2>/dev/null || echo ../ingestion/pmk_dw_preprod/.venv/bin/ruff)
DBT ?= $(shell test -x .venv/bin/dbt && echo .venv/bin/dbt || command -v dbt 2>/dev/null)
SQLFLUFF ?= $(shell test -x .venv/bin/sqlfluff && echo .venv/bin/sqlfluff || command -v sqlfluff 2>/dev/null)
SHARED_SKILLS_SYNC ?= ../../../../../scripts/sync_skills.py

.PHONY: lint test dbt-parse sql-lint check sync-skills

lint:
	@test -x "$(RUFF)" || (echo "ruff not found; install requirements.txt into .venv first" && exit 1)
	"$(RUFF)" check --config ruff.toml src tests
	"$(PYTHON)" -m compileall -q src tests

test:
	"$(PYTHON)" -m unittest discover -s tests/unit -v

dbt-parse:
	@test -x "$(DBT)" || (echo "dbt not found; install requirements.txt into .venv first" && exit 1)
	@test -f profiles.yml || cp profiles.yml.example profiles.yml
	"$(DBT)" parse --profiles-dir .

sql-lint:
	@test -x "$(SQLFLUFF)" || (echo "sqlfluff not found; install requirements.txt into .venv first" && exit 1)
	"$(SQLFLUFF)" lint --config .sqlfluff --ignore-local-config analyses tests/dbt

check: lint test

CORE_SKILLS := analytics-and-bi-engineering contract-and-integration-testing data-governance-and-contracts data-security-and-privacy dbt-engineering git-push-gate kimball-data-modeling project-discovery python-engineering safe-database-change sql-engineering task-orchestration

sync-skills:
	"$(PYTHON)" "$(SHARED_SKILLS_SYNC)" --dest .agents/skills --skills $(CORE_SKILLS)
	"$(PYTHON)" "$(SHARED_SKILLS_SYNC)" --dest .agents/skills --skills $(CORE_SKILLS) --check
