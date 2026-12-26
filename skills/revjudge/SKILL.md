---
name: revjudge
description: "Multi-level review of a ticket or feature: repo tools, finder agents per risk group, an independent judge that confirms or refutes each finding, and an architecture pass. Use to review a ticket, branch or feature."
---

# Review

- `/revjudge ticket NN` (or a branch or commit range): one ticket's diff.
- `/revjudge feature`: the whole feature, across every repo it touches.

Don't fix code here. After the user reads the report, offer to fix the confirmed findings.

## Pre-Review Setup & Configuration

Before starting a review (`/revjudge ticket` or `/revjudge feature`):
1. **Effort Level**: Propose increasing model effort to `high` or `extra high` for deep reasoning.
2. **Subtask Multi-Agent Check Strategy**: Ask the user:
   - "Do you want to multi-agent check each subtask individually before the judge starts, or check all subtasks together?"
   - If checking individually: "Do you want to use one generalized agent per subtask or multiple agents per subtask?"
   - **Persistence**: Store this choice in session (`decisions.md` or session state) so it is not re-asked on re-review.

## Token Optimization & Compaction
- **100k Token Compaction Rule**: During multi-level multi-agent reviews, monitor token growth. Whenever token count grows by **100k tokens** since agent start or the last compaction run, perform token compaction (summarize intermediate finder outputs and context into a compact state).
- **Shared Caching & Tmp Directory**: Utilize the shared tmp directory (`/home/appuser/.gemini/tmp/workspace/` or the feature folder's `review/` directory) to cache common context, raw diffs, and intermediate findings, avoiding redundant data passing across agents.

## Track

Depth follows the track on the first line of decisions.md (see invequest):

- **S**: no ticket file; acceptance comes from the PR description or the conversation. Run Level 0, then one pass of `style-arch` and `correctness` yourself, plus `security` when a security trigger (Level 1) matches. If the ticket states a security requirement, run `security` as one finder subagent instead. Call the judge only if a pass finds a blocker or major.
- **M**: as below; in feature mode skip Level 3 unless the feature spans more than one repo.
- **L**: everything below.

If the diff is bigger or more critical than its track (billing touched, a migration, a contract change), say so at the top of the report and recommend the higher track.

## 0. Scope

- Diff: `git diff --merge-base <base>` plus untracked files (`git ls-files --others --exclude-standard`). Base is the branch the ticket targets; ask if unclear. Fail early on a bad ref or an empty diff.
- Context: the ticket file (scope, scenarios, acceptance, review groups), spec.md, `tickets/00-contract.md`, decisions.md, ADRs, CLAUDE.md, and any repo review rules (REVIEW.md, CONTRIBUTING.md). The feature folder is described in invequest.

## Level 0: tools

Run the checks the repo already has; install nothing. Typical: ruff or flake8, mypy, `manage.py check`, `manage.py makemigrations --check --dry-run`, pytest for the touched apps, eslint, `tsc --noEmit`, the frontend test command, bandit or semgrep if configured. Tool output goes straight into the report, and the LLM levels skip whatever a tool covers.

## Level 1: finders

Checklists per group: see Review groups at the end.

Groups to run:
- security triggers, any mode: add `security` whenever the diff touches login, tokens, 2FA/SAML, permissions, CORS, coupon or voucher codes, payments, webhooks or logging, or the ticket states a security requirement (anti-guessing, access, PII).
- feature mode: every group that applies to any ticket.

How:
- One subagent per group, in both modes, launched in ONE message so they run in parallel, each with a fresh context and only its own group's checklist.
- If the Agent tool is unavailable, run the groups yourself one after another and say so in the report.

Give each finder the diff commands, the context file paths, its group's checklist from Review groups pasted in full, and this brief:

> Report findings for code in this diff, behaviour it changes, and defects in the functions it touches (read each one in full at the head version, not only the hunk). Tag a defect the base branch already had `pre-existing` (check with `git show <base>:<path>`). For each: id, file:line, the problem, evidence (quote the code or trace the path), a concrete failure scenario, severity (blocker / major / minor / nit), confidence (high / medium / low), and a one-line fix. Stay inside your group. Under 500 words.

## Level 2: judge (Hybrid Standard + Custom Judge)

One subagent with a fresh context: it combines standard senior code reviewer expertise and best practices with our specific review findings, review groups, and context files.

**Anti-Truncation Mandate:** The judge must systematically process **every single finding** presented by the finders without dropping, omitting, or truncating any finding. Iterate through every finding ID explicitly. For each finding, output a clear determination:
- **confirm**: the evidence holds in the code. It may read more code, or write and run a small test, to prove it.
- **refute**: with counter-evidence (the guard that exists, the constraint that prevents it, the test that passes). "Seems unlikely" is not a refutation.
- **re-grade**: change severity, with a reason.
- **merge** duplicates.
- **pre-existing**: confirm against the base branch. Grade it on its own merits; it never changes the merge verdict.

When groups give conflicting advice, priority decides: security and money correctness > data integrity (transactions, idempotency, races) > business-logic correctness > performance > architecture and maintainability > style. The losing advice is refuted with the reason.

## Level 3: architect (feature mode only)

Before it, run /vericheck if `verify.md` is missing or older than the latest merge.

One subagent, fresh context, given spec.md, decisions.md, ADRs, `00-contract.md`, matrix.md, verify.md and the confirmed findings. It looks only at what per-ticket review can't see:
- contract drift between repos
- logic duplicated across repos (for example, a price calculated on the frontend)
- transaction or consistency boundaries spanning services or repos
- ADR violations, and decisions that deserve an ADR but have none
- naming that contradicts the glossary
- scenarios with no end-to-end proof
- docs and diagrams (from /docdiag) that don't match the code

## Report

Write to `review/<ticket-NN | feature>-<date>.md` in the feature folder, then show a summary:

1. Blockers and majors: confirmed, with fixes
2. Minors and nits (at most 10 nits)
3. Refuted: one line each with the reason, so the user can overrule the judge
4. Needs a human decision: trade-offs the judge couldn't settle
5. Follow-up: confirmed `pre-existing` findings, one suggested ticket title each. They don't count toward the verdict.
6. Level 0 tool results

End with counts per severity (pre-existing counted separately) and a verdict: ready to merge, or fix blockers first.

## Review groups

Each section is pasted in full into one finder's prompt. Stack: Java (Spring Framework, Spring Boot, Quarkus, Hibernate), Kotlin, Golang, Rust, Django/DRF, Node.js, TypeScript, Next.js, NestJS; Databases: PostgreSQL, MySQL, Oracle, MongoDB, Redis, ETCD, Elasticsearch, ClickHouse, Qdrant; Brokers & Queues: Kafka, RabbitMQ, IBM MQ, Azure Service Bus, AWS SQS, AWS Kinesis; Infra & Automation: Docker, Docker Compose, Terraform, Bash, Helm / Helm Charts, Jenkins, Kubernetes manifests, GitHub Actions; Cloud: Azure, AWS. Skip items a Level 0 tool already covers.

### style-arch

- Repo conventions (CLAUDE.md, GEMINI.md, CONTRIBUTING, repo skills) beat general taste.
- Repository structure and module boundaries: distinguishing infrastructure modules, backend code across languages/frameworks, frontend modules (Node.js/TS/Next.js/NestJS), and CI/CD pipelines (GitHub Actions, Jenkins).
- Monolith vs Distributed patterns: component-based monolith, modular monolith with explicit bounded contexts, or unstructured legacy monoliths with overlapping domain areas and tight/hard circular dependencies.
- Immutable vs Mutable boundaries: respecting fixed internal service APIs within a monolith or multi-module repo where certain parts cannot be modified.
- Layering as the repo does it: multi-layered architecture vs tight coupling.
- Duplicated logic within the diff, or re-implementing a helper the repo already has.
- Speculative generality: abstractions, parameters or config with a single user.
- Names that contradict GLOSSARY.md or existing code.
- Dead code, leftover debug output, commented-out code, TODOs without a ticket.
- Docs the diff makes stale: README, API docs, `.env.example`, commands in CLAUDE.md / GEMINI.md.

### correctness

- Each acceptance criterion of the ticket's scenarios: implemented, partial, wrong or missing.
- Scope creep: behaviour nobody asked for.
- Edge cases: empty, null, zero, boundaries, duplicates, missing null/nil/undefined checks; aware datetimes and timezones, DST; locale and currency.
- Error paths: unhandled exceptions leaking raw stack traces without interception or sanitization; wrong HTTP status, partial writes on failure.
- **Merge & Rebase Conflict Artifacts & Silent Corruption:**
  - Explicit conflict markers (`<<<<<<<`, `=======`, `>>>>>>>`).
  - **Silent corruption from botched merges:** unclosed brackets, parentheses, or quotes; missing required imports; broken indentation, whitespace offset, or alignment (especially critical in Python code and YAML/JSON/Helm/Kubernetes manifests).
- Calculations and strategies match the spec's worked examples, including rounding.
- Access at object level (queryset filtered by owner or tenant, `get_queryset`, `has_object_permission`), not only at endpoint level.
- Tests assert spec behaviour, not implementation, and cover the failure scenarios.
- Same rule on every path: for each field or value the diff changes, grep its other readers and writers (filters such as `min_*`/`max_*`, sorting, validators, serializers, API schema, cache keys) and check they apply the same rule.
- Flag combinations: for each condition that combines flags or thresholds, walk every combination that occurs through every surface the ticket names (list, detail, bulk, cart). Different answers on two surfaces is a finding.

### security

- **Multi-Level Security & Vulnerability Analysis:**
  - **Web Skimming & Client-Side Exfiltration (Magecart):** Detection of unauthorized third-party scripts, malicious CDN injections, DOM mutations reading form fields/keystrokes, credential/card scraping scripts, and data serialization exfiltration to external domains. Content Security Policy (CSP) enforcement and header checks.
  - **Hardcoded Secrets:** Secrets, API keys, private keys, or tokens hardcoded in code, configurations, or environment files.
  - **PII & Sensitive Data Leakage:** PII data exposed in APIs, error responses, logs, or unencrypted database fields. Sensitive user information leaking into log files or analytics.
  - **Data Sanitization & Injection:** Lack of proper input validation and sanitization leading to SQL Injection (PostgreSQL, MySQL, Oracle), NoSQL Injection (MongoDB), command injection, template injection, or XSS (`mark_safe`, `|safe`, `dangerouslySetInnerHTML`).
  - **Enumeration & Prediction:** Vulnerabilities allowing users or attackers to enumerate or predict user records, sequential IDs, or sensitive user data / behaviors (IDOR).
  - **Denial of Service (DoS) & Resource Exhaustion:** Vulnerabilities capable of causing mass failures, CPU spikes, unbounded memory consumption (e.g. unpaginated queries, regex backtracking, large payload parsing, recursive loops).
  - **Information Disclosure in Errors:** Error handling and stack traces exposing detailed software versions, framework internals, or stack details useful for attackers.
  - **AuthZ & Framework-Specific Security:** 
    - Java/Kotlin (Spring/Quarkus/Hibernate): Method security annotations, insecure deserialization, SQL injection via HQL/JPQL/native queries, CSRF and CORS misconfigurations.
    - Go/Rust: unsafe pointer usage, buffer overflows, concurrency race conditions leading to security bypasses.
    - Next.js / NestJS: secrets in `NEXT_PUBLIC_*`, server actions / route handlers checking auth themselves, DTO validation (`ValidationPipe` with whitelist), auth guards on every route.
    - Cloud & Infrastructure (Azure / AWS / Terraform / Docker / K8s / Helm): IAM least privilege, managed identities over connection strings, open S3/storage buckets, container root execution, overly broad RBAC scopes, secrets in Terraform state outputs.
- Webhooks: signature verification, replay protection.
- New dependencies: known vulnerabilities, abandoned packages.
- **PCI DSS (card data):**
  - CVV/CVC and other sensitive authentication data are never stored after authorization, not even encrypted (req. 3.3.1).
  - A PAN shown or stored is masked to at most the first 6 and last 4 digits (req. 3.4.1).
  - Card entry stays in the PSP's hosted page, iframe or tokenization; the backend handles tokens only. A new endpoint, field or column accepting a raw card number widens PCI scope: at least a major.
  - Test fixtures use the PSP's test card numbers, never real ones.
- **Logs and URLs:**
  - Masking of sensitive data (PII, PAN, CVV, tokens) is deny-by-default on every write path: logger, PSP request/response bodies, audit rows, Slack, outgoing webhooks, Sentry and others, backend and frontend alike.
  - Login, token, 2FA and SAML endpoints log no body, request or response (`skip_body_log`): masking misses TOTP codes and tokens.
  - Nothing secret in a URL (ownership proof, card data, access ids): URLs land in access logs and Sentry. Use a header.
- **Frontend:** CSP and the cookie banner in every frontend; on payment pages every script is authorized and integrity-checked (SRI; PCI req. 6.4.3).
- **Trusting the request:** client IP only through the repo's single helper; `X-Client-IP` and the first `X-Forwarded-For` entry are set by the client.
- **Server-side checks, not UI:**
  - Every rule the UI enforces is enforced again on the backend.
  - A shared site token identifies the site, not the buyer; it never grants access to a buyer's objects by id.
  - Someone else's object answers exactly like a missing one: same status, body and response time.
  - An id that grants access by itself (a link, a pass) is also short-lived and never logged.
  - Django routes `HEAD` to `get()`: restrict the resource itself, not with a condition on the HTTP method.
- **Login and lockouts:**
  - A lockout expires on its own, with a per-visitor limit on top; a repeat lockout after expiry only raises an alert.
  - Say "locked" only after a correct password; otherwise the response enumerates accounts.
  - Password change requires the current password and server-side validation (`validate_password`).
  - "Change password at next login" after a 2FA reset does not protect against a leaked password.
- **Secrets and environments:**
  - Not in command arguments, echoed output or files in the working tree (a `terraform plan -out` file is easy to commit).
  - A leaked secret is fixed only by rotation at the issuer, not by deleting it from git or the vault. A rotated webhook secret keeps old and new values valid for the cache lifetime.
  - One secret name in every environment, the value from that environment's vault; non-prod shares no keys, OAuth client ids or LLM deployments with prod.
  - Secrets read at import need a restart to change, and a malformed value (broken JSON) crashes startup: validate before saving (`jq -e`).
- **Webhooks, beyond the signature:** an unsigned webhook is only a signal: re-check the status with the provider server-to-server. Idempotent before retries are enabled; our response code must not make the provider resend.
- **Cost and perimeter:** a paid call (LLM) runs only after the tenant check, the rate limit and the body-size limit. WAF, VPN or a closed dev/test is an infrastructure decision; protection in code never relies on it.
- **Rollout:** a security flag defaults to `enforce`, the exception to "flags default off"; `observe` only explicitly and temporarily. Every security gate has a test that fails when the gate is removed.

### data

- N+1: loops or serializers touching relations without `select_related` / `prefetch_related`; `SerializerMethodField` querying per row; `.count()` or `.exists()` inside loops. Suggest an `assertNumQueries` test.
- Query shape: missing index for new filters, ordering or joins; OFFSET pagination on large tables; `len(qs)` instead of `count()`; full rows where `values_list` or `only` suffice; large querysets without `.iterator()`; per-row saves instead of bulk operations.
- Transactions: `atomic` too wide (HTTP or PSP calls inside) or missing (several related writes); side effects (emails, tasks, events) outside `transaction.on_commit`.
- Locks: `select_for_update` without a consistent lock order (deadlocks), outside `atomic`, or held during slow work; `skip_locked` for queue-like tables.
- Migrations: long locks or table rewrites on large tables (plain `AddIndex` instead of `AddIndexConcurrently` with `atomic = False`; NOT NULL without a default; type changes); `RunPython` without `reverse_code`; data backfill inside a schema migration; not compatible with the code currently in prod.
- Invariants enforced in the DB (`UniqueConstraint`, `CheckConstraint`), not only in Python.
- PostGIS: geography vs geometry, consistent SRID, GiST index on filtered columns, distance units, `dwithin` rather than computing distance per row.

### concurrency

- Check-then-act: `get` then `create`, `exists()` then insert, read-modify-write of counters or stock. Use `F()`, `update()`, unique constraints or `select_for_update`.
- `get_or_create` / `update_or_create` without a unique constraint behind it.
- Idempotency: POST endpoints a client or network can retry; webhooks delivered twice; Celery or Airflow tasks re-run after retry or with `acks_late`. Each must be safe to run twice.
- External calls: timeouts set; retries with backoff only for idempotent operations; partial failure (our DB says X, the supplier says Y); degraded mode when the supplier is down.
- Events or webhooks arriving late or out of order.
- Cache: key covers everything the value varies by (locale, currency, tenant, user, filters); invalidated on every write path; personal data cached as shared; TTL vs freshness needs of prices and stock; stampede on hot keys; Redis lock expiring before the work ends.
- Shared mutable state in workers: module-level caches, globals.
- Azure Service Bus: delivery is at-least-once, so handlers are idempotent (duplicate detection doesn't replace that); lock renewal for long work; poison messages go to the dead-letter queue, which is monitored and has a replay path; sessions where order per key matters.

### perf-infra

- Request path: synchronous external calls, heavy computation, missing pagination, oversized payloads; work that belongs in a background task.
- **ETL & Apache Airflow DAGs:** DAG idempotency and re-run safety; backfill correctness; task isolation (tasks running directly on scheduler/worker nodes vs spawned as isolated job containers in cloud/K8s/VM); data skew, partition handling, retries with backoff, and alerting on task failures.
- Next.js: unneeded `"use client"`, fetch caching and revalidation that serve stale or someone else's data, request waterfalls, bundle growth from new dependencies, image optimization.
- Elasticsearch: cost of wildcard, script and deep-pagination queries; a mapping change means a new index, reindex and alias swap.
- Terraform: the plan has no unexpected replace (`-/+`) or destroy of stateful resources (DB, storage, Service Bus namespaces); `prevent_destroy` on critical ones; no secrets in code or state outputs.
- Docker: pinned base image, non-root user, healthcheck, no secrets in layers, image size.
- Infra: new env vars present in every environment and in deploy config; Terraform changes that replace or destroy resources; resource limits, health checks, worker and queue sizing; logs, metrics and alerts for new critical paths.
- Deploy safety: old and new versions running side by side; flags default off; migration and code order.

### billing

- Money as `Decimal`, never float; currency minor units; one place for the rounding rule; totals computed server-side, never trusted from the client.
- Charge and refund idempotency: an idempotency key sent to the PSP; protection against double submit at checkout.
- State machine: only valid transitions for booking, payment and order; terminal states stay terminal; each transition atomic with its side effects.
- Partial failure: charged but booking failed, or supplier confirmed but payment failed. A compensation path exists and is tested.
- Holds: reservation and stock holds expire and release; payment authorizations expire.
- Webhooks: signature checked, deduplicated by event id, out-of-order handling, reconciliation with the PSP.
- Price and availability re-validated at checkout (changed or sold out since search).
- Cancellation and refund policy as specified; fees, taxes, currency conversion with the rate's timestamp.
- Audit trail for every money movement.

### data

- N+1: loops or serializers touching relations without `select_related` / `prefetch_related`; `SerializerMethodField` querying per row; `.count()` or `.exists()` inside loops. Suggest an `assertNumQueries` test.
- Query shape: missing index for new filters, ordering or joins; OFFSET pagination on large tables; `len(qs)` instead of `count()`; full rows where `values_list` or `only` suffice; large querysets without `.iterator()`; per-row saves instead of bulk operations.
- Transactions: `atomic` too wide (HTTP or PSP calls inside) or missing (several related writes); side effects (emails, tasks, events) outside `transaction.on_commit`.
- Locks: `select_for_update` without a consistent lock order (deadlocks), outside `atomic`, or held during slow work; `skip_locked` for queue-like tables.
- Migrations: long locks or table rewrites on large tables (plain `AddIndex` instead of `AddIndexConcurrently` with `atomic = False`; NOT NULL without a default; type changes); `RunPython` without `reverse_code`; data backfill inside a schema migration; not compatible with the code currently in prod.
- Invariants enforced in the DB (`UniqueConstraint`, `CheckConstraint`), not only in Python.
- PostGIS: geography vs geometry, consistent SRID, GiST index on filtered columns, distance units, `dwithin` rather than computing distance per row.

### concurrency

- Check-then-act: `get` then `create`, `exists()` then insert, read-modify-write of counters or stock. Use `F()`, `update()`, unique constraints or `select_for_update`.
- `get_or_create` / `update_or_create` without a unique constraint behind it.
- Idempotency: POST endpoints a client or network can retry; webhooks delivered twice; Celery or Airflow tasks re-run after retry or with `acks_late`. Each must be safe to run twice.
- External calls: timeouts set; retries with backoff only for idempotent operations; partial failure (our DB says X, the supplier says Y); degraded mode when the supplier is down.
- Events or webhooks arriving late or out of order.
- Cache: key covers everything the value varies by (locale, currency, tenant, user, filters); invalidated on every write path; personal data cached as shared; TTL vs freshness needs of prices and stock; stampede on hot keys; Redis lock expiring before the work ends.
- Shared mutable state in workers: module-level caches, globals.
- Azure Service Bus: delivery is at-least-once, so handlers are idempotent (duplicate detection doesn't replace that); lock renewal for long work; poison messages go to the dead-letter queue, which is monitored and has a replay path; sessions where order per key matters.

### perf-infra

- Request path: synchronous external calls, heavy computation, missing pagination, oversized payloads; work that belongs in a background task.
- **ETL & Apache Airflow DAGs:** DAG idempotency and re-run safety; backfill correctness; task isolation (tasks running directly on scheduler/worker nodes vs spawned as isolated job containers in cloud/K8s/VM); data skew, partition handling, retries with backoff, and alerting on task failures.
- Next.js: unneeded `"use client"`, fetch caching and revalidation that serve stale or someone else's data, request waterfalls, bundle growth from new dependencies, image optimization.
- Elasticsearch: cost of wildcard, script and deep-pagination queries; a mapping change means a new index, reindex and alias swap.
- Terraform: the plan has no unexpected replace (`-/+`) or destroy of stateful resources (DB, storage, Service Bus namespaces); `prevent_destroy` on critical ones; no secrets in code or state outputs.
- Docker: pinned base image, non-root user, healthcheck, no secrets in layers, image size.
- Infra: new env vars present in every environment and in deploy config; Terraform changes that replace or destroy resources; resource limits, health checks, worker and queue sizing; logs, metrics and alerts for new critical paths.
- Deploy safety: old and new versions running side by side; flags default off; migration and code order.

### billing

- Money as `Decimal`, never float; currency minor units; one place for the rounding rule; totals computed server-side, never trusted from the client.
- Charge and refund idempotency: an idempotency key sent to the PSP; protection against double submit at checkout.
- State machine: only valid transitions for booking, payment and order; terminal states stay terminal; each transition atomic with its side effects.
- Partial failure: charged but booking failed, or supplier confirmed but payment failed. A compensation path exists and is tested.
- Holds: reservation and stock holds expire and release; payment authorizations expire.
- Webhooks: signature checked, deduplicated by event id, out-of-order handling, reconciliation with the PSP.
- Price and availability re-validated at checkout (changed or sold out since search).
- Cancellation and refund policy as specified; fees, taxes, currency conversion with the rate's timestamp.
- Audit trail for every money movement.
