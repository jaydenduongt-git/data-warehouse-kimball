"""Reusable run_workflow script: Weekly Leadership & Engineering Value Scorecard."""

phase("Delivery & Value Analysis")

scorecard_schema = {
    "type": "object",
    "properties": {
        "shipped_value": {"type": "array", "items": {"type": "string"}, "maxItems": 5},
        "top_bottleneck": {"type": "string"},
        "open_decisions": {"type": "array", "items": {"type": "string"}, "maxItems": 10},
        "next_actions": {"type": "array", "items": {"type": "string"}, "maxItems": 5},
    },
    "required": ["shipped_value", "top_bottleneck", "open_decisions", "next_actions"],
}

analyst_prompt = (
    "Act as governance-and-value-auditor (see .agents/agents/roles.json and shared/skills/delivery-and-value-tracking/SKILL.md). "
    "Inspect docs/governance/deliveryLedger.md, docs/governance/decisionRegister.md, and recent git history. "
    "Return a compressed scorecard (<=15 lines): realized value (never count dbt run alone), top bottleneck, Open DEC-* blockers, and next actions."
)

scorecard = await agent(
    prompt=analyst_prompt,
    schema=scorecard_schema,
    role="Delivery & Value Auditor",
    type_name="research",
    model="flash",
)
log(f"Top bottleneck: {scorecard['top_bottleneck']}")
scorecard
