# Shmuel Skills - Project Instructions

## Overview & Goal
This repository contains a suite of professional developer skills initially designed for Claude Code and extensible to Gemini CLI. These skills provide a structured, robust development workflow ranging from ticket investigation to deployment runbooks.

## Core Policies & Standards

1. **Language Requirement:** 
   - All skill definitions (`SKILL.md`), documentation, README files, commit messages, and inline code/comments must be written **exclusively in English**.

2. **Target Platforms:**
   - Skills are built to integrate seamlessly with AI assistant CLI tools, primarily **Claude Code** and **Gemini CLI**.

3. **Skill Structure:**
   - Each skill resides in its own directory under `skills/<skill-name>/SKILL.md`.
   - Skill descriptions should be concise because they are loaded into every session, whereas full skill bodies load only when invoked.

4. **License:**
   - Licensed under the MIT License.
   - Copyright (c) 2026 Maksim Levitan.

## Development Lifecycle & Workflows
The workflows cover structured tracks (S/M/L) and stages:
- **Investigation:** (`/shmuel-investigate`) Analyzing ticket, codebase, and producing ADRs/decisions.
- **Specification:** (`/shmuel-spec`) Creating scenarios (`S1`, `S2`, ...).
- **Slicing:** (`/shmuel-slice`) Breaking down into tickets, implementation matrix, and execution plan.
- **Review:** (`/shmuel-review`) Reviewing code against rigorous risk groups and standards.
- **Documentation:** (`/shmuel-docs`) Updating docs and architecture diagrams.
- **Verification:** (`/shmuel-verify`) Verifying scenario coverage and test implementation.
- **Runbooks:** (`/shmuel-runbook`) Producing deployment, rollback, and post-deploy operational runbooks.
