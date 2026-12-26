---
name: invequest
description: "Investigate a task: read the ticket and code, pick a track (S trivial, M standard, L critical) by size and area, then interview the user as deeply as that track needs. Use only when the user invokes /invequest (entry point of the portmanteau flow)."
disable-model-invocation: true
---

# Investigate a task

Entry point of the portmanteau flow: research first, then pick the lightest workflow that is safe for this task, then interview only as deeply as that workflow needs.

## Feature folder

Tracks M and L keep their documents in one folder per feature: the path CLAUDE.md or CLAUDE.local.md names for feature docs, else `docs/features/<slug>/` in the repo the session runs in (the primary repo). Agree the slug with the user if the ticket or branch doesn't make it obvious. Track S creates no folder.

## 1. Research & Project Profiling

Read before asking: the ticket (argument, link or pasted text), designs, the feature folder if it exists, and every repo the task touches. If neither CLAUDE.md nor CLAUDE.local.md lists the sibling repos, ask once for their local paths.

**CLAUDE.md and CLAUDE.local.md are trusted.** Follow them for commands, conventions, repo paths and environments. If the code seems to contradict them, tell the user; don't treat it as doc drift.

For everything else, trust sources in this order:

1. **Code and tests**: what actually runs.
2. **Configs and manifests**: settings modules, `pyproject.toml`, `requirements*.txt`, `package.json`, migrations, Dockerfiles, `docker-compose`, Helm or k8s manifests, Terraform, CI pipelines, `.env.example`, Airflow DAGs, Celery and queue configs.
3. **Other docs**: README, `docs/`, ADRs, GLOSSARY.md, wiki. Use them to cross-check and to learn intent, never as the source of a fact the code or configs can answer; they may be stale or wrong.

When docs and code disagree, the code describes what the system does; ask the user only if the doc may describe what it should do. Record each disagreement under `## Doc drift` in decisions.md (track S: mention it in the PR) so /docdiag fixes it.

Facts are your job: look them up (a subagent for wide searches) instead of asking. Decisions are the user's.

Come out of research knowing:
- **Project type & scale**: frontend service, backend service, ETL pipeline, infrastructure-only, monolith vs microservices.
- **Layers & components present**: Terraform/infra, checkout, booking, billing, catalog, cache, message brokers, search engines, etc.
- **Review mapping**: use discovered layers to determine which review levels and review rule groups are mandatory vs redundant (to avoid wasted work in `/revjudge`).
- **Memory persistence**: Check if project structure / layers are documented in `CLAUDE.md` or `GEMINI.md`. If missing, propose saving these profile findings into project memory or `CLAUDE.md`/`GEMINI.md`.

## 2. Pick the track

| | S: trivial | M: standard | L: critical |
|---|---|---|---|
| Repos | 1 | 1-2 | 3+, or a cross-repo contract change |
| Diff | up to ~100 lines | up to ~1000 lines | more |
| Data | no migrations | expand-only migrations on small tables | large tables, irreversible steps, backfills |
| Contracts | unchanged | additive API changes | breaking changes, new external integration |
| Area | UI copy, admin, internal tools, logging, isolated bug fix | catalog and search display, non-money business logic | billing (checkout, payment, booking, refunds), prices and stock, access and security, money calculations |

- Any cell in L makes the task L; otherwise any cell in M makes it M; otherwise S.
- Area beats size: five lines in a price calculation or a payment flow are L.
- Unsure between two tracks: take the higher.

Show the user the track, the two or three facts that decided it, and the workflow below. The user confirms or overrides; a downgrade is recorded with its reason.

## 3. Workflows

- **S**: no spec, ADR, tickets or runbook. Ask at most 3 questions, only if needed. Agree 2-5 acceptance criteria in the conversation; they go into the PR description. Then implement → /revjudge → PR. Docs the change makes stale are fixed in the same PR.
- **M**: interview (step 5) → /scenispec → /slicetract → implement → /revjudge per ticket → /docdiag → /vericheck → /execbook only if there are migrations, infra changes, flags, backfills or new background jobs. ADRs only when a decision meets the bar.
- **L**: interview (step 5) → /scenispec → /slicetract → implement → /revjudge per ticket → /vericheck after each wave → /docdiag → /revjudge feature → /execbook.

## 4. Escalate, never silently downgrade

