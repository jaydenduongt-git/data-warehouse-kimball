PYTHON ?= python3
RUFF ?= $(shell command -v ruff 2>/dev/null || echo ../ingestion/pmk_dw_preprod/.venv/bin/ruff)
SHARED_SKILLS_SYNC ?= ../../../../../scripts/sync_skills.py

.PHONY: lint test check sync-skills

lint:
	@test -x "$(RUFF)" || (echo "ruff not found; install ruff==0.17.6 or set RUFF=..." && exit 1)
	"$(RUFF)" check --config ruff.toml src tests
	"$(PYTHON)" -m py_compile src/*.py tests/*.py

test:
	"$(PYTHON)" -m unittest discover -s tests -v

check: lint test

sync-skills:
	"$(PYTHON)" "$(SHARED_SKILLS_SYNC)" --dest .agents/skills
	"$(PYTHON)" "$(SHARED_SKILLS_SYNC)" --dest .agents/skills --check
