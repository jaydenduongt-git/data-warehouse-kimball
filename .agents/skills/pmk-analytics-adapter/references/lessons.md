# PMK Analytics Adapter Lessons

- `dbt_project.yml` + `profiles.yml.example` without `generate_schema_name.sql` silently concatenate schemas (`dev_mart_mart`) -> always route via `macros/generate_schema_name.sql`.
- Offline `sqlfluff` with `templater = dbt` fails when local Postgres is not running -> use `templater = jinja` and `--ignore-local-config` for sandbox/CI SQL linting.
- Keep `Open` policy choices (`DEC-001`–`007`) in `docs/governance/decisionRegister.md` until Finance/Ops sign off; never hardcode discount/linkage/precedence assumptions in SQL.
