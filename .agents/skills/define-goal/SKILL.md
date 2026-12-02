---
name: define-goal
description: Turn a fuzzy intention into a concrete, measurable goal with explicit verification criteria, scope boundaries, and stop conditions before starting work. Use when setting objectives or clarifying ambiguous success criteria; skip for straightforward implementation tasks.
---

# Define Goal

Shape the user's intent into an objective an agent can verify honestly without creating unnecessary planning artifacts.

## Workflow

1. **Confirm goal definition is needed:** Use this when the objective or acceptance criteria are ambiguous, or when explicitly asked to set a goal. For clear, bounded implementation requests, execute directly instead.
2. **State the concrete outcome:** Name the exact target state, affected repository/environment/artifact, in-scope and out-of-scope boundaries, and the stop condition for asking the user instead of guessing.
3. **Make success measurable:** Anchor completion to concrete checks where supported—exact tests, linters, evals, thresholds, artifact paths, or evidence counts—rather than vague activity descriptions.
4. **Repair weak goals:** Rewrite vague requests into testable objectives when local context makes it safe; otherwise ask one concise clarification question on the missing detail that changes the outcome.

## Guardrails

- Do not invent unconfirmed SLAs, schemas, or business thresholds; mark unknowns explicitly.
- Do not create durable planning ledgers or boilerplate files unless requested.
