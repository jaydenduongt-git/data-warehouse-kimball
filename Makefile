PYTHON ?= python3
RUFF ?= $(shell command -v ruff 2>/dev/null || echo ../ingestion/pmk_dw_preprod/.venv/bin/ruff)
DBT ?= $(shell command -v dbt 2>/dev/null || echo .venv/bin/dbt)
SHARED_SKILLS_SYNC ?= ../../../../../scripts/sync_skills.py

.PHONY: lint test dbt-parse check sync-skills

lint:
	@test -x "$(RUFF)" || (echo "ruff not found; install ruff==0.17.6 or set RUFF=..." && exit 1)
	"$(RUFF)" check --config ruff.toml src tests
	"$(PYTHON)" -m compileall -q src tests

test:
	"$(PYTHON)" -m unittest discover -s tests/unit -v

dbt-parse:
	@test -x "$(DBT)" || (echo "dbt not found; install requirements.txt into .venv first" && exit 1)
	"$(DBT)" parse --profiles-dir .

check: lint test

sync-skills:
	"$(PYTHON)" "$(SHARED_SKILLS_SYNC)" --dest .agents/skills
	"$(PYTHON)" "$(SHARED_SKILLS_SYNC)" --dest .agents/skills --check
