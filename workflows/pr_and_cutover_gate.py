"""Reusable run_workflow script: parallel PR & cutover readiness gate (model-tiered & compressed)."""

phase("Parallel QA & Governance Audit")

gate_schema = {
    "type": "object",
    "properties": {
        "role": {"type": "string"},
        "status": {"type": "string", "enum": ["PASS", "BLOCKED"]},
        "evidence": {"type": "array", "items": {"type": "string"}, "maxItems": 8},
        "blockers": {"type": "array", "items": {"type": "string"}, "maxItems": 8},
    },
    "required": ["role", "status", "evidence", "blockers"],
}

qa_prompt = (
    "Act as recon-qa-gatekeeper (see .agents/agents/roles.json). "
    "Run `make check dbt-parse sql-lint` in data-warehouse-kimball and return ONLY compressed counts/status (<=15 lines). "
    "Never claim PASS if any command failed or was skipped."
)

gov_prompt = (
    "Act as governance-and-value-auditor (see .agents/agents/roles.json). "
    "Read docs/governance/decisionRegister.md, docs/governance/dataAssetRegister.md, and sql/rbac_analytics.sql. "
    "Return ONLY compressed Open DEC-* blockers or RBAC/PII gaps (<=15 lines)."
)

results = await parallel(
    [
        ("QA Gatekeeper", qa_prompt, "flash"),
        ("Governance & Value Auditor", gov_prompt, "inherit"),
    ],
    lambda item: agent(prompt=item[1], schema=gate_schema, role=item[0], type_name="self", model=item[2]),
)

overall = "PASS" if all(r["status"] == "PASS" for r in results) else "BLOCKED"
log(f"Cutover Gate: {overall}")
for r in results:
    log(f"- {r['role']}: {r['status']} | blockers={len(r['blockers'])}")

{"overall": overall, "gates": results}
