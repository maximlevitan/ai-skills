[🏠 Home](../README.md) &nbsp;|&nbsp; [📋 Features](features.md) &nbsp;|&nbsp; [📐 Concepts](concepts.md) &nbsp;|&nbsp; [🚀 Publishing](publishing.md)

---

# Key Features & Capabilities

Our portmanteau skills suite introduces advanced engineering safeguards, AI token optimizations, and deep semantic analysis that transform AI assistants into rigorous engineering peers.

## 🛡️ 1. Review & Quality Assurance (`/revjudge`)
- **Anti-Truncation Mandate**: Systematically processes every single finder finding without dropping, omitting, or truncating items.
- **Hybrid Senior Reviewer**: Combines standard senior code review expertise with domain-specific Shmuel risk checklists (`style-arch`, `correctness`, `security`, `data`, `concurrency`, `perf-infra`, `billing`).
- **Web Skimming & Magecart Detection**: Proactively detects unauthorized third-party scripts, CDN injections, DOM mutations reading form fields/keystrokes, and data exfiltration.
- **Pre-Review Effort & Strategy**: Prompts for `high` or `extra high` reasoning effort and subtask multi-agent checking strategy (with session persistence in `decisions.md`).

## ⚡ 2. Token & Context Optimization
- **100k Token Compaction Rule**: Automatically monitors token growth during multi-level multi-agent reviews and compacts token state every 100k tokens.
- **Shared Tmp Caching**: Leverages shared temporary directories (`review/` or workspace tmp) to cache common context, raw diffs, and intermediate findings, eliminating redundant token passing.

## 🔍 3. Deep Project Profiling (`/invequest`)
- **Layer & Component Mapping**: Automatically discovers project type and scale (frontend, backend, ETL, infrastructure/Terraform, monolithic vs. distributed, checkout/booking/billing).
- **Redundant Review Pruning**: Uses discovered layers to prune redundant review levels and rule groups, saving time and tokens.
- **Memory & Config Persistence**: Proposes saving discovered architecture profiles into project memory or `CLAUDE.md`/`GEMINI.md`.

## 📦 4. Smart Slicing & PR Strategy (`/slicetract`)
- **Subtask Limits**: Proposes no more than 3 subtasks per wave by default, asking for user confirmation if more are required.
- **Single vs. Multi-PR Strategy**: Explicitly prompts the user for medium (M) and critical (L) tasks whether to implement all subtasks in a single PR per repo or across separate PRs.

## 💬 5. Interactive UX & Context
- **Progress Counters**: Displays progress before each question block (`[Question X of ~Y remaining (Round Z)]`).
- **Contextual Explanations & Hints**: Formats questions to reveal their underlying essence and recommendation, accompanied by alternative hint options.

---

<div align="right">
  <a href="concepts.md">Core Concepts & Architecture (Next) →</a>
</div>
