# Portmanteau Developer Skills

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform: Claude Code & Gemini CLI](https://img.shields.io/badge/Platform-Claude%20Code%20%7C%20Gemini%20CLI-orange.svg)](README.md)
[![Methodology: Lewis Carroll Portmanteau](https://img.shields.io/badge/Methodology-Portmanteau-purple.svg)](docs/concepts.md)

Professional-grade developer skills for structured AI-assisted feature work—ranging from deep ticket investigation and project layer profiling to multi-agent hybrid reviews, verification, and operational runbooks.

Tuned for Django, PostgreSQL, Next.js, Azure/AWS, ETL pipelines, and multi-service architectures.

---

## 🧭 Documentation & Guides

- **[Key Features & Capabilities](docs/features.md)** — Deep dive into the anti-truncation judge, token compaction, web skimming detection, and interactive UX.
- **[Core Concepts & Architecture](docs/concepts.md)** — The Lewis Carroll portmanteau naming philosophy, task tracks (S/M/L), and multi-agent arbitration.
- **[Publishing & Distribution Guide](docs/publishing.md)** — How to share, distribute, and install skills publicly via GitHub or embed them in team repositories.

---

## 🔠 Lewis Carroll-Style Portmanteau Naming

To eliminate redundant prefixes while preserving uniqueness, expressiveness, and clarity, our skills are named using **Lewis Carroll-style portmanteau words** (blending roots from two or three descriptive terms into a single, cohesive term):

| Portmanteau Skill | Etymology (Blended Words) | Description & Purpose |
|---|---|---|
| **[`/invequest`](skills/invequest/SKILL.md)** | *Investigate* + *Quest* | Deep ticket & codebase analysis, architecture/monolith profiling, active review mapping, and structured interview in rounds. |
| **[`/scenispec`](skills/scenispec/SKILL.md)** | *Scenario* + *Specification* | Synthesizing investigation decisions and glossary terms into structured specs with numbered scenarios (`S1`, `S2`, ...). |
| **[`/slicetract`](skills/slicetract/SKILL.md)** | *Slice* + *Contract* / *Task* | Breaking down specs into per-repo tasks (`00-contract.md`, matrix, plan) with strict subtask limits (max 3 by default) and single vs. multi-PR strategy selection. |
| **[`/revjudge`](skills/revjudge/SKILL.md)** | *Review* + *Judge* | Multi-agent hybrid code review (Level 0 tools, Level 1 finders, Level 2 anti-truncation judge, Level 3 architect) with 100k token compaction, tmp caching, and web skimming detection. |
| **[`/docdiag`](skills/docdiag/SKILL.md)** | *Documentation* + *Diagram* | Resolving doc drift, updating README/env docs, and rendering PlantUML architectural, deployment, and processing diagrams with PNG checks. |
| **[`/vericheck`](skills/vericheck/SKILL.md)** | *Verify* + *Check* | Cross-checking scenario coverage against `matrix.md`, validating backend/frontend contract drift, and verifying passing tests. |
| **[`/execbook`](skills/execbook/SKILL.md)** | *Execute* + *Runbook* | Producing operational deploy, rollback, and post-deploy verification runbooks from merged changes and execution plans. |

---

## ⚡ Key Innovations

- **Anti-Truncation Judge**: Level 2 review arbiter systematically processes every finding without dropping or truncating.
- **100k Token Compaction**: Automatically compacts token state during multi-agent reviews whenever token count grows by 100k tokens.
- **Project Layer Profiling**: Discovers frontend, backend, ETL, Terraform, and billing modules during `/invequest` to prune redundant review groups.
- **Smart Slicing & PR Strategy**: Limits subtasks to max 3 per wave by default and prompts for single vs. multi-PR implementation strategy.
- **Web Skimming Detection**: Proactively identifies Magecart / client-side script exfiltration, CDN injections, and credential scraping in `/revjudge`.

---

## 📥 Installation

The installer script interactively prompts you to choose your target AI assistant CLI:
- **1) Claude Code** (default, installs to `~/.claude/skills`)
- **2) Gemini CLI** (installs to `~/.gemini/skills`)

### Linux & macOS
```bash
git clone https://github.com/maximlevitan/ai-skills.git ~/ai-skills
cd ~/ai-skills
chmod +x install.sh
./install.sh
```

### Windows (PowerShell)
Open PowerShell and run:
```powershell
git clone https://github.com/maximlevitan/ai-skills.git ~\ai-skills
cd ~\ai-skills
.\install.ps1
```

Once installed, start a new assistant session and type `/` to see all available portmanteau skills.

---

## 🔄 Updating

### Linux & macOS
```bash
git -C ~/ai-skills pull && ~/ai-skills/install.sh
```

### Windows (PowerShell)
```powershell
cd ~\ai-skills
git pull
.\install.ps1
```

The installer replaces every portmanteau skill in the target folder and cleans up any legacy `shmuel-*` skills.

---

## 📄 License

[MIT](LICENSE). The interview-in-rounds format and the ADR criteria are adapted from [mattpocock/skills](https://github.com/mattpocock/skills), also MIT; see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
