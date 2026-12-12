---
name: shmuel-docs
description: "Bring docs in line with the code after implementation: fix doc drift, update README, API and env docs, and for complex work draw PlantUML diagrams (architecture, deployment, processing) with PNG renders. Use only when the user invokes /shmuel-docs."
disable-model-invocation: true
---

# Update docs and diagrams

Runs after the last implementation wave: before /shmuel-verify in track M, before /shmuel-review feature in track L. Docs describe the system as the code now is, so derive everything from code, configs and manifests; existing docs are only something to correct.

Tracks (see shmuel-investigate): S doesn't use this skill (stale docs are fixed in the PR). M: docs; diagrams only for a new integration or resource (deployment) or a new multi-step flow (processing). L: docs and every diagram type that applies.

## 1. Docs

- Fix every item under `## Doc drift` in decisions.md, then mark it fixed with where.
- Update what the feature made stale in every repo touched: README and `docs/`, API docs (regenerate a committed OpenAPI schema with the repo's command), `.env.example` and config docs, ops docs, ADR statuses. CLAUDE.md is trusted and shared: propose changes to it and apply them only once the user agrees. Never edit CLAUDE.local.md.
- Edit existing docs before creating new ones. Write a new doc only if someone will read it (ops, another team, the next developer), and say who.
- Describe behaviour, contracts and how to operate; don't restate code.

## 2. Diagrams

PlantUML sources and PNG renders, both committed. Skeletons and conventions: see PlantUML conventions at the end.

| Diagram | When | Shows |
|---|---|---|
| Architecture | L; M with a new component | The feature's components in the context of the service and neighbouring systems (C4 container level) |
| Deployment | New or changed integration, resource, queue, job or env | Where each part runs and what it talks to: API, workers, DB, Redis, search, queues, Airflow, internal services, external APIs (PSP, suppliers), with protocol and direction |
| Processing | Billing, booking, payment, multi-party or async flows; branching business logic | Sequence for flows between participants, with failure, timeout and retry branches; activity for branching rules; state for entity lifecycles |

- Source of truth is code and config: settings, API clients, URL routes, Helm or Terraform, docker-compose, DAGs, Celery routes. Anything inferred rather than seen is labelled `(assumed)`.
- One question per diagram, about 15-20 elements at most; split rather than cram.
- New and changed elements are marked `<<new>>` and `<<changed>>`.
- Location: wherever the repo already keeps diagrams; otherwise system-level ones (architecture, deployment) in `docs/architecture/` and feature flows in the feature folder's `diagrams/`.
- No secrets, credentials, IPs or production hostnames.

## 3. Render

Check syntax, then render, with whatever is available locally, in this order:
1. `plantuml -checkonly <files>`, then `plantuml -tpng <files>`
2. `java -jar <path>/plantuml.jar -tpng <files>`
3. `docker run --rm -v "$PWD":/data plantuml/plantuml -tpng /data/<path>`

Never send diagrams to a public PlantUML server: they describe internal architecture. If nothing can render, leave the `.puml` files and give the user the command.

Open each PNG and check it reads well (no overlapping labels, legible arrows); fix the source if not.

## 4. Finish

List docs changed, drift items fixed, diagrams created, and everything labelled `(assumed)` for the user to confirm.

## PlantUML conventions and skeletons

- File name `<feature-or-system>-<type>.puml`; the PNG sits beside it with the same name.
- Every file: `@startuml <name>`, a `title`, a legend when colours or tags are used.
- New elements green (`#C8E6C9`), changed ones orange (`#FFE0B2`), with `<<new>>` / `<<changed>>` stereotypes.
- Replace every `<placeholder>` and drop elements the feature doesn't involve.

### Architecture (C4 container)

```plantuml
@startuml <feature>-architecture
!include <C4/C4_Container>
title <Feature>: architecture

AddElementTag("new", $bgColor="#2e7d32", $fontColor="#ffffff")
AddElementTag("changed", $bgColor="#ef6c00", $fontColor="#ffffff")

Person(customer, "Customer")
System_Boundary(svc, "<Service>") {
  Container(web, "Frontend", "Next.js")
  Container(api, "Backend API", "Django / DRF")
  Container(worker, "Workers", "Celery", $tags="changed")
  ContainerDb(db, "Main DB", "PostgreSQL / PostGIS")
  ContainerDb(cache, "Cache", "Redis")
}
System_Ext(psp, "Payment provider", $tags="new")

Rel(customer, web, "Uses", "HTTPS")
Rel(web, api, "Calls", "REST / JSON")
Rel(api, db, "Reads / writes", "SQL")
Rel(api, cache, "Caches", "RESP")
Rel(api, psp, "Creates payment", "HTTPS")
Rel(psp, api, "Webhook", "HTTPS, signed")

SHOW_LEGEND()
@enduml
```

### Deployment

```plantuml
@startuml <feature>-deployment
title <Feature>: deployment

node "<Cluster or platform>" {
  node "backend" {
    component "Django API" as api
    component "<New module>" as mod <<new>> #C8E6C9
  }
  node "workers" {
    component "Celery worker" as worker <<changed>> #FFE0B2
  }
}
database "PostgreSQL + PostGIS" as db
database "Redis" as redis
queue "<queue name>" as q <<new>> #C8E6C9
cloud "Payment provider" as psp
cloud "Supplier API" as sup

api --> db : SQL
api --> redis : cache
mod --> psp : HTTPS, idempotency key
psp --> api : webhook, signed
api --> q : publish
q --> worker : consume
worker --> sup : HTTPS, timeout, retries

legend right
  green: new
  orange: changed
endlegend
@enduml
```

### Processing: sequence (flows between participants)

```plantuml
@startuml <feature>-checkout-sequence
title <Feature>: checkout
autonumber

actor Customer
participant "Frontend" as fe
participant "Backend API" as api
database "DB" as db
participant "PSP" as psp
participant "Supplier" as sup

Customer -> fe : Pay
fe -> api : POST /checkout (Idempotency-Key)
api -> db : booking = pending, hold stock
api -> psp : create payment (idempotency key)
alt authorized
  psp --> api : authorized
  api -> sup : confirm booking
  alt confirmed
    api -> db : booking = confirmed
    api --> fe : 200 confirmed
  else failed or timeout
    api -> psp : void
    api -> db : booking = failed, release hold
    api --> fe : 409 not available
  end
else declined
  psp --> api : declined
  api -> db : booking = failed, release hold
  api --> fe : 402 declined
end
@enduml
```

### Processing: state (entity lifecycle)

```plantuml
@startuml <feature>-booking-states
title <Entity> lifecycle

[*] --> pending
pending --> confirmed : paid and supplier confirmed
pending --> failed : declined or supplier error
pending --> expired : hold timeout
confirmed --> cancelled : cancelled per policy
cancelled --> refunded : refund settled
failed --> [*]
expired --> [*]
refunded --> [*]
@enduml
```

### Processing: activity (branching business rules)

```plantuml
@startuml <feature>-pricing-activity
title <Rule>: price calculation

start
:Load base price;
if (Promotion applies?) then (yes)
  :Apply promotion;
endif
if (Currency differs from base?) then (yes)
  :Convert at the rate of <timestamp>;
endif
:Round per <rule>;
stop
@enduml
```
