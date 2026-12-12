---
name: shmuel-spec
description: "Turn a /shmuel-investigate session and its decisions.md into spec.md with numbered scenarios. Use only when the user invokes /shmuel-spec."
---

# Write the spec

Track S skips this step (see shmuel-investigate). Track M: omit every section that doesn't apply. Track L: all sections.

Synthesis, not interview. Build `spec.md` in the feature folder (see shmuel-investigate) from the conversation, `decisions.md`, ADRs and the code. Where docs and code disagree, describe the system as the code and configs show it (see Doc drift in decisions.md). If something needed is missing, put it under Open questions and tell the user to settle it with /shmuel-investigate; don't guess.

Use GLOSSARY terms if the repo has a glossary. No file paths or code: they go stale. Exception: a schema, state machine or type shape that states a decision more precisely than prose.

## Template

```md
# <Feature>

Ticket: <link> · Repos: <list> · Decisions: decisions.md

## Problem
Who has what problem, from the user's side. 2-5 sentences.

## Solution
What changes for the user. 2-5 sentences.

## Scenarios
**S1. <name>**: <actor> <does what> → <observable result>.
- Acceptance: <checkable outcomes, including edge cases>
- Verified by: unit | contract | integration | e2e | manual

## Repos and responsibilities
Per repo, one or two lines: what changes there.

## Data
New or changed entities and fields, migrations, backfills, reversibility, expected volumes.

## Contracts
Endpoints and events between repos and with external systems: shape, errors, idempotency, versioning.

## Business rules
Calculations, strategies, rounding, access rules, as rules with worked examples where numbers matter.

## Billing
States and transitions, money handling, holds, refunds. Omit if not touched.

## Catalog
Search, filters, geo, prices, stock freshness. Omit if not touched.

## Non-functional
Latency and load targets, security and PII, caching, concurrency.

## Rollout
Feature flag, deploy-order constraints, backward compatibility, rollback limits.

## Out of scope

## Open questions
Must be empty before /shmuel-slice.
```

## Rules for scenarios

- IDs (S1, S2...) are stable: tickets, the matrix and the post-deploy checks reference them. Never renumber; retire an ID instead of reusing it.
- Failure paths (payment declined, supplier timeout, out of stock, no permission) are scenarios of their own, not footnotes.
- Every acceptance line must be checkable by a test or a concrete manual step.

After writing, ask the user to read and correct it. The next step is /shmuel-slice.
