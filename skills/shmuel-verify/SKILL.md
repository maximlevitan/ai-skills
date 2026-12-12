---
name: shmuel-verify
description: "Check a feature against matrix.md and 00-contract.md: scenario coverage, backend/frontend contract drift, a passing test per scenario. Use after a wave of tickets merges or before a feature review."
---

# Verify

A cross-cutting check of what is built against what was planned. Read-only on code: report, don't fix.
Output: `verify.md` in the feature folder (see shmuel-investigate). Overwrite it each run and append one history line at the bottom: date, commit per repo, verdict.

Tracks (see shmuel-investigate): S skips it. M: run once, before the last review. L: after each wave of merged tickets and before /shmuel-review feature.

## 1. Coverage

For each ticket: merged, in progress or not started (from branches, merge commits and ticket numbers in commit messages; ask if unclear). For each row of matrix.md: which cells are done. A scenario is build-complete when all its cells are done.

## 2. Contract

- **Backend**: generate the real schema with the repo's command (CLAUDE.md or CLAUDE.local.md first, then Makefile, CI or project scripts; other docs only as a hint; for drf-spectacular, `manage.py spectacular --file <tmp>`) and diff it against `tickets/00-contract.md`: missing or extra endpoints, field names, types, nullability, error codes, enum values.
- **Frontend**: check that API calls and types follow the contract (generated types if the repo generates them; otherwise read the API client). Flag fields the frontend reads that the backend doesn't send, and the reverse.
- **External integrations**: handling of errors, retries and idempotency as the contract says.

For each drift, say which side breaks the contract. If the contract itself is wrong, the fix is to update `00-contract.md` first and name the affected tickets.

## 3. Scenarios

For each build-complete scenario, find the tests that prove its acceptance (by S-id in the name or docstring, or by what they assert) and run them with the repo's test command. Status: passing, failing or no test. No test is a finding, not a pass.

## Report

```md
| Scenario | Tickets done | Contract | Test | Status |
|---|---|---|---|---|
```

Then: contract drifts (side, field, expected vs actual), scenarios without tests, blockers for the next wave. Last line: continue, or fix first.
