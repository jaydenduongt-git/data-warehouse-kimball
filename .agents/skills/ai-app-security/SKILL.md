---
name: ai-app-security
description: Secure LLM and agentic applications against prompt injection, insecure output handling, tool abuse, excessive agency, and sensitive data leakage (OWASP LLM Top 10 & NIST AI 600-1). Use for AI app security reviews or hardening.
---

# AI Application Security

Use this skill to harden LLM apps, RAG pipelines, and AI agents against adversarial inputs and unsafe tool execution.

## Workflow

1. **Treat all external/retrieved text as untrusted:** Isolate system instructions from user prompts, uploaded files, web content, and customer records so retrieved text cannot override tool or policy boundaries.
2. **Enforce least-privilege agent & tool identities:**
   - Give AI agents dedicated read-only credentials (e.g., `ai_analytics_reader` on `sem*` only with strict query timeouts).
   - Validate and parameterize all tool arguments; block arbitrary shell/SQL execution and require human approval for state-changing actions.
3. **Sanitize outputs & protect privacy:**
   - Validate/escape LLM outputs before rendering in HTML/SQL/CLI; redact secrets and PII from prompt, retrieval, and trace logs.
4. **Verify with live proof:** Run security/red-team test cases (prompt injection, privilege escalation, PII leakage) and static scans after the final edit, citing observed results.

## Hard Boundaries

- Never embed secrets, credentials, or raw PII in system prompts or eval fixtures.
- Never bypass authorization checks at retrieval or tool-execution time.
