"""Reusable run_workflow script: Weekly Leadership & Engineering Value Scorecard."""

phase("Delivery & Value Analysis")

scorecard_schema = {
    "type": "object",
    "properties": {
        "shipped_value": {"type": "array", "items": {"type": "string"}},
        "top_bottleneck": {"type": "string"},
        "open_decisions": {"type": "array", "items": {"type": "string"}},
        "next_actions": {"type": "array", "items": {"type": "string"}},
    },
    "required": ["shipped_value", "top_bottleneck", "open_decisions", "next_actions"],
}

analyst_prompt = (
    "Act as governance-and-value-auditor (see .agents/agents/roles.json and shared/skills/delivery-and-value-tracking/SKILL.md). "
    "Inspect docs/governance/deliveryLedger.md, docs/governance/decisionRegister.md, and recent git history. "
    "Summarize realized value (never count dbt run alone), the top flow bottleneck, Open DEC-* blockers, and next actions."
)

scorecard = await agent(
    prompt=analyst_prompt,
    schema=scorecard_schema,
    role="Delivery & Value Analyst",
    type_name="research",
)
log(f"Top bottleneck: {scorecard['top_bottleneck']}")
scorecard
