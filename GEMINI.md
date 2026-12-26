# Portmanteau Skills (Lewis Carroll Methodology) - Project Instructions

## Overview & Goal
This repository contains a suite of professional developer skills initially designed for Claude Code and extensible to Gemini CLI. These skills provide a structured, robust development workflow ranging from ticket investigation to deployment runbooks, utilizing Lewis Carroll-style portmanteau naming (combining roots of 2-3 words into unique, expressive skill names without prefixes).

## Core Policies & Standards

1. **Language Requirement:** 
   - All skill definitions (`SKILL.md`), documentation, README files, commit messages, and inline code/comments must be written **exclusively in English**.

2. **Target Platforms:**
   - Skills are built to integrate seamlessly with AI assistant CLI tools, primarily **Claude Code** and **Gemini CLI**.

3. **Skill Structure:**
   - Each skill resides in its own directory under `skills/<skill-name>/SKILL.md` (e.g., `invequest`, `scenispec`, `slicetract`, `revjudge`, `docdiag`, `vericheck`, `execbook`).
   - Skill descriptions should be concise because they are loaded into every session, whereas full skill bodies load only when invoked.

4. **License:**
   - Licensed under the MIT License.
   - Copyright (c) 2026 Maksim Levitan.

## Development Lifecycle & Workflows (Portmanteau Naming)
The workflows cover structured tracks (S/M/L) and stages:
- **Investigation (`invequest`):** (`/invequest`) Analyzing ticket, codebase, project layers/profiling, and producing ADRs/decisions.
- **Specification (`scenispec`):** (`/scenispec`) Creating scenarios (`S1`, `S2`, ...).
- **Slicing (`slicetract`):** (`/slicetract`) Breaking down into tickets (max 3 per wave), single vs multi-PR strategy, implementation matrix, and execution plan.
- **Review (`revjudge`):** (`/revjudge`) Multi-agent hybrid review with anti-truncation judge, 100k token compaction, tmp caching, effort configuration, and web skimming detection.
- **Documentation (`docdiag`):** (`/docdiag`) Updating docs and architecture PlantUML diagrams.
- **Verification (`vericheck`):** (`/vericheck`) Verifying scenario coverage, contract drift, and test implementation.
- **Runbooks (`execbook`):** (`/execbook`) Producing deployment, rollback, and post-deploy operational runbooks.
