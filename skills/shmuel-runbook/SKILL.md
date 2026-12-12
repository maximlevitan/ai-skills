---
name: shmuel-runbook
description: "Write deploy, rollback and post-deploy verification runbooks for a finished feature from its plan, tickets and merged diff. Use only when the user invokes /shmuel-runbook."
disable-model-invocation: true
---

# Runbooks

Input: plan.md (deploy outline), tickets, matrix.md, and the merged changes in every repo. Output in the feature folder (see shmuel-investigate): `runbooks/deploy.md`, `runbooks/rollback.md`, `runbooks/post-deploy.md`, using the templates at the end.

Write only; execute nothing.

Tracks (see shmuel-investigate): S needs no runbook. M: all three only if the change has migrations, infra changes, flags, backfills or new background jobs; otherwise post-deploy.md alone. L: all three, always.

## 1. Inventory what actually changed

From the diffs, not the plan (the plan may be stale):
- migrations per repo: reversible or not (`RunPython` without `reverse_code`, dropped columns or tables, data transforms), lock risk on large tables
- backfills and management commands to run
- env vars, secrets, feature flags and their defaults
- infra: Terraform, queues and topics (Service Bus), storage, CI/CD
- new or changed background tasks and schedules (Celery, Airflow DAGs)
- external integrations switched on (supplier, PSP; sandbox vs live keys)
- cache keys to flush, search indexes to rebuild

## 2. Commands come from the repo

Take deploy, migrate and check commands from CLAUDE.md and CLAUDE.local.md (trusted), then from what actually runs: CI pipelines, Makefile, Dockerfiles, Helm or k8s manifests, Terraform. README and other docs only cross-check them; they may be stale. Never invent one: if you can't find it, write `<<FILL: what is needed>>`, and list every FILL at the end of the runbook.

## 3. Rules

- Default order, adjusted to the feature: infra → migrations (expand) → backend → workers and schedules → frontend → flags on → backfills → post-deploy checks → cleanup in a later release.
- Every step has: command, expected result, how to check it, and a stop condition that sends you to a rollback step.
- Mark the **point of no return**: the first step after which going back means rolling forward (irreversible migration, backfill, money moved, emails sent). Put a go/no-go check right before it.
- Rollback mirrors deploy in reverse, step by step. For irreversible steps, give the roll-forward option (flag off, hotfix, restore from backup with its data-loss window). Cover in-flight work: pending payments, bookings in progress, queued tasks.
- Verification follows the scenarios: every row of matrix.md gets at least one post-deploy check (HTTP call, read-only SQL, log or metric query, or a manual UI step), at three moments: right after deploy, after about an hour, next day (scheduled jobs, PSP and supplier reconciliation).
- Billing in production is checked with read-only queries and PSP dashboard reconciliation. A live test payment only if the user explicitly asks, and then with its refund step.
- SQL in runbooks is read-only unless the step is explicitly a data fix.

## 4. Finish

Show the user: the point of no return, irreversible migrations, all FILL markers, and the estimated deploy window.

## Runbook templates

### deploy.md

```md
# Deploy: <feature>

Release: <tag or version per repo> · Window: <estimated duration> · Owner: <<FILL: name>>

## Preconditions
- [ ] All tickets merged; /shmuel-verify says continue; feature review has no open blockers
- [ ] Backup or snapshot: <command or link>
- [ ] Flags exist and are OFF: <flags>
- [ ] Env vars and secrets set in <environment>: <list>

## Steps

### 1. <title>
- Run: `<command>`
- Expect: <result>
- Check: `<command>` → <expected output>
- Stop if: <condition> → rollback.md R<n>

### ⚠ Point of no return: before step <N>
Go / no-go: <checks that must pass>

## After deploy
Go to post-deploy.md.

## FILL markers
- <list>
```

### rollback.md

```md
# Rollback: <feature>

## When
Triggers: <thresholds from post-deploy.md>. Who decides: <<FILL: name or role>>.

## Before the point of no return
### R1. Undo step <N>: <title>
- Run: `<command>`
- Expect: <result>
- Check: `<command>` → <expected output>

## After the point of no return: roll forward
| Irreversible step | Why it can't be undone | Roll-forward option |
|---|---|---|

## In-flight work
Pending payments, bookings in progress, queued tasks: what happens to each and what to do.

## After rollback
Checks that the previous version works: <checks>. Notify: <<FILL: who>>.
```

### post-deploy.md

```md
# Post-deploy checks: <feature>

## Right after deploy (0-15 min)
| Scenario | Check | Expected | Result |
|---|---|---|---|
| S1 <name> | `<curl / SQL / log query>` | <expected> | |

## After about an hour
Error rate and latency on new endpoints, queues drained, no new error types in logs: <queries>

## Next day
Scheduled jobs ran; PSP and supplier reconciliation matches; read-only data sanity SQL: <queries>

## Rollback triggers
<thresholds that send you to rollback.md>
```
