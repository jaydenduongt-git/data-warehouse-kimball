---
name: security-and-recovery
description: Assess application or data-system security, access, secrets, credentials, keys, exposure, privacy, or disaster recovery using project policy and runbooks. Use for security or recovery tasks.
---

# Security and Recovery

Use project policy and current provider documentation/runbooks. This skill is not a substitute for an incident commander or authorization. Do not print, copy, or place secrets or personal data in notes, logs, or generated artifacts.

## Assess

1. Determine the requested scope and system/environment. Prefer read-only inspection and least-privilege access.
2. Check relevant controls: identity and permissions, secret storage/rotation, data exposure, dependency/image risks, encryption, audit logs, backups, retention, and recovery objectives.
3. Separate verified findings from possible exposure. Prioritize by likelihood, impact, and exploitability; do not claim a clean bill of health from a partial scan.

## Respond or Recover

For an active incident or recovery, follow the project incident/runbook sequence. Establish approval, target, data-loss window, RPO/RTO, integrity checks, and rollback/stop conditions before making changes. Rotation, revocation, restore, deletion, and access changes are external mutations; obtain the required authorization.

## Completion

Summarize scope, evidence, exposure/impact, actions taken versus recommended, verification, and remaining risk. Never include secret values.

## Handoff

Return a compact handoff to the orchestrator when another capability is needed: goal/target, verified evidence, work/checks completed, exact next owner/action, and blockers. Do not repeat completed work. For an active operational/security incident use `incident-root-cause`; hand remediation implementation to the owning engineering skill after scope and authorization are clear.

## Learning

For non-routine work, search this skill's `references/lessons.md` only for a relevant edge case. Add one concise, verified lesson only when it would change future decisions; keep project-specific facts in the project adapter. Do not record secrets, personal data, transient state, or guesses. Promote repeated lessons into this skill and prune stale or duplicate notes.