If the task turns out bigger than its track (a migration appears, billing gets touched, a contract breaks, the diff outgrows the size), stop and propose the higher track. Any skill that notices this says so. Going down a track needs the user's explicit OK.

## 5. Interview (M and L)

Decisions form a tree: each one unlocks others. Each round, ask every question whose prerequisites are settled, at most 7, most consequential first. A question that depends on an answer still open waits for a later round.

**Interactive Question Formatting Rules:**
- Display progress before each question block: `[Question X of ~Y remaining (Round Z)]`.
- Format each question clearly:
```
**QX. <title>** [Question X of ~Y remaining]
<Detailed context and explanation of why this question matters>
→ Recommended: <answer>, <one-line why>
→ Alternative: <alternative option>, <when to choose it>
```
- Word each question so "yes" accepts the recommendation. When what the user says contradicts the code, an ADR or the glossary, say so and ask which is right.

Visit each branch that applies; skip the others with a one-line reason:

- **Repos**: which repos change and what each owns
- **Architecture & Monolith Structure**: is the repository monolithic or distributed? Monolith type (modular monolith, component-based, unstructured legacy with overlapping domain areas, strict vs. tight/hard circular dependencies)? What parts/modules are mutable and what parts are immutable (fixed internal service APIs within the monolith)?
- **Layers & Services**: presence of infrastructure (Terraform), checkout/booking/billing, catalog, cache, queues. Map which review groups are active/inactive.
- **ETL & Apache Airflow**: where is the ETL / Airflow engine hosted and how do tasks execute?
- **Data**: new or changed tables, migrations on large tables (locks, backfill), reversibility, PostGIS types and SRID
- **Contracts**: API between backend and frontend; external integrations (auth, timeouts, retries, idempotency, failure modes)
- **Business rules**: calculations, strategies, rounding, access rules
- **Billing**: checkout, payment, booking; states and transitions, double charge, refunds, PSP webhooks
- **Catalog**: search, filters, geo, prices, stock
- **Cache**: what is cached, keys, invalidation
- **Concurrency**: simultaneous users/workers, retries
- **Non-functional**: load, latency budget, security and PII
- **Rollout**: feature flag, compatibility, rollback limits, post-deploy checks
- **Out of scope**: what we explicitly won't do

## 6. Investigation Output Format

When presenting the investigation results, start with:
1. **Definitions & Abbreviations**: Define key domain acronyms and abbreviations used in the report.
2. **Concise Structured Description**: High-level overview with clear explanations of components, layers, track choice, and active review groups.
3. **Memory / Config persistence**: Offer to save findings to project memory or `CLAUDE.md`/`GEMINI.md` if absent.

- **decisions.md** in the feature folder. First line: `Track: M | L, <reason> (<date>)`. Then append each decision the moment it's settled: `D<n>. <decision>: <why> (<date>)`. A changed decision is struck through with a pointer to the new one, never deleted.
- **ADR** only when all three hold: hard to reverse, surprising to a future reader, a real trade-off between alternatives.
- **GLOSSARY.md** only if the repo already has one, or a term turned out ambiguous here.

## 7. Finish

- S: list the acceptance criteria and start implementing once the user agrees.
- M and L: done when every applicable branch is settled. Show the number of decisions, the ADRs written and open questions (should be none). Wait for the user to confirm; the next step is /scenispec.

## ADR format

Path: `docs/adr/NNNN-<slug>.md` in the repo the decision governs; decisions spanning repos go in the primary repo. NNNN = highest existing number + 1. Create `docs/adr/` only when the first ADR is needed.

```md
# <Decision title>

Status: accepted (<date>) · Feature: <slug>

<1-3 sentences: context, what we decided, why.>

## Considered options
<only if the rejected options are worth remembering>

## Consequences
<only if downstream effects are non-obvious>
```

An ADR can be one paragraph. The value is recording that a decision was made and why.

### Qualifies

- Architectural shape, and how repos or services integrate
- Technology with lock-in (database, queue, PSP, search engine), not every library
- Ownership and boundaries, including explicit "no"s
- Deliberate deviations from the obvious path, so nobody "fixes" them later
- Constraints invisible in code: compliance, partner SLAs, supplier limits
- Rejected alternatives whose rejection isn't obvious

Easy-to-reverse, obvious or implementation-level choices stay in decisions.md only.

### When a decision changes

Write a new ADR, describe the old approach under Considered options, and set the old one to `Status: superseded by NNNN`.
