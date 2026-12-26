---
name: slicetract
description: "Split spec.md into per-repo tickets (foundation layers first, then vertical slices per domain) with 00-contract.md, a scenario matrix and plan.md. Use only when the user invokes /slicetract."
---

# Slice the feature

Input: `spec.md` in the feature folder (see invequest), plus decisions.md, ADRs and the code of every repo involved.
Output in the same folder: `tickets/00-contract.md`, `tickets/NN-<repo>-<slug>.md`, `matrix.md`, `plan.md`.

Tracks (see invequest): 
- **Track S**: trivial tasks skip this step entirely.
- **Track M (Standard) & Track L (Critical)**: require slicing. Slicing starts *only* for medium and complex tasks. 
- **Subtask Count & PR Strategy Rule**:
  - Desirably propose **no more than 3 subtasks** per wave/feature. If more than 3 subtasks are needed, pause and ask the user for confirmation.
  - For both medium-complexity (M) and complex (L) tasks, explicitly ask the user: **"Do you want to implement all subtasks in a single PR (per repo) or across different PRs?"** Record this decision in decisions.md.

## Slicing rules

1. **Repo first.** A ticket lives in exactly one repo and becomes one PR.
2. **Horizontal only for layers with their own lifecycle.** These are foundation tickets and block the rest of their repo:
   - **Migrations**: one ticket per repo with all schema changes, expand-only, so the code running in prod keeps working (nullable or defaulted columns, new tables, concurrent indexes). Heavy data backfills are a separate ticket (a command or task run from the runbook), never inside a schema migration.
   - **Infrastructure**: one ticket per repo or stack: Terraform, queues, buckets, env vars, CI/CD.
   - **Cleanup**: the contract half of expand-contract (drop old columns or endpoints). Separate ticket, last, shipped in a later release.
3. **Everything else is a vertical slice inside one domain scope:**
   - `billing`: checkout, payment, booking
   - `catalog`: search, filters, geo, prices, stock
   - `core`: business logic, strategies, calculations, access
   A slice is logic plus interface or integration for one or more scenarios of one scope. Never mix two scopes in one ticket. Add a scope only if a scenario fits none of these.
4. **Split logic from interface/integration** only if the slice breaks the size budget, or the integration is an external system with its own risk (supplier API, PSP, webhooks).
5. **Frontend** slices live in the frontend repo, paired with the backend slice for the same scenarios. They build against `00-contract.md` (mocks if needed) and are blocked by the backend slice only when that's impossible.
6. **Size budget**: fits one fresh context window; a PR a human reviews in one sitting (about 400 changed lines, excluding generated code and migrations). Too big: split by scenario, not by layer.
7. **Prefactoring** that makes the change easy goes first, as its own ticket.
8. **Docs**: each ticket's acceptance includes updating the docs it makes stale (README, API docs, `.env.example`). Doc drift and diagrams are handled by /docdiag after the last wave, not in tickets.

## 00-contract.md

Written before the tickets. It fixes what parallel tickets build against: endpoints (method, path, request and response fields with types and nullability, error codes), events and webhooks, idempotency keys, enums and states. Source: the spec's Contracts section. Any later change updates this file first and names the affected tickets.

## Ticket file

`tickets/NN-<repo>-<slug>.md`, numbered in dependency order:

```md
# NN: <title>

Repo: <repo> · Scope: migrations | infra | cleanup | prefactor | billing | catalog | core | frontend
Scenarios: S1, S4 · Blocked by: NN, NN | none
Review groups: <see below>
Estimate: <O>-<L>-<P> h · Risk: low | medium | high, <why>

## Delivers
Behaviour from the user's or caller's side.

## Acceptance
- [ ] <criterion> (unit | contract | integration | e2e)

## Notes
Constraints from decisions and ADRs. No file paths.
```

Review groups (used by revjudge): always `style-arch`, `correctness`, plus by scope:

| Scope | Add |
|---|---|
| migrations, cleanup | data |
| infra | perf-infra, security |
| billing | billing, concurrency, data, security |
| catalog | data, concurrency, perf-infra |
| core | data, security |
| frontend | security, perf-infra |

## matrix.md

Rows are scenarios; columns are the repo/layer pairs this feature actually touches; cells are ticket numbers, `-` where the scenario doesn't need that layer.

```md
| Scenario | backend: migrations | backend: logic/API | frontend | infra | Verified by |
|---|---|---|---|---|---|
| S1 ... | 01 | 04 | 07 | - | e2e |
```

Before showing the user, check:
- no gap: every layer a scenario needs has a ticket;
- no orphan: every ticket sits in at least one row (foundation and prefactor tickets list the scenarios they enable). A ticket with no scenario is scope creep: drop it or ask.

## plan.md

```md
# Plan: <feature>

## Summary
5-8 lines for a stakeholder: what and why, repos, ticket count, effort range, calendar range, top risks, release shape (one release or several, flags).

## Waves
Tickets that can run in parallel, wave by wave, from the blocking edges. Mark the critical path.

## Estimates
| # | Ticket | O | L | P | Assumptions | Actual |
Effort: sum of O / L / P. Calendar: along the critical path.
Unknowns that widen the range: <list>

## Deploy order (outline)
infra → migrations (expand) → backend → workers → frontend → flags on → backfills → post-deploy checks → cleanup (later release). Adjusted for this feature; /execbook expands it.

## Risks
What · likelihood/impact · mitigation
```

Estimates: hours of focused work including tests and review; always ranges, never one number; say whether they assume agent-assisted implementation. The Actual column stays empty until delivery and is filled in afterwards to calibrate future estimates.

## Process

1. Read the inputs; explore each repo enough to place the seams, trusting CLAUDE.md, CLAUDE.local.md, code and configs over other docs.
2. Write `00-contract.md`.
3. Draft tickets, matrix and plan by the rules; run the matrix checks.
4. Show the user a numbered list (title, repo, scope, blocked by, scenarios, estimate), the matrix and the waves. Ask: granularity right, blocking edges real, anything to merge or split, estimates believable. Iterate until approved.
5. Write the files. Don't edit spec.md: if slicing exposes a gap, add it to the spec's Open questions and tell the user.
