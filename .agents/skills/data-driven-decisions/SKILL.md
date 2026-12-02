---
name: data-driven-decisions
description: Analyze a business or operational question using project-defined metrics and evidence. Use when the user needs a recommendation with uncertainty, tradeoffs, and actions.
---

# Data-Driven Decision Analysis

Use this skill for a recommendation grounded in metrics or operational evidence. Do not assume a particular industry, KPI formula, accounting policy, or leadership format. Read project definitions and source provenance first.

## Workflow

1. Clarify the decision, audience, time horizon, comparison baseline, and constraints.
2. Verify data freshness, completeness, metric definitions, and relevant caveats before interpreting results. If trust is inadequate, state that and limit or block the recommendation.
3. Decompose the result into drivers; quantify units, percentages, and time periods. Check plausible alternatives such as mix, seasonality, timing, cohort changes, missing data, and one-off events.
4. Compare options by expected benefit, cost, risk, reversibility, and affected stakeholders. State what evidence would change the conclusion.
5. Recommend a small number of actions with owner, timing, and a measurable follow-up signal.

## Output

Lead with the decision and recommendation, then evidence, assumptions/caveats, risks, alternatives, and next steps. Tailor detail to the audience. Keep calculations reproducible and cite the actual query/source when available.

## Handoff

Return a compact handoff to the orchestrator when another capability is needed: goal/target, verified evidence, work/checks completed, exact next owner/action, and blockers. Do not repeat completed work. For weak or disputed data, hand off to `data-pipeline-analysis`; for a recurring report or workflow, hand off to `data-workflow-builder`. Load local domain skills for formulas/policy.

## Learning

For non-routine work, search this skill's `references/lessons.md` only for a relevant edge case. Add one concise, verified lesson only when it would change future decisions; keep project-specific facts in the project adapter. Do not record secrets, personal data, transient state, or guesses. Promote repeated lessons into this skill and prune stale or duplicate notes.

