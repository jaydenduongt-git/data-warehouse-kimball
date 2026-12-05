---
name: ai-agent-and-llm-engineering
description: Design and implement LLM applications, RAG pipelines, structured tool schemas, prompt/model versioning, evaluation harnesses, and cost/latency budgets. Use for AI feature development or agent engineering.
---

# AI Agent & LLM Engineering

Use this skill when building or refactoring LLM workflows, RAG retrieval pipelines, or multi-agent applications.

## Workflow

1. **Define task & evaluation oracle first:** Establish golden eval cases (accuracy, grounding/citation, refusal, latency, token cost) before tuning prompts or swapping models.
2. **Design strict tool & output contracts:**
   - Use typed JSON schemas for tool inputs/outputs; validate all model outputs before downstream execution.
   - Version prompts, system instructions, model IDs, and retrieval index configs together in Git.
3. **Ground retrieval & enforce context budgets:**
   - Retrieve from curated, permission-filtered collections; require source/freshness citations and explicit uncertainty when evidence conflicts or is missing.
   - Bound token budgets, tool timeouts, and retry/fallback behavior.
4. **Verify with live proof:** Run automated evals, schema validation, and unit/integration tests after the final edit and cite exact observed pass/fail counts and cost/latency metrics.

## Hard Boundaries

- Never treat ungrounded LLM output as an authoritative source of truth.
- Never allow AI-generated SQL or mutations without read-only/allowlisted schema enforcement and human approval for consequential actions.
