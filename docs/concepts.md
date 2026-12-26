[🏠 Home](../README.md) &nbsp;|&nbsp; [📋 Features](features.md) &nbsp;|&nbsp; [📐 Concepts](concepts.md) &nbsp;|&nbsp; [🚀 Publishing](publishing.md)

---

# Core Concepts & Architecture

This document outlines the foundational design principles, architectural patterns, and naming philosophy behind the Portmanteau Skills suite.

## 🔠 1. Lewis Carroll-Style Portmanteau Naming
To keep skill invocations concise and intuitive without cumbersome prefixes, we apply **Lewis Carroll portmanteau methodology** (blending the roots of two or three descriptive terms into a single, memorable term):
- **`/invequest`** (*Investigate + Quest*): Discovery, research, and deep architectural probing.
- **`/scenispec`** (*Scenario + Specification*): Scenario-driven feature specification.
- **`/slicetract`** (*Slice + Contract / Task*): Decomposing specs into execution tickets and interface contracts.
- **`/revjudge`** (*Review + Judge*): Multi-agent finder/judge arbitration and code quality enforcement.
- **`/docdiag`** (*Documentation + Diagram*): Keeping documentation fresh and rendering PlantUML diagrams.
- **`/vericheck`** (*Verify + Check*): Cross-checking implementation against acceptance scenarios and contracts.
- **`/execbook`** (*Execute + Runbook*): Operationalizing deployments, rollbacks, and verification runbooks.

## 📊 2. Task Tracks (S / M / L)
Workflows automatically scale their rigor based on the task's size and domain criticality:
- **Track S (Trivial)**: 1 repo, small diff (<100 lines), no migrations/contracts. Minimal interview, direct review, and PR.
- **Track M (Standard)**: 1-2 repos, additive changes, non-money logic. Full discovery, spec, slice, per-ticket review, and docs.
- **Track L (Critical)**: Multi-repo, billing/payments/booking, irreversible migrations, or breaking contracts. Full multi-wave verification, architectural review, and robust runbooks.

## 🤖 3. Multi-Agent & Hybrid Verification Architecture
Unlike simple single-prompt queries, Shmuel skills orchestrate specialized AI agents:
- **Finders (Level 1)**: Independent subagents analyzing specific risk groups in parallel.
- **Judge (Level 2)**: An independent arbiter using a strict anti-truncation mandate to confirm, refute, or re-grade finder findings.
- **Architect (Level 3)**: Cross-cutting analysis of service boundaries, contract drifts, and ADR compliance.

---

<div align="left">
  <a href="features.md">← Features & Capabilities (Previous)</a>
</div>
<div align="right">
  <a href="publishing.md">Publishing & Distribution (Next) →</a>
</div>
