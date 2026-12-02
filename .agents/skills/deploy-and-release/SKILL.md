---
name: deploy-and-release
description: Prepare, deploy, and verify a release or rollout to dev, staging, or prod using the project release process. Use when the user requests a release, deploy, or deployment plan.
---

# Deploy and Release

This skill supports releases; it does not itself authorize one. Deploy only when the user has requested the release and the target is clear.

## Workflow

1. Read project release instructions and inspect the exact diff, target, deployment dependencies, and rollback path. Confirm current live state for resources that matter.
2. Run relevant quality and compatibility checks. Build the artifact once where possible and verify its identity/configuration before publishing.
3. Identify secrets, permissions, migrations, scheduled workflows, and dependent services affected by the release. Confirm migration ordering and backward compatibility.
4. Before an external mutation, make sure user authorization covers the target and action. If not, prepare a reviewable release plan and stop before deployment.
5. Deploy using the repository's supported mechanism. Verify the deployed revision, health, key behavior, and dependent resources live. Roll back only if authorized or covered by the agreed procedure.

## Completion

Report target, revision/artifact, checks, observed post-release state, unresolved risks, and rollback status. Do not equate a successful deploy command with a healthy release.

## Handoff

Return a compact handoff to the orchestrator when another capability is needed: goal/target, verified evidence, work/checks completed, exact next owner/action, and blockers. Do not repeat completed work. Use `change-impact-review` before a material release when review is not already complete; if post-release checks fail, hand off to `incident-root-cause`.

## Learning

For non-routine work, search this skill's `references/lessons.md` only for a relevant edge case. Add one concise, verified lesson only when it would change future decisions; keep project-specific facts in the project adapter. Do not record secrets, personal data, transient state, or guesses. Promote repeated lessons into this skill and prune stale or duplicate notes.

